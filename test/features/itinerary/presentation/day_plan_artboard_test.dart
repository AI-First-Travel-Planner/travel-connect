// TASK-052 · TC-03 → TC-09, TC-11, TC-12: RD-63 theo artboard. Cột trái đọc chặng thật (`Day.legs[]`),
// thanh trên đè ảnh bìa, tab viên thuốc dính đầu, hàng ngày, nút cộng nổi, bỏ phần viết cứng.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_plan_days.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';

import '../../../support/sample_plan.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _destId = '01900000-0000-7000-8000-000000000002';

class _Repo implements ItineraryRepository {
  _Repo(this.reply);
  final FutureOr<Result<Itinerary>> Function() reply;
  final loads = <String>[];
  var edits = 0;

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads.add(tripId);
    return reply();
  }

  Future<Result<T>> _edit<T>() async {
    edits++;
    return const Err(UnsupportedFailure());
  }

  @override
  Future<Result<ItineraryEdit>> updateActivity(String tripId, String activityId, ActivityPatch patch) => _edit();
  @override
  Future<Result<ItineraryEdit>> reorderDay(String tripId, DateTime date, List<({String activityId, int version})> items) =>
      _edit();
  @override
  Future<Result<ItineraryEdit>> deleteActivity(String tripId, String activityId, int version) => _edit();
  @override
  Future<Result<ItineraryEdit>> undo(String tripId, String undoToken) => _edit();
  @override
  Future<Result<List<PlaceCandidate>>> searchPlaces(String tripId, {ActivityKind? kind, String? destinationId}) => _edit();
  @override
  Future<Result<ItineraryEdit>> swapBackup(String tripId, String activityId, int version) => _edit();
}

/// La Cà chưa có tin nào: các ca ở đây chỉ kiểm đường mở RD-28 (TASK-208).
class _EmptyAssistant implements AssistantRepository {
  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async => const Ok(AssistantHistory());
  @override
  Future<Result<AssistantReply>> fetchReply(String messageId) => throw UnimplementedError();
  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

ItineraryActivity _act(String id, String name, int start, {ActivityKind kind = ActivityKind.attraction, bool pinned = false}) =>
    ItineraryActivity(
      id: id,
      version: 1,
      position: 1,
      kind: kind,
      date: DateTime(2026, 12, 25),
      startTime: start,
      endTime: start + 60,
      durationMinutes: 60,
      place: ActivityPlace(
        id: 'p-$id',
        origin: PlaceOrigin.catalog,
        type: kind,
        name: name,
        destinationId: _destId,
        openingHours: const OpeningHours(status: DataStatus.unknown),
        price: const PlacePrice(status: DataStatus.unknown),
      ),
      isPinned: pinned,
      warnings: const [],
    );

/// Ngày 25/12: A Phố cổ 08:00 (ghim), B Cao lầu Cô Sáu 11:30 (bữa ăn), C Chùa Cầu 14:00.
/// Chặng A→B 600 m đi bộ, B→C chưa biết quãng đường, thêm một chặng liên tỉnh tới A. Ngày 26/12: D.
Itinerary _itinerary() => Itinerary(
  tripId: _tripId,
  version: 1,
  days: [
    ItineraryDay(
      date: DateTime(2026, 12, 25),
      dayIndex: 1,
      destinationId: _destId,
      activities: [
        _act('a', 'Phố cổ', 8 * 60, pinned: true),
        _act('b', 'Cao lầu Cô Sáu', 11 * 60 + 30, kind: ActivityKind.dining),
        _act('c', 'Chùa Cầu', 14 * 60),
      ],
      legs: const [
        ItineraryLeg(
          id: 'l-0',
          scope: LegScope.intercity,
          fromActivityId: null,
          toActivityId: 'a',
          transportMode: TransportMode.coach,
          distanceMeters: 120000,
        ),
        ItineraryLeg(
          id: 'l-1',
          scope: LegScope.intracity,
          fromActivityId: 'a',
          toActivityId: 'b',
          transportMode: TransportMode.walking,
          distanceMeters: 600,
        ),
        ItineraryLeg(
          id: 'l-2',
          scope: LegScope.intracity,
          fromActivityId: 'b',
          toActivityId: 'c',
          transportMode: TransportMode.motorbike,
        ),
      ],
    ),
    ItineraryDay(
      date: DateTime(2026, 12, 26),
      dayIndex: 2,
      destinationId: _destId,
      activities: [_act('d', 'Rừng dừa Bảy Mẫu', 9 * 60)],
      legs: const [],
    ),
  ],
);

Widget _host(Widget home, {_Repo? repo, AppState? state}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    assistantRepositoryProvider.overrideWithValue(_EmptyAssistant()),
    itineraryRepositoryProvider.overrideWithValue(repo ?? _Repo(() => Ok(_itinerary()))),
    tripManageRepositoryProvider.overrideWith((ref, source) => FakeTripManageRepository(source: source)),
  ],
  child: AppScope(
    state: state ?? AppState(),
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    ),
  ),
);

