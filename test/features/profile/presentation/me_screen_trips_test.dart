// TASK-172 · TC-T172-3 → 13: chuyến đi thật, bản đồ đã tới, mức ai xem được ở Trang cá nhân (RD-36).
// TASK-189 · TC-T189-11 → 15, 18: bài check-in thật của mình.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/shared/visited_map/presentation/visited_map.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_photos_screen.dart';
import 'package:travel_connect/features/checkin/state/checkin_places_controller.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/presentation/widgets/trip_card.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/core/shared/community/presentation/shared_trip_ticket.dart';
import 'package:travel_connect/core/shared/community/state/person_checkins.dart';
import 'package:travel_connect/core/shared/trip_list/presentation/trip_ticket.dart';
import 'package:travel_connect/features/share/domain/my_trip_shares.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/presentation/share_trip_sheet.dart';
import 'package:travel_connect/features/share/state/my_trip_shares_provider.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';

import '../../../support/fake_checkin_repository.dart';
import '../../../support/fake_community_navigator.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

class _Trips implements TripManageRepository {
  _Trips(this.rows);

  List<TripSummary> rows;
  Failure? failure;
  Completer<void>? gate;
  int reads = 0;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    reads++;
    await gate?.future;
    if (failure case final f?) return Err(f);
    return Ok(TripListResult(
      items: rows,
      pagination: (limit: limit, offset: 0, total: rows.length),
      counts: (ongoing: 0, upcoming: 0, past: 0),
    ));
  }

  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) async => const Err(ServerFailure());
  @override
  Future<Result<TripDeletionPreview>> fetchDeletionPreview(String tripId) async => const Err(ServerFailure());
  @override
  Future<Result<DeletedTrip>> deleteTrip(String tripId) async => const Err(ServerFailure());
}

class _Shares implements MyTripSharesRepository {
  _Shares([this.levels = const {}]);

  Map<String, ShareLevel?> levels;
  Failure? failure;
  Completer<void>? gate;
  int reads = 0;

  @override
  Future<Result<Map<String, ShareLevel?>>> fetchLevels() async {
    reads++;
    await gate?.future;
    if (failure case final f?) return Err(f);
    return Ok(levels);
  }

  @override
  Future<Result<String?>> findTripId(String sharedTripId) async => const Ok(null);
}

/// Bài check-in máy chủ trả cho trang của mình; mặc định chưa có bài nào.
class _People extends MockCommunityRepository {
  _People([this.checkins = const []]) : super(latency: Duration.zero);

  List<CheckinPost> checkins;
  int? total;
  Failure? failure;
  Completer<void>? gate;

  /// Mã tài khoản của từng lần đọc.
  final reads = <String>[];

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) async {
    reads.add(accountId);
    await gate?.future;
    if (failure case final f?) return Err(f);
    return Ok(CommunityPage(items: checkins, total: total ?? checkins.length));
  }
}

CheckinPost _checkin(String id, {String? city = 'Huế', PostVisibility visibility = PostVisibility.public}) => CheckinPost(
  id: id,
  author: const AuthorRef(accountId: FakeProfileRepository.demoAccountId, displayName: 'Hoài An'),
  isMine: true,
  place: PostPlace(placeId: 'p-$id', name: 'Nơi $id', destinationName: city),
  publishedAt: DateTime(2026, 12, 28),
  visibility: visibility,
);

class _MockShare extends Mock implements TripShareRepository {}

TripSummary _trip(
  String id,
  List<String> places, {
  TripPhase phase = TripPhase.past,
  ScheduleStatus status = ScheduleStatus.saved,
  String? start = '2026-12-20',
  String? end = '2026-12-22',
  int? days = 3,
  String? title,
  TripRole role = TripRole.owner,
}) => TripSummary(
  id: id,
  title: title ?? places.join(', '),
  destinations: [
    for (final (i, name) in places.indexed) TripDestinationRef(destinationId: 'd-$name', name: name, order: i + 1),
  ],
  startDate: start,
  endDate: end,
  calendarDays: days,
  phase: phase,
  scheduleStatus: status,
  myRole: role,
  membership: const TripMembership(status: MembershipStatus.active),
  nextActivityKnown: false,
);

/// Một phiên đăng nhập; đổi [trips], [shares] rồi [switchAccount] để thành tài khoản khác.
class _Page {
  _Page(this.trips, this.shares, [_People? people]) : people = people ?? _People();

