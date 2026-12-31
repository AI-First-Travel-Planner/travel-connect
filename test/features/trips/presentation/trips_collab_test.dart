// TASK-037 · AC 9, 11: RD-11 và RD-11d với chuyến đi cùng người khác: vai trò, rời chuyến, yêu cầu đang chờ, nhập mã.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/shared/trip_members/domain/trip_members.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/trips/presentation/reopen_options_screen.dart';
import 'package:travel_connect/features/trips/presentation/trip_manage_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_trip_members_repository.dart';

const _tripId = 't1';
const _pending = MyJoinRequest(id: 'r1', ownerName: 'Minh Anh');

TripSummary _trip(TripRole? role, {ScheduleStatus status = ScheduleStatus.saved}) => TripSummary(
  id: _tripId,
  title: 'Đà Nẵng',
  startDate: '2027-02-01',
  endDate: '2027-02-03',
  calendarDays: 3,
  phase: TripPhase.upcoming,
  scheduleStatus: status,
  hasItinerary: true,
  myRole: role,
  membership: const TripMembership(status: MembershipStatus.active),
);

class _Trips extends Fake implements TripManageRepository {
  _Trips(this.rows);
  List<TripSummary> rows;
  int fetches = 0;
  final deleted = <String>[];

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    fetches++;
    return Ok(
      TripListResult(
        items: rows,
        pagination: (limit: limit, offset: offset, total: rows.length),
        counts: (ongoing: 0, upcoming: rows.length, past: 0),
      ),
    );
  }

  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) async => rows.isEmpty
      ? const Err(ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi.'))
      : Ok(rows.single);
}

/// Chỉ cần biết màn lịch đã mở; mất mạng là đủ để màn dựng xong.
class _Plans extends Fake implements ItineraryRepository {
  @override
  Future<Result<Itinerary>> load(String tripId) async => const Err(OfflineFailure());
}

class _Rig {
  _Rig(this.trips, this.members);
  final _Trips trips;
  final FakeTripMembersRepository members;
  final navigator = FakeCommunityNavigator();
}

Future<_Rig> _pump(
  WidgetTester tester, {
  List<TripSummary> rows = const [],
  FakeTripMembersRepository? members,
  Widget home = const TripsScreen(),
  bool chat = false,
  LaunchStore? launch,
  Size size = const Size(420, 900),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final rig = _Rig(_Trips(rows), members ?? FakeTripMembersRepository());
  rig.navigator.tripChatReady = chat;
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        tripManageRepositoryProvider.overrideWith((ref, _) => rig.trips),
        tripMembersRepositoryProvider.overrideWithValue(rig.members),
        communityNavigatorProvider.overrideWithValue(rig.navigator),
        itineraryRepositoryProvider.overrideWithValue(_Plans()),
      ],
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: launch == null ? home : LaunchScope(store: launch, child: home),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return rig;
}

