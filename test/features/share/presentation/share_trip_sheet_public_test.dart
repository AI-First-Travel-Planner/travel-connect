// TASK-050 · TC-04, TC-08 → TC-10, TC-12, TC-14: mức Công khai trong tấm Chia sẻ (đăng, sửa, gỡ bài).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/presentation/publish_post_screen.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

const _t = '01900000-0000-7000-8000-0000000c0001';

/// Máy chủ giả giữ trạng thái: đổi mức thật, `caption` theo ba trạng thái của contract.
class _FakeShareServer implements TripShareRepository {
  _FakeShareServer(this.share);

  TripShare share;
  Failure? failure;

  /// Có thì PUT chờ tới khi hoàn tất, để đóng màn giữa lúc đang lưu.
  Completer<void>? hold;
  final puts = <({ShareLevel level, bool showDates, bool showCost, String caption})>[];

  @override
  Future<Result<TripShare>> fetch(String tripId) async => Ok(share);

  @override
  Future<Result<TripShare>> update(
    String tripId, {
    required ShareLevel level,
    required bool showDates,
    required bool showCost,
    CaptionEdit caption = const CaptionKeep(),
  }) async {
    puts.add((
      level: level,
      showDates: showDates,
      showCost: showCost,
      caption: switch (caption) {
        CaptionKeep() => 'keep',
        CaptionClear() => 'null',
        CaptionSet(:final text) => 'set:$text',
      },
    ));
    await hold?.future;
    if (failure case final f?) return Err(f);
    return Ok(
      share = _share(
        level,
        showDates: showDates,
        showCost: showCost,
        caption: switch (caption) {
          CaptionKeep() => share.caption,
          CaptionClear() => null,
          CaptionSet(:final text) => text,
        },
      ),
    );
  }

  @override
  Future<Result<TripShare>> rotateLink(String tripId, {required String idempotencyKey}) async => Ok(share);
}

class _MockTrips extends Mock implements TripManageRepository {}

TripShare _share(ShareLevel level, {bool showDates = false, bool showCost = false, String? caption}) => TripShare(
  tripId: _t,
  level: level,
  linkUrl: level == ShareLevel.private ? null : 'https://x.test/s/abc',
  showDates: showDates,
  showCost: showCost,
  caption: caption,
);

const _trip = TripSummary(
  id: _t,
  title: 'Biển Đà Nẵng',
  destinations: [TripDestinationRef(destinationId: 'd1', name: 'Đà Nẵng', order: 1)],
  startDate: '2027-02-01',
  endDate: '2027-02-03',
  calendarDays: 3,
  phase: TripPhase.upcoming,
  scheduleStatus: ScheduleStatus.saved,
  myRole: TripRole.owner,
  membership: TripMembership(status: MembershipStatus.active),
);