  _People people;
  _Trips trips;
  _Shares shares;
  final navigator = FakeCommunityNavigator();
  final profile = FakeProfileRepository();
  final share = _MockShare();

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 1600), double textScale = 1}) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = size * 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(profile),
        tripManageRepositoryProvider.overrideWith((ref, _) => trips),
        myTripSharesRepositoryProvider.overrideWith((ref) {
          ref.watch(communitySessionProvider);
          return shares;
        }),
        tripShareRepositoryProvider.overrideWithValue(share),
        shareLevelsEnabledProvider.overrideWithValue(true),
        communityNavigatorProvider.overrideWithValue(navigator),
        peopleRepositoryProvider.overrideWith((ref) {
          ref.watch(communitySessionProvider);
          return people;
        }),
        feedRepositoryProvider.overrideWithValue(people),
        safetyRepositoryProvider.overrideWithValue(people),
        checkinRepositoryProvider.overrideWithValue(FakeCheckinRepository()),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const MeScreen(),
        ),
      ),
    ));
    await tester.pump();
  }

  /// Như app khi đăng xuất rồi đăng nhập tài khoản khác.
  void switchAccount(WidgetTester tester, _Trips trips, _Shares shares, [_People? people]) {
    this.trips = trips;
    this.shares = shares;
    if (people != null) this.people = people;
    ProviderScope.containerOf(tester.element(find.byType(MeScreen)))
      ..invalidate(communitySessionProvider)
      ..invalidate(tripManageRepositoryProvider);
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Chạm rồi còn đang tải: vòng quay chạy mãi nên không `pumpAndSettle` được.
Future<void> _tapWhileLoading(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Nhãn thẻ có thể kèm số: "Chuyến đi 3".
Finder _tab(String name) => find.byWidgetPredicate(
  (w) => w is Text && RegExp('^${RegExp.escape(name)}( \\d+)?\$').hasMatch(w.data ?? ''),
);

Finder _card(String title) => find.ancestor(of: find.text(title), matching: find.byType(TripCard));
Finder _onCard(String title, String text) => find.descendant(of: _card(title), matching: find.text(text));
Finder _seeButton(String title) => find.bySemanticsLabel(L10n.meWhoSees(title));
Finder _inSheet(Finder f) => find.descendant(of: find.byType(BottomSheet), matching: f);

void main() {
  testWidgets('TC-T172-3 · ba chuyến ở thẻ Chuyến đi và Tất cả, đúng thứ tự RD-11, có số ở nhãn', (tester) async {
    final page = _Page(
      _Trips([
        _trip('past', ['Huế']),
        _trip('next', ['Đà Lạt'], phase: TripPhase.upcoming, start: '2027-02-01', end: '2027-02-03'),
        _trip('now', ['Hội An'], phase: TripPhase.ongoing, start: '2026-12-29', end: '2027-01-02', days: 5),
      ]),
      _Shares(),
    );
    await page.open(tester);
    await tester.pumpAndSettle();

    void expectThree() {
      expect(tester.widgetList<TripCard>(find.byType(TripCard)).map((c) => c.trip.id), ['now', 'next', 'past']);
      // Sang cho đổi 31/12/2026 (mẫu vé): khoảng ngày và tình trạng là hai chỗ trên vé, trước đó chung một dòng.
      // Sang chốt 31/12/2026 (BUG-060): ngày trên vé ghi đủ hai chữ số.
      for (final (title, dates, phase) in [
        ('Hội An', '29/12 – 02/01/2027', L10n.meTripOngoing),
        ('Đà Lạt', '01/02 – 03/02/2027', L10n.meTripUpcoming),
        ('Huế', '20/12 – 22/12/2026', L10n.meTripFinished),
      ]) {
        expect(_onCard(title, dates), findsOneWidget);
        expect(_onCard(title, phase), findsOneWidget);
      }
      expect(_onCard('Hội An', '5'), findsOneWidget);
      expect(find.textContaining(L10n.meTripPeople), findsNothing);
    }

    expectThree();
    await _tap(tester, find.text('${L10n.meTabTrips} 3'));
    expectThree();
  });

  testWidgets('TASK-037 · chuyến mình không phải Trưởng nhóm: không có nút đổi mức xem', (tester) async {
    final page = _Page(
      _Trips([
        _trip('1', ['Huế']),
        _trip('2', ['Hội An'], role: TripRole.viewer),
      ]),
      _Shares(),
    );
    await page.open(tester);
    await tester.pumpAndSettle();

    expect(_seeButton('Huế'), findsOneWidget);
    expect(find.text('Hội An'), findsWidgets);
    expect(_seeButton('Hội An'), findsNothing);

    // Xem lưới: vé của chuyến đó cũng không có nhãn mức xem.
    await _tap(tester, find.bySemanticsLabel(_vi.profileViewGrid));
    expect(find.byType(TripTicketTile), findsNWidgets(2));
    expect(find.byType(TripLevelBadge), findsOneWidget);
  });

  testWidgets('TC-T172-4 · chuyến chưa lưu lịch ghi câu trạng thái của RD-11', (tester) async {
    final page = _Page(
      _Trips([
        _trip('1', ['Huế'], status: ScheduleStatus.none),
        _trip('2', ['Hội An'], status: ScheduleStatus.planning),
        _trip('3', ['Đà Lạt'], status: ScheduleStatus.optionsReady),
        _trip('4', ['Hà Nội'], status: ScheduleStatus.failed),
        _trip('5', ['Sa Pa'], status: ScheduleStatus.mismatch),
      ]),
      _Shares(),
    );
    await page.open(tester, size: const Size(400, 2400));
    await tester.pumpAndSettle();

    expect(_onCard('Huế', 'Chưa có lịch trình'), findsOneWidget);
    expect(_onCard('Hội An', 'AI đang lên lịch trình'), findsOneWidget);
    expect(_onCard('Đà Lạt', 'Có 3 phương án, chọn một'), findsOneWidget);
    expect(_onCard('Hà Nội', 'Chưa lên được lịch trình'), findsOneWidget);
    expect(_onCard('Sa Pa', 'Lịch trình chưa khớp'), findsOneWidget);
    expect(find.textContaining(L10n.meTripFinished), findsNothing);
  });

  testWidgets('§4 · thiếu ngày ghi "chưa xác định", thiếu số ngày thì ẩn ô Ngày', (tester) async {
    final page = _Page(
      _Trips([
        _trip('1', ['Huế'], phase: TripPhase.unknown, start: null, end: null, days: null),
      ]),
      _Shares(),
    );
    await page.open(tester);
    await tester.pumpAndSettle();

    expect(_onCard('Huế', 'chưa xác định'), findsOneWidget);
    expect(find.textContaining(L10n.meTripDays), findsNothing);
    // Chưa rõ ngày thì không biết đã tới hay chưa.
    expect(find.byType(VisitedMap), findsNothing);
  });

  testWidgets('TC-T172-5 · chạm chuyến mở đúng mã; quay về đọc lại, vẫn giữ danh sách cũ trong lúc chờ', (tester) async {
    final page = _Page(_Trips([_trip('t-hue', ['Huế']), _trip('t-hoian', ['Hội An'])]), _Shares());
    await page.open(tester);
    await tester.pumpAndSettle();
    final before = page.trips.reads;
    page.trips.gate = Completer<void>();

    await tester.ensureVisible(find.text('Hội An'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hội An'));
    await tester.pump();
    await tester.pump();

    expect(page.navigator.calls, ['trip-summary:t-hoian']);
    expect(page.trips.reads, before + 1);
    expect(find.byType(TripCard), findsNWidgets(2));

    page.trips
      ..rows = [_trip('t-hue', ['Huế'])]
      ..gate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(TripCard), findsOneWidget);
  });

  testWidgets('FR-T172-6 · Trang chủ đang giữ danh sách: mở Trang cá nhân vẫn đọc lại', (tester) async {
    final page = _Page(_Trips([_trip('1', ['Huế'])]), _Shares());
    await page.open(tester);
    await tester.pumpAndSettle();
    expect(page.trips.reads, 1);

    // Màn đầu còn nằm dưới và giữ provider, như Trang chủ.
    Navigator.of(tester.element(find.byType(MeScreen))).push(MaterialPageRoute<void>(builder: (_) => const MeScreen()));
    await tester.pumpAndSettle();
    expect(page.trips.reads, 2);
  });

  group('mức ai xem được', () {
    testWidgets('TC-T172-6 · Chỉ link, Công khai, chuyến vắng mặt là Riêng tư', (tester) async {
      final page = _Page(
        _Trips([_trip('1', ['Huế']), _trip('2', ['Hội An']), _trip('3', ['Đà Lạt'])]),
        _Shares({'1': ShareLevel.link, '2': ShareLevel.public}),
      );
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(_onCard('Huế', '${L10n.meTripKind} · ${L10n.meLinkOnly}'), findsOneWidget);
      expect(_onCard('Hội An', '${L10n.meTripKind} · ${L10n.mePublic}'), findsOneWidget);
      expect(_onCard('Đà Lạt', '${L10n.meTripKind} · ${L10n.mePrivate}'), findsOneWidget);
    });

    testWidgets('TC-T172-7 · đang chờ, lỗi: chuyến vẫn hiện, không có mức và nút, không có câu lỗi', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Huế'])]), _Shares()..gate = Completer<void>());
      await page.open(tester);
      await tester.pumpAndSettle();

      void expectUnknown() {
        expect(_onCard('Huế', L10n.meTripKind), findsOneWidget);
        expect(find.textContaining(L10n.mePrivate), findsNothing);
        expect(_seeButton('Huế'), findsNothing);
        expect(find.byType(StateView), findsNothing);
      }

      expectUnknown();
      page.shares
        ..failure = const ServerFailure()
        ..gate!.complete();
      await tester.pumpAndSettle();
      expectUnknown();
    });

    testWidgets('TC-T172-7 · mức lạ chỉ ẩn ở đúng chuyến đó', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Huế']), _trip('2', ['Hội An'])]), _Shares({'1': null}));
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(_onCard('Huế', L10n.meTripKind), findsOneWidget);
      expect(_seeButton('Huế'), findsNothing);
      expect(_onCard('Hội An', '${L10n.meTripKind} · ${L10n.mePrivate}'), findsOneWidget);
      expect(_seeButton('Hội An'), findsOneWidget);
    });

    testWidgets('TC-T172-8 · nút mở tấm RD-14 của đúng chuyến, đóng tấm thì hiện mức mới', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Huế']), _trip('2', ['Hội An'])]), _Shares());
      when(() => page.share.fetch('2')).thenAnswer(
        (_) async => const Ok(TripShare(tripId: '2', level: ShareLevel.private, showDates: false, showCost: false)),
      );
      await page.open(tester);
      await tester.pumpAndSettle();
      final reads = page.trips.reads;

      await _tap(tester, _seeButton('Hội An'));
      expect(tester.widget<ShareTripSheet>(find.byType(ShareTripSheet)).trip.id, '2');

      page.shares.levels = {'2': ShareLevel.public};
      await _tap(tester, _inSheet(find.byIcon(Icons.close)));
      expect(find.byType(ShareTripSheet), findsNothing);
      expect(_onCard('Hội An', '${L10n.meTripKind} · ${L10n.mePublic}'), findsOneWidget);
      expect(_onCard('Huế', '${L10n.meTripKind} · ${L10n.mePrivate}'), findsOneWidget);
      expect(page.trips.reads, reads);
    });

    testWidgets('TC-T172-8 · đóng tấm, đang đọc lại thì ẩn mức cũ và nút', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Huế'])]), _Shares({'1': ShareLevel.public}));
      when(() => page.share.fetch('1')).thenAnswer(
        (_) async => const Ok(TripShare(tripId: '1', level: ShareLevel.public, showDates: false, showCost: false)),
      );
      await page.open(tester);
      await tester.pumpAndSettle();
      expect(_onCard('Huế', '${L10n.meTripKind} · ${L10n.mePublic}'), findsOneWidget);

      await _tap(tester, _seeButton('Huế'));
      page.shares
        ..levels = {'1': ShareLevel.link}
        ..gate = Completer<void>();
      await _tap(tester, _inSheet(find.byIcon(Icons.close)));
      expect(_onCard('Huế', L10n.meTripKind), findsOneWidget);
      expect(_seeButton('Huế'), findsNothing);

      page.shares.gate!.complete();
      await tester.pumpAndSettle();
      expect(_onCard('Huế', '${L10n.meTripKind} · ${L10n.meLinkOnly}'), findsOneWidget);
      expect(_seeButton('Huế'), findsOneWidget);
    });

    testWidgets('FR-T172-6 · đổi mức trong lịch trình rồi quay về: hiện mức mới', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Huế'])]), _Shares());
      await page.open(tester);
      await tester.pumpAndSettle();
      expect(_onCard('Huế', '${L10n.meTripKind} · ${L10n.mePrivate}'), findsOneWidget);
      final reads = page.shares.reads;

      page.shares.levels = {'1': ShareLevel.public};
      await _tap(tester, find.text('Huế').last);
      expect(page.navigator.calls, ['trip-summary:1']);
      expect(page.shares.reads, reads + 1);
      expect(_onCard('Huế', '${L10n.meTripKind} · ${L10n.mePublic}'), findsOneWidget);
    });

    testWidgets('TC-T172-8 · tấm báo chuyến không còn: báo và đọc lại danh sách', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Huế'])]), _Shares());
      when(() => page.share.fetch('1')).thenAnswer(
        (_) async => const Err(
          ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi.', messageEn: 'Trip not found.'),
        ),
      );
      await page.open(tester);
      await tester.pumpAndSettle();
      final reads = page.trips.reads;
      page.trips.rows = [];

      await _tap(tester, _seeButton('Huế'));
      expect(find.byType(ShareTripSheet), findsNothing);
      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
      expect(page.trips.reads, reads + 1);
      expect(find.byType(TripCard), findsNothing);
    });
  });

  group('TC-T172-9 · bản đồ đã tới', () {
    testWidgets('tính chuyến đang đi và đã đi, bỏ chuyến sắp đi; tấm thành phố có đúng chuyến đó', (tester) async {
      final page = _Page(
        _Trips([
          _trip('hue', ['Huế']),
          _trip('hcm', ['TP.HCM'], phase: TripPhase.ongoing),
          // Chuyến sắp đi cũng tới TP.HCM: không được tính vào tấm thành phố.
          _trip('dalat', ['Đà Lạt', 'Hồ Chí Minh'], phase: TripPhase.upcoming),
        ]),
        _Shares(),
      );
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(find.text(L10n.meBeenTo(2)), findsOneWidget);
      expect(tester.widget<VisitedMap>(find.byType(VisitedMap)).cities.map((c) => c.name), ['TP.HCM', 'Huế']);

      final reads = page.trips.reads;
      await _tap(tester, find.bySemanticsLabel('TP.HCM'));
      expect(_inSheet(find.text(L10n.meTripsInCity(1))), findsOneWidget);
      await _tap(tester, _inSheet(find.text(L10n.meTripCity('TP.HCM'))));
      expect(page.navigator.calls, ['trip-summary:hcm']);
      expect(find.byType(BottomSheet), findsNothing);
      expect(page.trips.reads, reads + 1);
    });

    testWidgets('"TP.HCM" và "Hồ Chí Minh" là một thành phố, tấm có cả hai chuyến', (tester) async {
      final page = _Page(_Trips([_trip('1', ['TP.HCM']), _trip('2', ['Hồ Chí Minh'])]), _Shares());
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(find.text(L10n.meBeenTo(1)), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('TP.HCM'));
      expect(_inSheet(find.text(L10n.meTripsInCity(2))), findsOneWidget);
    });

    testWidgets('chỉ có chuyến sắp đi, hoặc nơi đã đi không có toạ độ: không có bản đồ', (tester) async {
      final page = _Page(
        _Trips([
          _trip('1', ['Đà Lạt'], phase: TripPhase.upcoming),
          _trip('2', ['Phú Quốc']),
          _trip('3', ['Nơi lạ']),
        ]),
        _Shares(),
      );
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(find.byType(TripCard), findsNWidgets(3));
      expect(find.byType(VisitedMap), findsNothing);
      expect(find.textContaining('Đã tới'), findsNothing);
    });
  });

  group('TC-T172-10 · đang tải, lỗi, mất mạng', () {
    testWidgets('đang tải: StateView ở thẻ, nhãn không có số, chưa có bản đồ, chưa báo rỗng', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Huế'])])..gate = Completer<void>(), _Shares());
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(find.byType(StateView), findsOneWidget);
      expect(find.text(L10n.meTabTrips), findsOneWidget);
      expect(find.byType(VisitedMap), findsNothing);
      expect(find.text(L10n.meEmptyAllTitle), findsNothing);
      expect(find.text('Hoài An'), findsOneWidget);
      await _tapWhileLoading(tester, _tab(L10n.meTabTrips));
      expect(find.byType(StateView), findsOneWidget);
      expect(find.text(L10n.meEmptyTripsTitle), findsNothing);

      page.trips.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(StateView), findsNothing);
      expect(find.byType(TripCard), findsOneWidget);
    });

    for (final (name, failure, message) in [
      ('500', const ServerFailure(), _vi.stateErrorMessage),
      ('mất mạng', const OfflineFailure(), _vi.stateOfflineMessage),
    ]) {
      testWidgets('$name: câu lỗi ở hai thẻ, không báo rỗng; Thử lại thì hiện danh sách', (tester) async {
        final page = _Page(_Trips([_trip('1', ['Huế'])])..failure = failure, _Shares());
        await page.open(tester);
        await tester.pumpAndSettle();

        expect(find.text(message), findsOneWidget);
        expect(find.text(L10n.meEmptyAllTitle), findsNothing);
        await _tap(tester, _tab(L10n.meTabTrips));
        expect(find.text(message), findsOneWidget);
        expect(find.text(L10n.meEmptyTripsTitle), findsNothing);
        expect(find.byType(VisitedMap), findsNothing);
        expect(find.text('Hoài An'), findsOneWidget);
        expect(find.byKey(const Key('me-edit')), findsOneWidget);

        page.trips.failure = null;
        await _tap(tester, find.text(_vi.stateRetry));
        expect(find.byType(TripCard), findsOneWidget);
        expect(find.byType(VisitedMap), findsOneWidget);
        expect(find.text(message), findsNothing);
      });
    }

    testWidgets('đọc lại bị lỗi khi đang có danh sách: hiện câu lỗi, ẩn bản đồ', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Huế'])]), _Shares());
      await page.open(tester);
      await tester.pumpAndSettle();
      expect(find.byType(VisitedMap), findsOneWidget);

      page.trips.failure = const OfflineFailure();
      await _tap(tester, find.text('Huế').last);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.byType(TripCard), findsNothing);
      expect(find.byType(VisitedMap), findsNothing);

      // Thử lại: đang tải, không còn câu lỗi, cũng không hiện lại danh sách cũ.
      page.trips
        ..failure = null
        ..gate = Completer<void>();
      await _tapWhileLoading(tester, find.text(_vi.stateRetry));
      expect(find.byType(StateView), findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsNothing);
      expect(find.byType(TripCard), findsNothing);
      expect(find.byType(VisitedMap), findsNothing);

      page.trips.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(TripCard), findsOneWidget);
    });
  });

  testWidgets('TC-T172-11, TC-T192-20 · danh sách rỗng: hai thẻ mời lên lịch, thẻ Check-in mở bước chụp ảnh',
      (tester) async {
    final page = _Page(_Trips([]), _Shares());
    await page.open(tester);
    await tester.pumpAndSettle();
    void expectNoCheckinButton() => expect(find.widgetWithText(AppButton, L10n.meCheckin), findsNothing);

    expect(find.text(L10n.meEmptyAllTitle), findsOneWidget);
    expect(find.text('Kể nơi bạn muốn đến, AI sẽ lên lịch.'), findsOneWidget);
    expect(find.widgetWithText(AppButton, L10n.homePlan), findsOneWidget);
    expectNoCheckinButton();

    await _tap(tester, _tab(L10n.meTabCheckin));
    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
    expect(find.text(L10n.meEmptyCheckinTitle), findsOneWidget);
    expect(find.text('Sắp có'), findsNothing);
    expect(find.widgetWithText(AppButton, L10n.homePlan), findsNothing);
    await _tap(tester, find.widgetWithText(AppButton, L10n.meCheckin));
    expect(find.byType(CheckinPhotosScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CheckinPhotosScreen), findsNothing);

    await _tap(tester, _tab(L10n.meTabTrips));
    expect(find.text(L10n.meEmptyTripsTitle), findsOneWidget);
    expect(find.text('Kể nơi bạn muốn đến, AI sẽ lên lịch.'), findsOneWidget);
    expectNoCheckinButton();
    final reads = page.trips.reads;
    await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
    expect(page.navigator.calls, ['create-trip']);
    expect(page.trips.reads, reads + 1);
  });

  testWidgets('TC-T172-11 · thẻ Check-in không phụ thuộc mạng', (tester) async {
    final page = _Page(_Trips([])..failure = const OfflineFailure(), _Shares());
    await page.open(tester);
    await tester.pumpAndSettle();
    await _tap(tester, _tab(L10n.meTabCheckin));
    expect(find.widgetWithText(AppButton, L10n.meCheckin), findsOneWidget);
    expect(find.byType(StateView), findsNothing);
  });

  group('TASK-189 · check-in của mình', () {
    ProviderContainer container(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(MeScreen, skipOffstage: false)));

    testWidgets('TC-T189-11, AC-T189-2 · bài thật kể cả Chỉ mình tôi, xếp trước chuyến; chạm thì mở bài', (tester) async {
      final page = _Page(
        _Trips([_trip('1', ['Hội An'])]),
        _Shares(),
        _People([_checkin('c1'), _checkin('c2', visibility: PostVisibility.private)]),
      );
      await page.open(tester, size: const Size(400, 3200));
      await tester.pumpAndSettle();

      expect(page.people.reads, [FakeProfileRepository.demoAccountId]);
      expect(find.byType(PostCard), findsNWidgets(2));
      expect(
        tester.getTopLeft(find.byType(PostCard).last).dy,
        lessThan(tester.getTopLeft(find.byType(TripCard)).dy),
      );
      expect(find.text('${L10n.meTabCheckin} 2'), findsOneWidget);

      await _tap(tester, find.text('${L10n.meTabCheckin} 2'));
      expect(find.byType(PostCard), findsNWidgets(2));
      expect(find.byType(TripCard), findsNothing);
      await _tap(tester, find.bySemanticsLabel('Mở ảnh 1 của Nơi c2'));
      expect(page.navigator.calls, ['post:c2']);
    });

    testWidgets('TASK-193 · chạm tên mình trên thẻ bài không mở chồng trang cá nhân', (tester) async {
      final page = _Page(_Trips([]), _Shares(), _People([_checkin('c1')]));
      await page.open(tester);
      await tester.pumpAndSettle();
      final name = find.descendant(of: find.byType(PostCard), matching: find.text('Hoài An'));
      await tester.ensureVisible(name);
      await tester.pumpAndSettle();
      await tester.tap(name, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(page.navigator.calls, isEmpty);
    });

    testWidgets('A3 · quá 50 bài thì số trên thẻ là tổng của máy chủ', (tester) async {
      final page = _Page(_Trips([]), _Shares(), _People([_checkin('c1')])..total = 73);
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(find.text('${L10n.meTabCheckin} 73'), findsOneWidget);
    });

    testWidgets('TC-T189-12 · đang tải: khung chờ ở hai thẻ, chưa báo rỗng, chuyến vẫn hiện', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Hội An'])]), _Shares(), _People()..gate = Completer<void>());
      await page.open(tester);
      await tester.pump();
      await tester.pump();

      expect(find.byType(StateView), findsOneWidget);
      expect(find.byType(TripCard), findsOneWidget);
      expect(find.text(L10n.meTabCheckin), findsOneWidget);
      await _tapWhileLoading(tester, _tab(L10n.meTabCheckin));
      expect(find.byType(StateView), findsOneWidget);
      expect(find.text(L10n.meEmptyCheckinTitle), findsNothing);

      page.people.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(StateView), findsNothing);
      expect(find.text(L10n.meEmptyCheckinTitle), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.meCheckin), findsOneWidget);
    });

    testWidgets('§4 · chưa có chuyến, check-in đang tải: chưa ghi "Chưa có gì ở đây"', (tester) async {
      final page = _Page(_Trips([]), _Shares(), _People()..gate = Completer<void>());
      await page.open(tester);
      await tester.pump();
      await tester.pump();

      expect(find.text(L10n.meEmptyAllTitle), findsNothing);

      page.people.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(L10n.meEmptyAllTitle), findsOneWidget);
    });

    testWidgets('TC-T189-12, AC-T189-4 · mất mạng: câu lỗi ở hai thẻ, chuyến vẫn hiện; Thử lại chỉ đọc check-in',
        (tester) async {
      final page = _Page(
        _Trips([_trip('1', ['Hội An'])]),
        _Shares(),
        _People([_checkin('c1')])..failure = const OfflineFailure(),
      );
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.byType(TripCard), findsOneWidget);
      expect(find.text(L10n.meTabCheckin), findsOneWidget);
      await _tap(tester, _tab(L10n.meTabTrips));
      expect(find.text(_vi.stateOfflineMessage), findsNothing);
      await _tap(tester, _tab(L10n.meTabCheckin));
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(L10n.meEmptyCheckinTitle), findsNothing);

      final trips = page.trips.reads;
      page.people.failure = null;
      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.byType(PostCard), findsOneWidget);
      expect((page.people.reads.length, page.trips.reads), (2, trips));
    });

    testWidgets('TC-T189-18 · check-in lỗi, chưa có chuyến: vẫn có Thử lại và lời mời lên lịch', (tester) async {
      final page = _Page(_Trips([]), _Shares(), _People()..failure = const ServerFailure());
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsOneWidget);
      expect(find.text(L10n.meEmptyAllTitle), findsNothing);
      await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
      expect(page.navigator.calls, ['create-trip']);
    });

    testWidgets('TC-T189-13, AC-T189-3 · thành phố của check-in lên bản đồ, tấm ghi "1 check-in", chạm thì mở bài',
        (tester) async {
      final page = _Page(_Trips([]), _Shares(), _People([_checkin('c1'), _checkin('c2', city: 'Nơi lạ')]));
      await page.open(tester);
      await tester.pumpAndSettle();

      expect(tester.widget<VisitedMap>(find.byType(VisitedMap)).cities.map((c) => c.name), ['Huế']);
      await _tap(tester, find.bySemanticsLabel('Huế'));
      expect(_inSheet(find.text('1 check-in')), findsOneWidget);
      expect(_inSheet(find.text('Nơi c2')), findsNothing);

      await _tap(tester, _inSheet(find.text('Nơi c1')));
      expect(page.navigator.calls, ['post:c1']);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('§4 · hồ sơ còn chờ: thẻ Check-in đang tải, chưa đọc bài; có hồ sơ thì đọc', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Hội An'])]), _Shares(), _People([_checkin('c1')]));
      page.profile.fetchGate = Completer<void>();
      await page.open(tester);
      await tester.pump();
      await _tapWhileLoading(tester, _tab(L10n.meTabCheckin));

      expect(page.people.reads, isEmpty);
      expect(find.text(L10n.meEmptyCheckinTitle), findsNothing);

      page.profile.fetchGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PostCard), findsOneWidget);
      expect(page.people.reads, hasLength(1));
    });

    testWidgets('§4 · hồ sơ lỗi: thẻ Tất cả không lặp câu lỗi, thẻ Check-in có cùng lỗi và Thử lại', (tester) async {
      final page = _Page(_Trips([_trip('1', ['Hội An'])]), _Shares(), _People([_checkin('c1')]));
      page.profile.fetchFailure = const OfflineFailure();
      await page.open(tester);
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.byType(TripCard), findsOneWidget);

      await _tap(tester, _tab(L10n.meTabCheckin));
      expect(find.text(_vi.stateOfflineMessage), findsNWidgets(2));

      page.profile.fetchFailure = null;
      await _tap(tester, find.text(_vi.stateRetry).last);
      expect(find.text('Hoài An'), findsWidgets);
      expect(find.byType(PostCard), findsOneWidget);
    });

    testWidgets('§4 · hồ sơ đọc lại cùng tài khoản: giữ danh sách, không đọc lại bài', (tester) async {
      final page = _Page(_Trips([]), _Shares(), _People([_checkin('c1')]));
      await page.open(tester);
      await tester.pumpAndSettle();

      page.profile.fetchGate = Completer<void>();
      container(tester).invalidate(myProfileControllerProvider);
      await tester.pump();
      await tester.pump();
      expect(find.byType(PostCard), findsOneWidget);

      page.profile.fetchGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PostCard), findsOneWidget);
      expect(page.people.reads, hasLength(1));
    });

    testWidgets('TC-T189-4 · bài đổi ở nơi khác: đọc lại một lần, giữ bài đang hiện; lỗi thì hiện câu lỗi', (tester) async {
      final page = _Page(_Trips([]), _Shares(), _People([_checkin('c1')]));
      await page.open(tester);
      await tester.pumpAndSettle();

      page.people.gate = Completer<void>();
      container(tester).read(sharedPostRevisionProvider.notifier).bump();
      await tester.pump();
      await tester.pump();
      expect(find.byType(PostCard), findsOneWidget);
      page.people
        ..checkins = []
        ..gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PostCard), findsNothing);
      expect(page.people.reads, hasLength(2));

      page.people.failure = const OfflineFailure();
      container(tester).read(sharedPostRevisionProvider.notifier).bump();
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    });

    testWidgets('TC-T189-4 · bài đăng xong khi màn khác đang che: quay về thì đọc lại đúng một lần', (tester) async {
      final page = _Page(_Trips([]), _Shares(), _People([_checkin('c1')]));
      await page.open(tester);
      await tester.pumpAndSettle();
      final scope = container(tester);
      final navigator = Navigator.of(tester.element(find.byType(MeScreen)));
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold())));
      await tester.pumpAndSettle();

      page.people.checkins = [_checkin('c2'), _checkin('c1')];
      scope.read(sharedPostRevisionProvider.notifier).bump();
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('c2')), findsOneWidget);
      expect(page.people.reads, hasLength(2));
    });

    testWidgets('TC-T189-14 · đổi tài khoản khi lần đọc của A còn chờ: không thấy bài của A', (tester) async {
      final a = _People([_checkin('a1')]);
      final page = _Page(_Trips([]), _Shares(), a);
      await page.open(tester);
      await tester.pumpAndSettle();
      expect(find.byType(PostCard), findsOneWidget);
      expect(find.byType(VisitedMap), findsOneWidget);

      a.gate = Completer<void>();
      container(tester).read(sharedPostRevisionProvider.notifier).bump();
      await tester.pump();
      final b = _People([_checkin('b1')])..gate = Completer<void>();
      page.switchAccount(tester, _Trips([]), _Shares(), b);
      page.profile.profile = const MyProfile(accountId: 'acc-b', displayName: 'Bình');
      container(tester).invalidate(myProfileControllerProvider);
      await tester.pump();
      await tester.pump();
      expect(find.byType(PostCard), findsNothing);
      expect(find.byType(VisitedMap), findsNothing);

      a.gate!.complete();
      await tester.pump();
      await tester.pump();
      expect(find.byType(PostCard), findsNothing);

      b.gate!.complete();
      await tester.pumpAndSettle();
      expect(tester.widgetList<PostCard>(find.byType(PostCard)).map((c) => c.post.id), ['b1']);
      expect(b.reads.last, 'acc-b');
    });

    testWidgets('TC-T189-15 · 360×640, chữ 130%: không tràn ở ba thẻ và tấm thành phố', (tester) async {
      final page = _Page(
        _Trips([_trip('1', ['Huế'])]),
        _Shares(),
        _People([_checkin('c1'), _checkin('c2')])..total = 1234,
      );
      await page.open(tester, size: const Size(360, 640), textScale: 1.3);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.byType(VisitedMap), 200, scrollable: find.byType(Scrollable).first);
      await _tap(tester, find.bySemanticsLabel('Huế'));
      expect(_inSheet(find.text('1 chuyến đi · 2 check-in')), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.close));
      await tester.scrollUntilVisible(find.text('${L10n.meTabCheckin} 1234'), 200, scrollable: find.byType(Scrollable).first);
      await _tap(tester, find.text('${L10n.meTabCheckin} 1234'));
      await _tap(tester, find.text('${L10n.meTabTrips} 1'));

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('TC-T172-12 · đổi tài khoản khi lần đọc của A còn chờ: không thấy chuyến, mức của A', (tester) async {
    final a = _Trips([_trip('a1', ['Huế']), _trip('a2', ['Hội An'])]);
    final aShares = _Shares({'a1': ShareLevel.public});
    final page = _Page(a, aShares);
    await page.open(tester);
    await tester.pumpAndSettle();
    expect(find.byType(TripCard), findsNWidgets(2));

    // A đang đọc lại thì đổi sang B, và B cũng chưa trả lời.
    a.gate = Completer<void>();
    aShares.gate = Completer<void>();
    ProviderScope.containerOf(tester.element(find.byType(MeScreen))).invalidate(myTripSharesProvider);
    await _tap(tester, find.text('Hội An').last);
    expect(find.byType(TripCard), findsNWidgets(2));
    final b = _Trips([_trip('b1', ['Đà Lạt'])])..gate = Completer<void>();
    final bShares = _Shares()..gate = Completer<void>();
    page.switchAccount(tester, b, bShares);
    await tester.pump();
    await tester.pump();
    expect(find.byType(TripCard), findsNothing);
    expect(find.byType(VisitedMap), findsNothing);

    a.gate!.complete();
    aShares.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(TripCard), findsNothing);

    // Chuyến của B hiện trước, mức của B còn chờ: không mượn mức của A.
    b.gate!.complete();
    await tester.pumpAndSettle();
    expect(tester.widgetList<TripCard>(find.byType(TripCard)).map((c) => c.trip.id), ['b1']);
    expect(_onCard('Đà Lạt', L10n.meTripKind), findsOneWidget);
    expect(_seeButton('Đà Lạt'), findsNothing);

    bShares.gate!.complete();
    await tester.pumpAndSettle();
    expect(_onCard('Đà Lạt', '${L10n.meTripKind} · ${L10n.mePrivate}'), findsOneWidget);
  });

  testWidgets('TC-T172-12 · B đọc lỗi rồi Thử lại: đang tải, không hiện chuyến của A', (tester) async {
    final page = _Page(_Trips([_trip('a1', ['Huế']), _trip('a2', ['Hội An'])]), _Shares());
    await page.open(tester);
    await tester.pumpAndSettle();
    expect(find.byType(TripCard), findsNWidgets(2));

    final b = _Trips([_trip('b1', ['Đà Lạt'])])..failure = const ServerFailure();
    page.switchAccount(tester, b, _Shares());
    await tester.pumpAndSettle();
    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
    expect(find.byType(TripCard), findsNothing);

    b
      ..failure = null
      ..gate = Completer<void>();
    await _tapWhileLoading(tester, find.text(_vi.stateRetry));
    expect(find.byType(TripCard), findsNothing);
    expect(find.byType(VisitedMap), findsNothing);
    expect(find.byType(StateView), findsOneWidget);

    b.gate!.complete();
    await tester.pumpAndSettle();
    expect(tester.widgetList<TripCard>(find.byType(TripCard)).map((c) => c.trip.id), ['b1']);
  });

  testWidgets('xem lưới: chuyến là vé đứng có icon ai xem được, chạm mở chuyến; xem khung thì về vé ngang', (tester) async {
    final page = _Page(
      _Trips([
        _trip('1', ['Huế']),
        _trip('2', ['Hội An']),
        _trip('3', ['Đà Lạt']),
      ]),
      _Shares({'1': ShareLevel.public}),
    );
    await page.open(tester);
    await tester.pumpAndSettle();
    expect(find.byType(TripCard), findsNWidgets(3));

    await _tap(tester, find.bySemanticsLabel(_vi.profileViewGrid));
    expect(find.byType(TripCard), findsNothing);
    expect(find.byType(TripTicketTile), findsNWidgets(3));
    // Ai xem được đọc cùng vé, để biết là của chuyến nào.
    expect(find.bySemanticsLabel(RegExp('${L10n.mePublic}[^]*Huế')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('${L10n.mePrivate}[^]*Hội An')), findsOneWidget);

    // Chạm đúng icon góc ảnh vẫn là chạm vé.
    await _tap(tester, find.byIcon(TripCard.privacyOf(ShareLevel.public).$2));
    await _tap(tester, find.text('Hội An'));
    expect(page.navigator.calls, ['trip-summary:1', 'trip-summary:2']);

    // Đổi thẻ vẫn giữ cách xem.
    await _tap(tester, _tab('${L10n.meTabTrips} 3'));
    expect(find.byType(TripTicketTile), findsNWidgets(3));

    await _tap(tester, find.bySemanticsLabel(_vi.profileViewList));
    expect(find.byType(TripCard), findsNWidgets(3));
  });

  testWidgets('xem lưới: check-in là ô ảnh xếp trước vé, chạm mở bài; phần lỗi vẫn báo, phần kia vẫn hiện', (tester) async {
    final people = _People([_checkin('c1')]);
    final page = _Page(_Trips([_trip('1', ['Hội An'])]), _Shares(), people);
    await page.open(tester);
    await tester.pumpAndSettle();
    await _tap(tester, find.bySemanticsLabel(_vi.profileViewGrid));

    expect(find.byType(PostCard), findsNothing);
    final photo = tester.getRect(find.byType(CheckinPhotoTile));
    final ticket = tester.getRect(find.byType(TripTicketTile));
    expect(photo.top, ticket.top);
    expect(photo.right, lessThan(ticket.left));
    await _tap(tester, find.byType(CheckinPhotoTile));
    expect(page.navigator.calls, ['post:c1']);

    people.failure = const OfflineFailure();
    ProviderScope.containerOf(tester.element(find.byType(MeScreen)))
        .invalidate(personCheckinsProvider(FakeProfileRepository.demoAccountId));
    await tester.pumpAndSettle();
    expect(find.byType(CheckinPhotoTile), findsNothing);
    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.byType(TripTicketTile), findsOneWidget);
  });

  testWidgets('xem lưới 360×640, chữ 130%: không tràn, hai nút đổi cách xem đủ 48dp', (tester) async {
    final page = _Page(_Trips([_trip('1', ['Đà Nẵng', 'Hội An', 'Huế']), _trip('2', ['Đà Lạt'])]), _Shares());
    await page.open(tester, size: const Size(360, 640), textScale: 1.3);
    await tester.pumpAndSettle();

    for (final label in [_vi.profileViewList, _vi.profileViewGrid]) {
      final button = find.bySemanticsLabel(label);
      await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).first);
      expect(tester.getSize(button), const Size(48, 48));
      await _tap(tester, button);
      expect(tester.takeException(), isNull);
    }
    await tester.scrollUntilVisible(find.byType(TripTicketTile).first, 200, scrollable: find.byType(Scrollable).first);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-T172-13 · 360×640, chữ 130%, tên ba điểm đến: không tràn, vùng chạm đủ 48dp', (tester) async {
    const title = 'Thành phố Đà Nẵng, Phố cổ Hội An và 1 nơi';
    final page = _Page(
      _Trips([
        _trip('1', ['Đà Nẵng', 'Hội An', 'Huế'], title: title, start: '2026-12-29', end: '2027-01-12', days: 15),
        _trip('2', ['Đà Lạt'], status: ScheduleStatus.optionsReady),
      ]),
      _Shares({'1': ShareLevel.link}),
    );
    await page.open(tester, size: const Size(360, 640), textScale: 1.3);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(title), 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final card = tester.getSize(find.ancestor(of: find.text(title), matching: find.byType(InkWell)).first);
    expect(card.height, greaterThanOrEqualTo(48));
    final button = tester.getSize(_seeButton(title));
    expect(button.height, greaterThanOrEqualTo(48));
    expect(button.width, greaterThanOrEqualTo(48));

    await tester.scrollUntilVisible(_tab(L10n.meTabCheckin), -200, scrollable: find.byType(Scrollable).first);
    await _tap(tester, _tab(L10n.meTabCheckin));
    expect(tester.takeException(), isNull);
  });
}
