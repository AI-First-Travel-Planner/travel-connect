// RD-01: ghim chuyến sắp tới ở đầu mục "Chuyến của bạn" (journal 2026-12-31-trang-chu-ghim-chuyen-sap-toi).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_pinned_trip.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../../support/fake_community_navigator.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

TripSummary _trip(
  String name, {
  String? start = '2027-01-03',
  String? end = '2027-01-05',
  bool saved = true,
  ScheduleStatus? status,
  MembershipStatus membership = MembershipStatus.active,
  String updated = '2026-12-01T00:00:00Z',
}) => TripSummary(
  id: name,
  title: name,
  destinations: [TripDestinationRef(destinationId: 'd-$name', name: name, order: 1)],
  startDate: start,
  endDate: end,
  calendarDays: 3,
  phase: TripPhase.upcoming,
  scheduleStatus: status ?? (saved ? ScheduleStatus.saved : ScheduleStatus.none),
  membership: TripMembership(status: membership),
  nextActivityKnown: false,
  updatedAt: updated,
  hasItinerary: saved,
);

class _Trips implements TripManageRepository {
  _Trips(this.items);
  final List<TripSummary> items;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async => Ok(
    TripListResult(
      items: items,
      counts: (ongoing: 0, upcoming: items.length, past: 0),
      pagination: (limit: limit, offset: 0, total: items.length),
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Itineraries implements ItineraryRepository {
  final loads = <String>[];

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads.add(tripId);
    return Ok(
      Itinerary(
        tripId: tripId,
        version: 1,
        days: [
          ItineraryDay(date: DateTime(2027, 1, 3), dayIndex: 1, destinationId: 'd', activities: [], legs: []),
        ],
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<_Itineraries> _pump(
  WidgetTester tester,
  List<TripSummary> trips, {
  DateTime Function()? now,
  AppState? state,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 3900);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final app = state ?? AppState();
  addTearDown(app.dispose);
  final itineraries = _Itineraries();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        tripManageRepositoryProvider.overrideWith((ref, source) => _Trips(trips)),
        itineraryRepositoryProvider.overrideWithValue(itineraries),
        ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: app,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: HomeScreen(now: now ?? () => DateTime.utc(2026, 12, 31, 9)),
        ),
      ),
    ),
  );
  await _settle(tester);
  return itineraries;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

double _top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

void main() {
  group('chọn chuyến ghim', () {
    final today = DateTime.utc(2026, 12, 31, 9);
    String? pick(List<TripSummary> trips, [DateTime? at]) => pickPinnedTrip(trips, at ?? today)?.id;

    test('lấy ngày đi sớm nhất, không theo lần cập nhật hay còn bao xa', () {
      final far = _trip('Đà Lạt', start: '2027-12-12', end: '2027-12-15', updated: '2026-12-30T00:00:00Z');
      expect(pick([far, _trip('Huế')]), 'Huế');
      expect(pick([far]), 'Đà Lạt');
    });

    test('chuyến đang đi đứng trước chuyến sắp đi, giữ tới hết ngày về', () {
      final trips = [_trip('Huế'), _trip('Đà Lạt', start: '2026-12-29', end: '2026-12-31')];
      expect(pick(trips, DateTime.utc(2026, 12, 31, 23, 59)), 'Đà Lạt');
      expect(pick(trips, DateTime.utc(2027, 1, 1)), 'Huế');
    });

    test('bỏ chuyến chưa có lịch trình, chờ duyệt, thiếu ngày hoặc ngày về trước ngày đi', () {
      expect(
        pick([
          _trip('Chưa có lịch', saved: false),
          _trip('Chờ duyệt', membership: MembershipStatus.pendingApproval),
          _trip('Thiếu ngày đi', start: null),
          _trip('Thiếu ngày về', end: null),
          _trip('Ngày ngược', start: '2027-01-05', end: '2027-01-03'),
        ]),
        isNull,
      );
    });

    test('đang lên lịch lại mà đã có lịch trình thì vẫn ghim', () {
      expect(pick([_trip('Huế', status: ScheduleStatus.planning)]), 'Huế');
    });
  });

  testWidgets('chuyến gần ngày đi nằm đầu mục, dưới là hai chuyến mới cập nhật, không lặp', (tester) async {
    await _pump(tester, [
      _trip('Huế'),
      _trip('Cũ nhất', start: '2027-05-01', end: '2027-05-03', updated: '2026-12-02T00:00:00Z'),
      _trip('Mới nhất', start: '2027-04-01', end: '2027-04-03', updated: '2026-12-30T00:00:00Z'),
      _trip('Kế tiếp', start: '2027-03-01', end: '2027-03-03', updated: '2026-12-29T00:00:00Z'),
    ]);

    expect(find.byType(PinnedTripCard), findsOneWidget);
    expect(find.text('Huế, 3 ngày'), findsOneWidget);
    expect(find.text('Còn 3 ngày'), findsOneWidget);
    expect(find.text('03/01 – 05/01/2027'), findsOneWidget);
    expect(_top(tester, L10n.homeMyTrips), lessThan(_top(tester, 'Huế, 3 ngày')));
    expect(_top(tester, 'Huế, 3 ngày'), lessThan(_top(tester, 'Mới nhất, 3 ngày')));
    expect(_top(tester, 'Mới nhất, 3 ngày'), lessThan(_top(tester, 'Kế tiếp, 3 ngày')));
    expect(find.text('Cũ nhất, 3 ngày'), findsNothing);
    // Đã lưu là chuyện hiển nhiên của thẻ ghim, chỉ hai dòng dưới còn ghi.
    expect(find.text(L10n.homeTripSaved), findsNWidgets(2));
  });

  for (final (day, label) in [
    (DateTime.utc(2027, 1, 1, 23, 59), 'Còn 2 ngày'),
    (DateTime.utc(2027, 1, 2), 'Ngày mai đi'),
    (DateTime.utc(2027, 1, 3), 'Đang đi · Ngày 1/3'),
    (DateTime.utc(2027, 1, 5, 23, 59), 'Đang đi · Ngày 3/3'),
  ]) {
    testWidgets('nhãn lúc ${day.toIso8601String()} là "$label"', (tester) async {
      await _pump(tester, [_trip('Huế')], now: () => day);
      expect(find.text(label), findsOneWidget);
    });
  }

  testWidgets('chuyến vắt qua năm mới ghi đủ hai năm', (tester) async {
    await _pump(tester, [_trip('Huế', start: '2026-12-30', end: '2027-01-02')]);
    expect(find.text('30/12/2026 – 02/01/2027'), findsOneWidget);
    expect(find.text('Đang đi · Ngày 2/4'), findsOneWidget);
  });

  testWidgets('thiếu tên và số ngày thì ghi chưa xác định, không bịa', (tester) async {
    await _pump(tester, [
      const TripSummary(
        id: 'thieu',
        startDate: '2027-01-03',
        endDate: '2027-01-05',
        scheduleStatus: ScheduleStatus.saved,
        membership: TripMembership(status: MembershipStatus.active),
        hasItinerary: true,
      ),
    ]);
    expect(find.descendant(of: find.byType(PinnedTripCard), matching: find.text(_vi.notDetermined)), findsOneWidget);
  });

  testWidgets('chạm thẻ mở lịch trình của đúng chuyến', (tester) async {
    final itineraries = await _pump(tester, [_trip('Huế')]);
    await tester.tap(find.byType(PinnedTripCard));
    await _settle(tester);
    expect(find.byType(ItineraryScreen), findsOneWidget);
    expect(itineraries.loads, ['Huế']);
  });

  testWidgets('lịch trình chưa khớp thì thẻ ghi rõ', (tester) async {
    await _pump(tester, [_trip('Huế', status: ScheduleStatus.mismatch)]);
    expect(
      find.descendant(of: find.byType(PinnedTripCard), matching: find.text(_vi.tripsStatusMismatch)),
      findsOneWidget,
    );
  });

  testWidgets('đang lên lịch lại trong phiên: giữ thẻ ghim, dòng lượt AI nằm dưới', (tester) async {
    final state = AppState();
    final draft = TripDraft(
      destinations: const [Destination(id: 'd-1', name: 'Huế', province: '')],
      start: DateTime(2027, 1, 3),
      end: DateTime(2027, 1, 5),
      budget: 3000000,
    );
    state.running = PlanningJob(draft: draft, trip: state.previewTrip(draft), serverTripId: 'Huế', jobId: 'job-1');
    await _pump(tester, [_trip('Huế')], state: state);
    expect(find.byType(PinnedTripCard), findsOneWidget);
    expect(find.text('Huế, 3 ngày'), findsOneWidget);
    expect(_top(tester, 'Huế, 3 ngày'), lessThan(_top(tester, L10n.tripWaitingAi)));
  });

  testWidgets('không có chuyến đủ điều kiện thì không có thẻ, dòng chuyến như cũ', (tester) async {
    await _pump(tester, [_trip('Huế', saved: false)]);
    expect(find.byType(PinnedTripCard), findsNothing);
    expect(find.text('Huế, 3 ngày'), findsOneWidget);
    expect(find.text(L10n.tripIdle), findsOneWidget);
  });

  testWidgets('app trở lại màn hình sang ngày mới thì tính lại nhãn', (tester) async {
    var now = DateTime.utc(2026, 12, 31, 22);
    await _pump(tester, [_trip('Huế')], now: () => now);
    expect(find.text('Còn 3 ngày'), findsOneWidget);

    now = DateTime.utc(2027, 1, 1, 7);
    for (final phase in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(phase);
    }
    await _settle(tester);
    expect(find.text('Còn 2 ngày'), findsOneWidget);
  });

  testWidgets('chữ 130%, tên dài: thẻ cao thêm, không tràn', (tester) async {
    await _pump(
      tester,
      [_trip('Thành phố Phan Rang - Tháp Chàm, Nha Trang và 3 nơi', status: ScheduleStatus.mismatch)],
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PinnedTripCard)).height, greaterThan(176));
  });

  testWidgets('trình đọc màn hình đọc thẻ thành một mục bấm được', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, [_trip('Huế')]);
    expect(
      tester.getSemantics(find.text('Huế, 3 ngày')),
      isSemantics(label: 'Còn 3 ngày\nHuế, 3 ngày\n03/01 – 05/01/2027', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });
}