/// Màn gốc có nút "Mở" đẩy RD-11d, để thấy màn đóng và kết quả trả về.
class _Opener extends StatefulWidget {
  const _Opener();
  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  TripManageExit? exit;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () async {
        final result = await Navigator.of(context).push<TripManageExit>(
          MaterialPageRoute(builder: (_) => const TripManageScreen(tripId: _tripId)),
        );
        setState(() => exit = result);
      },
      child: Text(exit == null ? 'Mở' : 'Đóng: ${exit!.name}'),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _menu(WidgetTester tester) => _tap(tester, find.byIcon(Icons.more_vert));

void main() {
  group('RD-11 · vai trò', () {
    testWidgets('Trưởng nhóm có Quản lý, Chia sẻ, Xoá; máy chủ cũ không trả vai trò cũng vậy', (tester) async {
      for (final role in [TripRole.owner, null]) {
        await _pump(tester, rows: [_trip(role)]);
        await _menu(tester);
        expect(find.text('Quản lý chuyến đi'), findsOneWidget);
        expect(find.text('Chia sẻ chuyến đi'), findsOneWidget);
        expect(find.text('Xoá chuyến đi'), findsOneWidget);
        expect(find.text('Rời chuyến đi'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('Người sửa, Người xem: Quản lý và Rời, không có Chia sẻ, Xoá', (tester) async {
      for (final role in [TripRole.editor, TripRole.viewer, TripRole.unknown]) {
        await _pump(tester, rows: [_trip(role)]);
        await _menu(tester);
        expect(find.text('Quản lý chuyến đi'), findsOneWidget, reason: role.name);
        expect(find.text('Chia sẻ chuyến đi'), findsNothing, reason: role.name);
        expect(find.text('Xoá chuyến đi'), findsNothing, reason: role.name);
        expect(find.text('Rời chuyến đi'), findsOneWidget, reason: role.name);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('rời chuyến: hỏi, gửi, danh sách bớt chuyến và báo', (tester) async {
      final rig = await _pump(tester, rows: [_trip(TripRole.viewer)]);
      await _menu(tester);
      await _tap(tester, find.text('Rời chuyến đi'));
      expect(find.text('Rời chuyến Đà Nẵng?'), findsOneWidget);
      await _tap(tester, find.text('Huỷ'));
      expect(rig.members.calls, isNot(contains('leave:$_tripId')));

      await _menu(tester);
      await _tap(tester, find.text('Rời chuyến đi'));
      rig.trips.rows = const [];
      await _tap(tester, find.text('Rời chuyến'));

      expect(rig.members.calls, contains('leave:$_tripId'));
      expect(find.text('Đã rời chuyến đi.'), findsOneWidget);
      expect(find.text('Đà Nẵng'), findsNothing);
    });

    testWidgets('rời chuyến lỗi: chuyến còn nguyên, có câu báo', (tester) async {
      final rig = await _pump(tester, rows: [_trip(TripRole.viewer)]);
      rig.members.failures['leave'] = failOffline;
      await _menu(tester);
      await _tap(tester, find.text('Rời chuyến đi'));
      await _tap(tester, find.text('Rời chuyến'));

      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
      expect(find.text('Đà Nẵng'), findsOneWidget);
    });

    testWidgets('chuyến có phương án chờ: Trưởng nhóm chọn phương án, người khác xem lịch', (tester) async {
      await _pump(tester, rows: [_trip(TripRole.editor, status: ScheduleStatus.optionsReady)]);
      await _tap(tester, find.text('Đà Nẵng'));

      expect(find.byType(ReopenOptionsScreen), findsNothing);
      expect(find.byType(ItineraryScreen), findsOneWidget);
    });
  });

  group('RD-11 · yêu cầu đang chờ', () {
    testWidgets('mỗi yêu cầu một dòng; chạm mở tấm chờ, thu hồi được', (tester) async {
      final rig = await _pump(
        tester,
        rows: [_trip(TripRole.owner)],
        members: FakeTripMembersRepository(requests: const [_pending]),
      );
      expect(find.text('Chuyến của Minh Anh'), findsOneWidget);
      expect(find.text('Chờ Minh Anh đồng ý'), findsOneWidget);

      await _tap(tester, find.text('Chuyến của Minh Anh'));
      expect(find.text('Được đồng ý thì chuyến đi hiện ở Chuyến đi của tôi'), findsOneWidget);
      rig.members.requests = const [];
      await _tap(tester, find.text('Thu hồi yêu cầu'));

      expect(rig.members.calls, contains('withdraw:r1'));
      expect(find.text('Đã thu hồi yêu cầu'), findsOneWidget);
      expect(find.text('Chuyến của Minh Anh'), findsNothing);
    });

    testWidgets('chưa có chuyến nào mà có yêu cầu: vẫn thấy dòng chờ', (tester) async {
      await _pump(tester, members: FakeTripMembersRepository(requests: const [_pending]));

      expect(find.text('Chuyến của Minh Anh'), findsOneWidget);
      expect(find.text('Bạn chưa có chuyến đi nào'), findsOneWidget);
    });

    testWidgets('không đọc được yêu cầu: danh sách chuyến vẫn hiện', (tester) async {
      final members = FakeTripMembersRepository()..failures['requests'] = failOffline;
      await _pump(tester, rows: [_trip(TripRole.owner)], members: members);

      expect(find.text('Đà Nẵng'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
    });

    testWidgets('thu hồi mà yêu cầu không còn (vừa được đồng ý): báo và đọc lại', (tester) async {
      final rig = await _pump(
        tester,
        rows: [_trip(TripRole.owner)],
        members: FakeTripMembersRepository(requests: const [_pending]),
      );
      await _tap(tester, find.text('Chuyến của Minh Anh'));
      rig.members
        ..requests = const []
        ..failures['withdraw'] = apiFailure('TRIP_JOIN_REQUEST_NOT_FOUND', 'Yêu cầu này không còn.');
      await _tap(tester, find.text('Thu hồi yêu cầu'));

      expect(find.text('Yêu cầu này không còn.'), findsOneWidget);
      expect(find.text('Chuyến của Minh Anh'), findsNothing);
    });

    testWidgets('TC-T235-12: nút cộng, "Nhập mã hoặc dán link": mở màn nhập mã', (tester) async {
      final rig = await _pump(tester, rows: [_trip(TripRole.owner)]);
      await _tap(tester, find.byType(FloatingActionButton));
      expect(find.text('Nhập mã tham gia'), findsNothing);
      await _tap(tester, find.text('Nhập mã hoặc dán link'));

      expect(rig.navigator.calls, ['join-trip']);
    });

    testWidgets('TC-T235-12, 15: chưa có chuyến nào cũng có "Nhập mã hoặc dán link"; chữ 130% không tràn', (tester) async {
      final rig = await _pump(tester, size: const Size(360, 640), textScale: 1.3);
      expect(tester.takeException(), isNull);
      await _tap(tester, find.text('Nhập mã hoặc dán link'));

      expect(rig.navigator.calls, ['join-trip']);
    });

    testWidgets('TC-T235-13: quay lại từ màn nhập mã thì đọc lại chuyến và yêu cầu; hết phiên thì không', (tester) async {
      final launch = LaunchStore(onboarded: true, signedIn: true);
      final rig = await _pump(tester, launch: launch);
      int requests() => rig.members.calls.where((call) => call == 'requests').length;
      final (trips, waiting) = (rig.trips.fetches, requests());

      await _tap(tester, find.text('Nhập mã hoặc dán link'));
      expect((rig.trips.fetches, requests()), (trips + 1, waiting + 1));

      launch.signedIn = false;
      await _tap(tester, find.text('Nhập mã hoặc dán link'));
      expect(rig.navigator.calls, ['join-trip', 'join-trip']);
      expect((rig.trips.fetches, requests()), (trips + 1, waiting + 1));
    });

    testWidgets('chữ 130%, màn 360 × 640: dòng chờ không tràn, cao đủ 48dp', (tester) async {
      await _pump(
        tester,
        members: FakeTripMembersRepository(requests: const [_pending]),
        size: const Size(360, 640),
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
      final row = find.ancestor(of: find.text('Chuyến của Minh Anh'), matching: find.byType(InkWell)).first;
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
    });
  });

  group('RD-11d', () {
    testWidgets('Trưởng nhóm: có Thành viên và Điểm đến; Thành viên mở RD-13', (tester) async {
      final rig = await _pump(tester, rows: [_trip(TripRole.owner)], home: const _Opener());
      await _tap(tester, find.text('Mở'));

      expect(find.text('Điểm đến và ngày đi'), findsOneWidget);
      expect(find.text('Trò chuyện'), findsNothing, reason: 'bản chưa gắn cổng trò chuyện');
      await _tap(tester, find.text('Thành viên'));
      expect(rig.navigator.calls, ['members:$_tripId']);
    });

    testWidgets('đổi vai trò ở RD-13 rồi quay lại: các dòng theo vai trò mới', (tester) async {
      final rig = await _pump(tester, rows: [_trip(TripRole.owner)], home: const _Opener());
      await _tap(tester, find.text('Mở'));
      rig.trips.rows = [_trip(TripRole.editor)];
      await _tap(tester, find.text('Thành viên'));

      expect(find.text('Xoá chuyến đi'), findsNothing);
      expect(find.text('Rời chuyến đi'), findsOneWidget);
    });

    testWidgets('không phải Trưởng nhóm: không có Điểm đến và ngày đi, Chia sẻ, Xoá', (tester) async {
      for (final role in [TripRole.editor, TripRole.viewer]) {
        await _pump(tester, rows: [_trip(role)], home: const _Opener());
        await _tap(tester, find.text('Mở'));

        expect(find.text('Thành viên'), findsOneWidget, reason: role.name);
        expect(find.text('Điểm đến và ngày đi'), findsNothing, reason: role.name);
        expect(find.text('Chia sẻ chuyến đi'), findsNothing, reason: role.name);
        expect(find.text('Xoá chuyến đi'), findsNothing, reason: role.name);
        expect(find.text('Xuất lịch trình'), findsOneWidget, reason: role.name);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('rời chuyến: khoá dòng trong lúc gửi, xong thì đóng màn và báo nơi mở', (tester) async {
      final members = FakeTripMembersRepository()..gates['leave'] = Completer();
      final rig = await _pump(tester, rows: [_trip(TripRole.editor)], members: members, home: const _Opener());
      await _tap(tester, find.text('Mở'));
      await _tap(tester, find.text('Rời chuyến đi'));
      await tester.tap(find.text('Rời chuyến'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Rời chuyến đi'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(AlertDialog), findsNothing);

      members.gates['leave']!.complete();
      await tester.pumpAndSettle();

      expect(rig.members.calls.where((c) => c.startsWith('leave')), hasLength(1));
      expect(find.text('Đóng: left'), findsOneWidget);
      expect(find.text('Đã rời chuyến đi.'), findsOneWidget);
    });

    testWidgets('mình vừa thành Trưởng nhóm ở máy khác: báo câu của máy chủ và đọc lại', (tester) async {
      final members = FakeTripMembersRepository()
        ..failures['leave'] = apiFailure('TRIP_OWNER_CANNOT_LEAVE', 'Chuyển quyền trưởng nhóm trước khi rời chuyến.');
      final rig = await _pump(tester, rows: [_trip(TripRole.editor)], members: members, home: const _Opener());
      await _tap(tester, find.text('Mở'));
      await _tap(tester, find.text('Rời chuyến đi'));
      rig.trips.rows = [_trip(TripRole.owner)];
      await _tap(tester, find.text('Rời chuyến'));

      expect(find.text('Chuyển quyền trưởng nhóm trước khi rời chuyến.'), findsOneWidget);
      expect(find.text('Xoá chuyến đi'), findsOneWidget);
    });

    testWidgets('có cổng trò chuyện: "Trò chuyện" mở nhóm của chuyến', (tester) async {
      final rig = await _pump(tester, rows: [_trip(TripRole.viewer)], home: const _Opener(), chat: true);
      await _tap(tester, find.text('Mở'));
      await _tap(tester, find.text('Trò chuyện'));

      expect(rig.navigator.calls, ['trip-chat:$_tripId']);
    });
  });
}