const _server = ItineraryScreen.server(tripId: _tripId, title: 'Hội An 2 ngày', city: 'Hội An');

void _test(String description, Future<void> Function(WidgetTester) body, {Size size = const Size(2400, 2400)}) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _row(int i) => find.byKey(ValueKey('rd63-stop-$i'));
Finder _inRow(int i, Finder matching) => find.descendant(of: _row(i), matching: matching);

/// Icon phương tiện có nhãn đọc màn hình [label] (nhãn gộp vào node cha nên tìm theo widget).
Finder _travelIcon(String label) => find.byWidgetPredicate((w) => w is Icon && w.semanticLabel == label);

Trip _savedTrip(AppState state) {
  final draft = TripDraft(
    destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
    start: DateTime(2026, 12, 20),
    end: DateTime(2026, 12, 21),
    people: 2,
  );
  final trip = state.addTrip(draft);
  state.savePlan(trip, samplePlan(draft).first);
  return trip;
}

void main() {
  test('TC-03: itineraryPlanDays gắn chặng intracity theo toActivityId; nơi đầu ngày và chặng thiếu là null', () {
    final days = itineraryPlanDays(_itinerary());
    final [a, b, c] = days.first.stops;

    expect((a.legMeters, a.legMode), (null, null), reason: 'chặng liên tỉnh không gắn vào hoạt động (§6 luật 3)');
    expect((b.legMeters, b.legMode), (600, StopTravel.walking));
    expect((c.legMeters, c.legMode), (null, StopTravel.motorbike));
    expect(days.last.stops.single.legMeters, isNull);
  });

  _test('TC-04: cột trái ghi quãng đường, icon phương tiện, giờ; thiếu thì "chưa xác định"; không AppBar, không "phút"', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_server));
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.byTooltip(L10n.back), findsOneWidget);

    // A: nơi đầu ngày chỉ có giờ.
    expect(_inRow(0, find.text('08:00')), findsOneWidget);
    expect(_inRow(0, find.textContaining('km')), findsNothing);
    expect(_inRow(0, find.text(_vi.notDetermined)), findsNothing);
    // B: 0.6 km, đi bộ.
    expect(_inRow(1, find.text('0.6 km')), findsOneWidget);
    expect(_inRow(1, _travelIcon(L10n.transportWalking)), findsOneWidget);
    expect(_inRow(1, find.text('11:30')), findsOneWidget);
    // C: chặng chưa biết quãng đường, vẫn có icon xe máy.
    expect(_inRow(2, find.text(_vi.notDetermined)), findsOneWidget);
    expect(_inRow(2, _travelIcon(L10n.transportMotorbike)), findsOneWidget);

    expect(find.textContaining(RegExp(r'^\d+ phút$')), findsNothing);
    expect(find.textContaining('08:00 – 09:00'), findsNothing);
  });

  // TASK-121 TC-T121-28 thay kỳ vọng "màn chờ RD-28" của TC-05 (§11 Q1, Sang duyệt 27/12): lịch chỉ có trên máy thì hỏi chung.
  _test('TC-05: lịch chưa lên máy chủ, chạm "Nhờ La Cà sửa lịch trình" → RD-28 hỏi chung', (tester) async {
    final state = AppState();
    final trip = _savedTrip(state);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing, reason: 'AC-01 ở nhánh lịch AppState');
    await _tap(tester, find.byTooltip(_vi.itineraryAskLaCa));

    expect(tester.widget<AssistantScreen>(find.byType(AssistantScreen)).tripId, isNull);
    expect(find.text('Mình là La Cà, bạn cần gì nào?'), findsOneWidget);
    expect(find.byType(PlaceholderScreen), findsNothing);
  });

  _test('TC-T121-19: lịch đã lưu trên máy chủ, chạm nút La Cà → RD-28 theo chuyến với tripId của lịch', (tester) async {
    await tester.pumpWidget(_host(_server));
    await tester.pumpAndSettle();

    await _tap(tester, find.byTooltip(_vi.itineraryAskLaCa));

    final screen = tester.widget<AssistantScreen>(find.byType(AssistantScreen));
    expect((screen.tripId, screen.destinationName), (_tripId, 'Hội An'));
    expect(find.text('Chuyến Hội An, bạn muốn đổi gì?'), findsOneWidget);
  });

  _test('TC-T122-17: RD-28 đóng với ngày có thay đổi → RD-63 chuyển sang tab ngày đó; null thì giữ tab', (tester) async {
    await tester.pumpWidget(_host(_server));
    await tester.pumpAndSettle();
    expect(find.text('Chùa Cầu'), findsOneWidget);

    await _tap(tester, find.byTooltip(_vi.itineraryAskLaCa));
    expect(tester.widget<AssistantScreen>(find.byType(AssistantScreen)).applier, isNotNull, reason: 'cuộc theo chuyến');
    Navigator.of(tester.element(find.byType(AssistantScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Chùa Cầu'), findsOneWidget, reason: 'không có ngày thì giữ tab');

    await _tap(tester, find.byTooltip(_vi.itineraryAskLaCa));
    Navigator.of(tester.element(find.byType(AssistantScreen))).pop(DateTime(2026, 12, 26));
    await tester.pumpAndSettle();

    expect(find.text('Rừng dừa Bảy Mẫu'), findsOneWidget);
    expect(find.text('Chùa Cầu'), findsNothing);
  });

  _test('TC-06: cuộn qua ảnh bìa → tên chuyến trên thanh, bốn tab còn và chạm được', size: const Size(1080, 1920), (
    tester,
  ) async {
    final state = AppState();
    final trip = _savedTrip(state);
    final tabs = <String>[];
    await tester.pumpWidget(
      _host(
        Scaffold(
          body: DayPlanView(
            days: trip.days,
            city: 'Hội An',
            title: trip.title,
            planName: 'Thong thả',
            start: trip.start,
            people: 2,
            saved: true,
            onTabs: tabs.add,
          ),
        ),
        state: state,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rd63-bar-title')), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const ValueKey('rd63-bar-title'))).data, trip.title);
    for (final t in [L10n.tabsItinerary, L10n.tabsSpend, L10n.tabsMemory, L10n.tabsNotes]) {
      expect(find.text(t).hitTestable(), findsOneWidget, reason: '$t vẫn ở trên đầu');
    }
    await tester.tap(find.text(L10n.tabsSpend));
    expect(tabs, ['spend']);
  });

  _test('§6 luật 4: lịch AppState chưa có chặng → nơi thứ hai trở đi ghi "chưa xác định", nơi đầu chỉ có giờ', (
    tester,
  ) async {
    final state = AppState();
    final trip = _savedTrip(state);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
    await tester.pumpAndSettle();

    expect(_inRow(0, find.text(_vi.notDetermined)), findsNothing);
    expect(_inRow(1, find.text(_vi.notDetermined)), findsOneWidget);
  });

  _test('rule 04: bốn tab và ô "Thêm mô tả" có vùng chạm ≥ 48dp', (tester) async {
    final state = AppState();
    final trip = _savedTrip(state);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
    await tester.pumpAndSettle();

    for (final t in [L10n.tabsItinerary, L10n.tabsSpend, L10n.tabsMemory, L10n.tabsNotes]) {
      final cell = find.ancestor(of: find.text(t), matching: find.byType(InkWell)).first;
      expect(tester.getSize(cell).height, greaterThanOrEqualTo(48), reason: t);
    }
    final description = find.ancestor(of: find.text(_vi.itineraryAddDescription), matching: find.byType(InkWell)).first;
    expect(tester.getSize(description).height, greaterThanOrEqualTo(48));
  });

  _test('TC-11 (b): lịch đã lưu có tab, chữ 1.3 trên 360×640: tên điểm đến không chồng lên thanh trên', size: const Size(1080, 1920), (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final state = AppState();
    final trip = _savedTrip(state);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
    await tester.pumpAndSettle();

    final info = tester.getRect(find.byKey(const ValueKey('rd63-cover-info')));
    expect(info.top, greaterThanOrEqualTo(tester.getRect(find.byTooltip(L10n.back)).bottom));
    expect(info.bottom, lessThanOrEqualTo(tester.getRect(find.text(L10n.tabsItinerary)).top));
    expect(tester.takeException(), isNull);
  });

  _test('TC-07: ba chấm ngày nằm ngay sau chip đang chọn, "Thêm ngày" ở cuối', (tester) async {
    await tester.pumpWidget(_host(_server));
    await tester.pumpAndSettle();

    void expectOrder(String selected) {
      final menu = find.byTooltip(_vi.itineraryDayOptions(selected));
      expect(menu, findsOneWidget);
      final chips = [find.text('25 thg 12'), find.text('26 thg 12')];
      final x = tester.getCenter(menu).dx;
      final selectedRight = tester.getTopRight(find.text(selected)).dx;
      final others = chips.map((c) => tester.getCenter(c).dx).where((dx) => dx > selectedRight);
      expect(x, greaterThan(selectedRight));
      for (final dx in others) {
        expect(x, lessThan(dx), reason: 'không có chip nào giữa chip đang chọn và nút ba chấm');
      }
      final add = tester.getCenter(find.text(L10n.addDay)).dx;
      expect(add, greaterThan(x));
      for (final c in chips) {
        expect(add, greaterThan(tester.getCenter(c).dx));
      }
    }

    expectOrder('25 thg 12');
    await _tap(tester, find.text('26 thg 12'));
    expectOrder('26 thg 12');
  });

  // TASK-096 AC-03 (Type B, Sang chốt 25/12): dòng "Đêm" nay lấy chỗ ở của máy chủ, chưa có thì ghi "chưa xác định".
  _test('TC-08: địa chỉ rỗng ghi tên thành phố; có nút cộng "Thêm vào ngày 1"; bỏ dải gợi ý, dòng Đêm không viết cứng', (tester) async {
    await tester.pumpWidget(_host(_server));
    await tester.pumpAndSettle();

    expect(_inRow(0, find.text('Hội An')), findsOneWidget);
    expect(find.byTooltip(_vi.itineraryAddToDay(1)), findsOneWidget);
    expect(find.text(L10n.popular), findsNothing);
    expect(find.text('Đêm'), findsOneWidget);
    expect(find.text('Chỗ ở: chưa xác định'), findsOneWidget);
    expect(find.text('Khách sạn trung tâm'), findsNothing);
  });

  // TASK-032 §11 Q5 (Sang duyệt 24/12): nút cộng nay mở menu RD-63l, không còn báo "chưa hỗ trợ".
  _test('TC-08 (b): nút cộng ở nhánh server mở menu bốn mục', (tester) async {
    final repo = _Repo(() => Ok(_itinerary()));
    await tester.pumpWidget(_host(_server, repo: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(_vi.itineraryAddToDay(1)));
    await tester.pumpAndSettle();
    for (final item in [_vi.addMenuAttraction, _vi.addMenuTour, _vi.addMenuLodging, _vi.addMenuDining]) {
      expect(find.text(item), findsOneWidget);
    }
    expect(find.text(_vi.itineraryEditUnsupported), findsNothing);
  });

  _test('TC-09: phương án đang xem: không tab, không La Cà, không ba chấm chuyến; giữ chân màn, nút cộng không che', (
    tester,
  ) async {
    final state = AppState();
    final draft = TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 21),
      people: 2,
    );
    final job = PlanningJob(draft: draft, trip: state.addTrip(draft))
      ..options = samplePlan(draft)
      ..done = true;
    await tester.pumpWidget(_host(DetailScreen(job: job, optionIndex: 0, onChoose: () {}), state: state));
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.byTooltip(L10n.back), findsOneWidget);
    expect(find.text(L10n.tabsSpend), findsNothing);
    expect(find.byTooltip(_vi.itineraryAskLaCa), findsNothing);
    expect(find.byTooltip(_vi.itineraryTripOptions), findsNothing);
    expect(find.text(L10n.chooseThisPlan), findsOneWidget);
    expect(find.text(L10n.redo), findsWidgets);

    final fab = tester.getRect(find.byTooltip(_vi.itineraryAddToDay(1)));
    final choose = tester.getRect(find.text(L10n.chooseThisPlan));
    expect(fab.bottom, lessThanOrEqualTo(choose.top), reason: 'nút cộng nằm trên chân màn');
  });

  _test('TC-11: cỡ chữ 1.3 trên màn 360×640 không tràn ở dòng "chưa xác định"', size: const Size(1080, 1920), (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(_host(_server));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(_inRow(2, find.text(_vi.notDetermined)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  _test('TC-12: chạm "Thêm mô tả" → snackbar, không gọi repository', (tester) async {
    final repo = _Repo(() => Ok(_itinerary()));
    await tester.pumpWidget(_host(_server, repo: repo));
    await tester.pumpAndSettle();

    await _tap(tester, find.text(_vi.itineraryAddDescription));

    expect(find.text(_vi.itineraryDescriptionUnsupported), findsOneWidget);
    expect(repo.loads, [_tripId]);
    expect(repo.edits, 0);
  });
}