void main() {
  late _MockTrips trips;

  setUp(() {
    trips = _MockTrips();
    when(
      () => trips.fetchTrips(
        phase: any(named: 'phase'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer(
      (_) async => const Ok(
        TripListResult(
          items: [_trip],
          pagination: (limit: 20, offset: 0, total: 1),
          counts: (ongoing: 0, upcoming: 1, past: 0),
        ),
      ),
    );
  });

  int reads() => verify(
    () => trips.fetchTrips(
      phase: any(named: 'phase'),
      limit: any(named: 'limit'),
      offset: any(named: 'offset'),
    ),
  ).callCount;

  /// Mở tấm từ RD-11, như người dùng.
  Future<void> openSheet(WidgetTester tester, _FakeShareServer server, {bool enabled = true}) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      appRoot(
        [
          tripShareRepositoryProvider.overrideWithValue(server),
          shareLevelsEnabledProvider.overrideWithValue(enabled),
          tripManageRepositoryProvider.overrideWith((ref, _) => trips),
        ],
        child: AppScope(
          state: AppState(),
          child: MaterialApp(theme: AppTheme.light(), home: const TripsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chia sẻ chuyến đi'));
    await tester.pumpAndSettle();
  }

  bool selected(WidgetTester tester, ShareLevel level) =>
      tester.widget<Semantics>(find.byKey(ValueKey('share-level-${level.name}-semantics'))).properties.selected!;

  bool enabledLevel(WidgetTester tester, ShareLevel level) =>
      tester.widget<InkWell>(find.byKey(ValueKey('share-level-${level.name}'))).onTap != null;

  String typed(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('TC-04 · chọn Công khai rồi đóng màn: không gọi máy chủ, vẫn Chỉ link', (tester) async {
    final server = _FakeShareServer(_share(ShareLevel.link));
    await openSheet(tester, server);

    await tapText(tester, 'Công khai');
    expect(find.text('Đăng lên Khám phá'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(PublishPostScreen), matching: find.byTooltip('Đóng')));
    await tester.pumpAndSettle();

    expect(find.byType(PublishPostScreen), findsNothing);
    expect(selected(tester, ShareLevel.link), isTrue);
    expect(server.puts, isEmpty);
  });

  group('TC-08 · đăng thành công', () {
    testWidgets('màn đóng, Công khai sáng, có dòng Sửa bài đăng; Hoàn tác về Chỉ link', (tester) async {
      final server = _FakeShareServer(_share(ShareLevel.link));
      await openSheet(tester, server);
      expect(find.text('Sửa bài đăng'), findsNothing);

      await tapText(tester, 'Công khai');
      await tester.enterText(find.byType(TextField), 'Ăn là chính');
      // Bật đúng một công tắc để bắt cả lỗi hoán đổi hai cờ.
      await tapText(tester, 'Ngày đi');
      await tapText(tester, 'Đăng');

      expect(find.byType(PublishPostScreen), findsNothing);
      expect(selected(tester, ShareLevel.public), isTrue);
      expect(find.text('Đã đăng lên Khám phá'), findsOneWidget);
      expect(find.text('Sửa bài đăng'), findsOneWidget);

      await tapText(tester, 'Hoàn tác');
      expect(server.puts, [
        (level: ShareLevel.public, showDates: true, showCost: false, caption: 'set:Ăn là chính'),
        (level: ShareLevel.link, showDates: false, showCost: false, caption: 'null'),
      ]);
      expect(selected(tester, ShareLevel.link), isTrue);
    });
  });

  group('TC-09 · sửa rồi gỡ bài', () {
    testWidgets('màn sửa điền sẵn, lưu, rồi Chỉ link gỡ khỏi Khám phá; Hoàn tác đăng lại', (tester) async {
      final server = _FakeShareServer(_share(ShareLevel.public, showCost: true, caption: 'Đi biển'));
      await openSheet(tester, server);

      await tapText(tester, 'Sửa bài đăng');
      expect(find.byType(PublishPostScreen), findsOneWidget);
      expect(find.text('Đăng lên Khám phá'), findsNothing);
      expect(typed(tester), 'Đi biển');
      expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Chi phí')).value, isTrue);

      await tester.enterText(find.byType(TextField), 'Đi núi');
      await tapText(tester, 'Chi phí');
      await tapText(tester, 'Lưu');
      expect(find.byType(PublishPostScreen), findsNothing);
      expect(find.text('Đã lưu bài đăng'), findsOneWidget);
      expect(find.text('Hoàn tác'), findsOneWidget);

      await tapText(tester, 'Chỉ link');
      expect(find.text('Đã gỡ khỏi Khám phá'), findsOneWidget);
      expect(selected(tester, ShareLevel.link), isTrue);

      await tapText(tester, 'Hoàn tác');
      expect(selected(tester, ShareLevel.public), isTrue);
      expect(server.share.caption, 'Đi núi');
      expect(server.puts, [
        (level: ShareLevel.public, showDates: false, showCost: false, caption: 'set:Đi núi'),
        (level: ShareLevel.link, showDates: false, showCost: false, caption: 'keep'),
        (level: ShareLevel.public, showDates: false, showCost: false, caption: 'keep'),
      ]);
    });

    testWidgets('gỡ bài lỗi: giữ Công khai, báo lỗi', (tester) async {
      final server = _FakeShareServer(_share(ShareLevel.public))..failure = const OfflineFailure();
      await openSheet(tester, server);

      await tapText(tester, 'Chỉ link');

      expect(selected(tester, ShareLevel.public), isTrue);
      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
    });

    testWidgets('gỡ rồi đăng lại: ô kể còn câu cũ', (tester) async {
      final server = _FakeShareServer(_share(ShareLevel.link, caption: 'Đi biển'));
      await openSheet(tester, server);

      await tapText(tester, 'Công khai');

      expect(find.text('Đăng lên Khám phá'), findsOneWidget);
      expect(typed(tester), 'Đi biển');
    });
  });

  testWidgets('TC-10 · đăng nhận 409 NOT_SHAREABLE: đóng màn, tấm khoá Chỉ link và Công khai', (tester) async {
    final server = _FakeShareServer(_share(ShareLevel.private))
      ..failure = const ApiFailure(
        code: 'COMMUNITY_TRIP_NOT_SHAREABLE',
        messageVi: 'Chọn xong lịch trình rồi mới chia sẻ được.',
      );
    await openSheet(tester, server);
    await tapText(tester, 'Công khai');

    await tapText(tester, 'Đăng');

    expect(find.byType(PublishPostScreen), findsNothing);
    expect(enabledLevel(tester, ShareLevel.link), isFalse);
    expect(enabledLevel(tester, ShareLevel.public), isFalse);
    expect(find.text('Chọn xong lịch trình rồi mới chia sẻ được.'), findsOneWidget);
  });

  group('đóng màn trong lúc đang lưu: tấm tự báo kết quả', () {
    Future<void> closeWhileSaving(WidgetTester tester, _FakeShareServer server, {bool systemBack = false}) async {
      await openSheet(tester, server);
      await tapText(tester, 'Công khai');
      final hold = server.hold = Completer<void>();
      await tester.tap(find.text('Đăng'));
      await tester.pump();
      if (systemBack) {
        await tester.binding.handlePopRoute();
      } else {
        await tester.tap(find.descendant(of: find.byType(PublishPostScreen), matching: find.byTooltip('Đóng')));
      }
      // Kết quả về khi màn còn đang trượt ra: không được đóng nhầm tấm.
      await tester.pump(const Duration(milliseconds: 50));
      hold.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PublishPostScreen), findsNothing);
    }

    for (final systemBack in [false, true]) {
      testWidgets('thành công (nút quay lại của máy: $systemBack): báo đã đăng, có Hoàn tác', (tester) async {
        await closeWhileSaving(tester, _FakeShareServer(_share(ShareLevel.link)), systemBack: systemBack);

        expect(selected(tester, ShareLevel.public), isTrue);
        expect(find.text('Đã đăng lên Khám phá'), findsOneWidget);
        expect(find.text('Hoàn tác'), findsOneWidget);
      });
    }

    testWidgets('lỗi: giữ Chỉ link, báo lỗi', (tester) async {
      await closeWhileSaving(tester, _FakeShareServer(_share(ShareLevel.link))..failure = const ServerFailure());

      expect(selected(tester, ShareLevel.link), isTrue);
      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
    });

    testWidgets('404: đóng tấm, báo chuyến không còn', (tester) async {
      await closeWhileSaving(
        tester,
        _FakeShareServer(_share(ShareLevel.link))..failure = const ApiFailure(code: 'TRIP_NOT_FOUND'),
      );

      expect(find.text('Ai xem được chuyến đi này?'), findsNothing);
      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
    });
  });

  testWidgets('Hoàn tác nhận 404 TRIP_NOT_FOUND: đóng tấm, báo chuyến không còn', (tester) async {
    final server = _FakeShareServer(_share(ShareLevel.public));
    await openSheet(tester, server);
    await tapText(tester, 'Chỉ link');
    server.failure = const ApiFailure(code: 'TRIP_NOT_FOUND');

    await tapText(tester, 'Hoàn tác');

    expect(find.text('Ai xem được chuyến đi này?'), findsNothing);
    expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
  });

  group('TC-12 · cờ tắt', () {
    testWidgets('mức link: không có Công khai, không có Sửa bài đăng', (tester) async {
      final server = _FakeShareServer(_share(ShareLevel.link));
      await openSheet(tester, server, enabled: false);

      expect(find.text('Công khai'), findsNothing);
      expect(find.text('Sửa bài đăng'), findsNothing);
      expect(server.puts, isEmpty);
    });

    testWidgets('mức public: Công khai đang chọn và khoá, chạm không mở màn', (tester) async {
      final server = _FakeShareServer(_share(ShareLevel.public, caption: 'Đi biển'));
      await openSheet(tester, server, enabled: false);

      expect(selected(tester, ShareLevel.public), isTrue);
      expect(enabledLevel(tester, ShareLevel.public), isFalse);
      await tapText(tester, 'Công khai');

      expect(find.byType(PublishPostScreen), findsNothing);
      expect(find.text('Chỉ link'), findsNothing);
      expect(find.text('Sửa bài đăng'), findsNothing);
      expect(server.puts, isEmpty);
    });
  });

  testWidgets('TC-14 · đăng nhận 404 TRIP_NOT_FOUND: đóng màn và tấm, báo, đọc lại danh sách một lần', (tester) async {
    final server = _FakeShareServer(_share(ShareLevel.link))..failure = const ApiFailure(code: 'TRIP_NOT_FOUND');
    await openSheet(tester, server);
    expect(reads(), 1);
    await tapText(tester, 'Công khai');

    await tapText(tester, 'Đăng');

    expect(find.byType(PublishPostScreen), findsNothing);
    expect(find.text('Ai xem được chuyến đi này?'), findsNothing);
    expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
    expect(reads(), 1);
  });
}
