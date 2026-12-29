// TASK-030 · TC-22 → TC-29: chạm chặng ở cột trái RD-63 mở tấm "Di chuyển" (RD-58), chỉ xem, đọc từ lịch đã tải.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/shared/stay_choices/domain/stay_choices.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/presentation/activity_detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_plan_days.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';

import '../../../support/fake_server_itinerary.dart';
import '../../../support/sample_plan.dart';

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _destId = '01900000-0000-7000-8000-000000000002';
const _open = 'Xem chặng di chuyển';
const _unknown = 'chưa xác định';

ItineraryActivity _act(String id, String name, int start, int end) => ItineraryActivity(
  id: id,
  version: 1,
  position: 1,
  kind: ActivityKind.attraction,
  date: DateTime(2026, 12, 25),
  startTime: start,
  endTime: end,
  durationMinutes: end - start,
  place: ActivityPlace(
    id: 'p-$id',
    origin: PlaceOrigin.catalog,
    type: ActivityKind.attraction,
    name: name,
    destinationId: _destId,
    openingHours: const OpeningHours(status: DataStatus.unknown),
    price: const PlacePrice(status: DataStatus.unknown),
  ),
  isPinned: false,
  warnings: const [],
);

ItineraryLeg _leg({
  String? from = 'a',
  int? minutes = 25,
  int? meters = 11800,
  int? cost = 150000,
  bool isEstimate = true,
  TransportMode? mode = TransportMode.taxiRideHailing,
}) => ItineraryLeg(
  id: 'l-1',
  scope: LegScope.intracity,
  fromActivityId: from,
  toActivityId: 'b',
  transportMode: mode,
  durationMinutes: minutes,
  distanceMeters: meters,
  costVnd: cost,
  isEstimate: isEstimate,
);

/// Một ngày: A Phố cổ 08:00 tới [doneAt], B Chùa Cầu từ [nextAt]; [leg] là chặng A→B, `null` thì máy chủ không trả.
Itinerary _itinerary({
  ItineraryLeg? leg,
  int doneAt = 9 * 60,
  int nextAt = 11 * 60 + 30,
  String from = 'Phố cổ',
  String to = 'Chùa Cầu',
  List<StayChoice> dining = const [],
}) => Itinerary(
  tripId: _tripId,
  version: 1,
  days: [
    ItineraryDay(
      date: DateTime(2026, 12, 25),
      dayIndex: 1,
      destinationId: _destId,
      activities: [_act('a', from, 8 * 60, doneAt), _act('b', to, nextAt, nextAt + 60)],
      legs: [?leg],
      diningOptions: dining,
    ),
  ],
);

Widget _host(Widget home, {Itinerary? itinerary, AppState? state, double textScale = 1}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    itineraryRepositoryProvider.overrideWithValue(FakeServerItinerary(itinerary ?? _itinerary(leg: _leg()))),
    tripManageRepositoryProvider.overrideWith((ref, source) => FakeTripManageRepository(source: source)),
  ],
  child: AppScope(
    state: state ?? AppState(),
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
    ),
  ),
);

const _server = ItineraryScreen.server(tripId: _tripId, title: 'Hội An 1 ngày', city: 'Hội An');

/// Nút mở chặng; nhãn đọc gộp cả quãng đường và phương tiện đang hiện.
final _legButton = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == _open);

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);

void _test(String description, Future<void> Function(WidgetTester) body, {Size size = const Size(1080, 2400)}) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Future<void> _openSheet(WidgetTester tester, Itinerary itinerary, {double textScale = 1}) async {
  await tester.pumpWidget(_host(_server, itinerary: itinerary, textScale: textScale));
  await tester.pumpAndSettle();
  // Màn thấp thì dòng thứ hai chưa dựng: cuộn tới rồi mới chạm.
  await tester.dragUntilVisible(_legButton, find.byType(CustomScrollView), const Offset(0, -80));
  await tester.ensureVisible(_legButton);
  await tester.pumpAndSettle();
  await tester.tap(_legButton);
  await tester.pumpAndSettle();
  expect(find.byType(BottomSheet), findsOneWidget);
}

void main() {
  _test('TC-22: chặng đủ số: hai mốc, ba ô, dòng ước tính, phương tiện; đóng được', (tester) async {
    await _openSheet(tester, _itinerary(leg: _leg()));

    for (final text in [
      'Di chuyển',
      'Phố cổ',
      'Xong lúc 09:00',
      'Chùa Cầu',
      'Bắt đầu 11:30',
      'Thời gian',
      '25 phút',
      'Quãng đường',
      '11.8 km',
      'Chi phí',
      '150.000 đ',
      'Ước tính theo dữ liệu bản đồ',
      'Phương tiện',
      'Taxi, xe công nghệ',
    ]) {
      expect(_inSheet(find.text(text)), findsOneWidget, reason: text);
    }
    expect(_inSheet(find.textContaining('trễ')), findsNothing);

    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  _test('TC-22: ba ô số đọc thành "nhãn, giá trị"', (tester) async {
    final semantics = tester.ensureSemantics();
    await _openSheet(tester, _itinerary(leg: _leg(cost: null)));

    expect(find.bySemanticsLabel('Thời gian, 25 phút'), findsOneWidget);
    expect(find.bySemanticsLabel('Quãng đường, 11.8 km'), findsOneWidget);
    expect(find.bySemanticsLabel('Chi phí, $_unknown'), findsOneWidget);
    semantics.dispose();
  });

  _test('TC-23: tới muộn hơn giờ bắt đầu thì báo trễ, không đổi giờ nơi nào', (tester) async {
    await _openSheet(tester, _itinerary(leg: _leg(), nextAt: 9 * 60 + 10));

    expect(_inSheet(find.text('Tới nơi lúc 09:25, trễ 15 phút')), findsOneWidget);
    expect(_inSheet(find.text('Bắt đầu 09:10')), findsOneWidget);
    expect(find.text('09:10'), findsOneWidget, reason: 'giờ ở RD-63 giữ nguyên');
  });

  _test('TC-23: tới đúng giờ bắt đầu thì không báo', (tester) async {
    await _openSheet(tester, _itinerary(leg: _leg(), nextAt: 9 * 60 + 25));

    expect(_inSheet(find.textContaining('trễ')), findsNothing);
  });

  _test('§6 luật 4: giờ tới qua nửa đêm hiện theo giờ trong ngày', (tester) async {
    await _openSheet(tester, _itinerary(leg: _leg(), doneAt: 23 * 60 + 45, nextAt: 23 * 60 + 50));

    expect(_inSheet(find.text('Tới nơi lúc 00:10, trễ 20 phút')), findsOneWidget);
  });

  _test('TC-24: chặng thiếu cả ba số và phương tiện → bốn "chưa xác định", không dòng ước tính, không 0', (
    tester,
  ) async {
    await _openSheet(
      tester,
      _itinerary(leg: _leg(minutes: null, meters: null, cost: null, mode: null), nextAt: 9 * 60 + 10),
    );

    expect(_inSheet(find.text(_unknown)), findsNWidgets(4));
    expect(_inSheet(find.text('Ước tính theo dữ liệu bản đồ')), findsNothing);
    expect(_inSheet(find.textContaining('trễ')), findsNothing);
    expect(_inSheet(find.textContaining(RegExp(r'^0'))), findsNothing);
  });

  _test('TC-24: máy chủ không trả chặng cho cặp nơi → vẫn mở, hai mốc đúng, bốn "chưa xác định"', (tester) async {
    await _openSheet(tester, _itinerary());

    expect(_inSheet(find.text('Phố cổ')), findsOneWidget);
    expect(_inSheet(find.text('Chùa Cầu')), findsOneWidget);
    expect(_inSheet(find.text(_unknown)), findsNWidgets(4));
  });

  _test('§6 luật 3: chặng không ghi nơi đi thì mốc đi là nơi liền trước', (tester) async {
    await _openSheet(tester, _itinerary(leg: _leg(from: null)));

    expect(_inSheet(find.text('Phố cổ')), findsOneWidget);
    expect(_inSheet(find.text('Xong lúc 09:00')), findsOneWidget);
  });

  _test('§6 luật 3: mốc đi theo fromActivityId, kể cả khi không phải nơi liền trước', (tester) async {
    final base = _itinerary();
    final [a, b] = base.days.single.activities;
    const leg = ItineraryLeg(id: 'l-2', scope: LegScope.intracity, fromActivityId: 'a', toActivityId: 'c');
    final day = base.days.single.copyWith(activities: [a, b, _act('c', 'Rừng dừa', 14 * 60, 15 * 60)], legs: [leg]);
    await tester.pumpWidget(_host(_server, itinerary: base.copyWith(days: [day])));
    await tester.pumpAndSettle();
    final button = find.descendant(of: find.byKey(const ValueKey('rd63-stop-2')), matching: _legButton);
    await tester.dragUntilVisible(button, find.byType(CustomScrollView), const Offset(0, -80));
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(_inSheet(find.text('Phố cổ')), findsOneWidget);
    expect(_inSheet(find.text('Xong lúc 09:00')), findsOneWidget);
    expect(_inSheet(find.text('Chùa Cầu')), findsNothing);
  });

  _test('TC-25: chi phí biết bằng 0 → "Miễn phí"; thời gian biết bằng 0 → "0 phút"', (tester) async {
    await _openSheet(tester, _itinerary(leg: _leg(cost: 0, minutes: 0)));

    expect(_inSheet(find.text('Miễn phí')), findsOneWidget);
    expect(_inSheet(find.text('0 phút')), findsOneWidget);
  });

  _test('FR-T030-3: số không phải ước tính thì không có dòng ước tính', (tester) async {
    await _openSheet(tester, _itinerary(leg: _leg(isEstimate: false)));

    expect(_inSheet(find.text('25 phút')), findsOneWidget);
    expect(_inSheet(find.text('Ước tính theo dữ liệu bản đồ')), findsNothing);
  });

  _test('TC-26: tấm chỉ xem, không có phần chờ Backend', (tester) async {
    await _openSheet(tester, _itinerary(leg: _leg()));

    for (final text in ['Đặt giờ đi', 'Chỉ đường', 'Trong thành phố', 'Đi xa']) {
      expect(find.text(text), findsNothing, reason: text);
    }
  });

  _test('TC-27: nơi đầu ngày không có nút, nơi thứ hai có đúng một nút', (tester) async {
    await tester.pumpWidget(_host(_server));
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byKey(const ValueKey('rd63-stop-0')), matching: _legButton), findsNothing);
    expect(find.descendant(of: find.byKey(const ValueKey('rd63-stop-1')), matching: _legButton), findsOneWidget);
  });

  _test('TC-27: lịch chỉ có trên máy không có nút', (tester) async {
    final state = AppState();
    final draft = TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 21),
      people: 2,
    );
    final trip = state.addTrip(draft);
    state.savePlan(trip, samplePlan(draft).first);
    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('rd63-stop-1')), findsOneWidget);
    expect(_legButton, findsNothing);
  });

  _test('TC-27: phương án đang xem không có nút, vẫn ghi quãng đường', (tester) async {
    final itinerary = _itinerary(leg: _leg());
    await tester.pumpWidget(
      _host(
        Scaffold(
          body: DayPlanView(
            days: itineraryPlanDays(itinerary),
            city: 'Hội An',
            planName: 'Cân bằng',
            start: DateTime(2026, 12, 25),
            people: 2,
            saved: false,
            serverBacked: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('11.8 km'), findsOneWidget);
    expect(_legButton, findsNothing);
  });

  _test('quán chen giữa hai nơi: số ở cột trái là app ước tính từ quán, không phải chặng máy chủ, nên không có nút', (
    tester,
  ) async {
    const lunch = StayChoice(
      id: 'r-1',
      name: 'Cơm gà Bà Buội',
      isUsedForCost: true,
      meal: DiningMeal.lunch,
      isSelected: true,
    );
    await tester.pumpWidget(_host(_server, itinerary: _itinerary(leg: _leg(), nextAt: 14 * 60, dining: const [lunch])));
    await tester.pumpAndSettle();

    expect(find.text('Cơm gà Bà Buội'), findsOneWidget);
    expect(_legButton, findsNothing);
  });

  _test('TC-28: vùng chạm chặng ≥48dp; chạm thẻ nơi vẫn mở RD-57', (tester) async {
    await tester.pumpWidget(_host(_server));
    await tester.pumpAndSettle();

    final size = tester.getSize(_legButton);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));

    await tester.ensureVisible(find.text('Chùa Cầu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chùa Cầu'));
    await tester.pumpAndSettle();
    expect(find.byType(ActivityDetailScreen), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  _test('TC-28: nội dung chặng thấp (một dòng, không phương tiện) vẫn có vùng chạm ≥48dp', (tester) async {
    // Chữ 60%: phông của test rộng hơn thật, cần nhỏ lại để quãng đường nằm một dòng.
    await tester.pumpWidget(_host(_server, itinerary: _itinerary(leg: _leg(meters: 600, mode: null)), textScale: 0.6));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.text('0.6 km')).height, lessThan(20));
    expect(tester.getSize(_legButton).height, greaterThanOrEqualTo(48));
  });

  _test('trình đọc màn hình đọc phần chặng là một nút chạm được, kèm quãng đường và phương tiện', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(_server));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^$_open'))),
      isSemantics(label: '$_open\n11.8 km\nTaxi, xe công nghệ', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  _test('TC-29: màn 360dp, chữ 100%, số tiền hàng triệu nằm trọn một dòng', (tester) async {
    await _openSheet(tester, _itinerary(leg: _leg(cost: 12500000)));

    expect(tester.getSize(_inSheet(find.text('12.500.000 đ'))).height, lessThan(24 * 1.5));
    expect(tester.takeException(), isNull);
  }, size: const Size(1080, 1920));

  _test('ba ô số đủ chỗ thì nằm ngang một hàng', (tester) async {
    // Chữ 60%: phông của test rộng hơn thật.
    await _openSheet(tester, _itinerary(leg: _leg()), textScale: 0.6);

    final tops = [
      for (final label in ['Thời gian', 'Quãng đường', 'Chi phí']) tester.getTopLeft(_inSheet(find.text(label))).dy,
    ];
    expect(tops.toSet(), hasLength(1));
  });

  _test('TC-29: màn 360dp, chữ 130%, tên dài, có báo trễ, không tràn', (tester) async {
    await _openSheet(
      tester,
      _itinerary(
        leg: _leg(minutes: 85, cost: 1250000),
        nextAt: 9 * 60 + 10,
        from: 'Khu du lịch sinh thái Rừng dừa Bảy Mẫu Cẩm Thanh Hội An',
        to: 'Bảo tàng Điêu khắc Chăm Đà Nẵng và khu trưng bày ngoài trời',
      ),
      textScale: 1.3,
    );

    expect(_inSheet(find.text('Tới nơi lúc 10:25, trễ 1 giờ 15 phút')), findsOneWidget);
    // Số tiền không gãy giữa chữ số: nằm trọn một dòng.
    expect(tester.getSize(_inSheet(find.text('1.250.000 đ'))).height, lessThan(24 * 1.3 * 1.5));
    expect(tester.takeException(), isNull);
  }, size: const Size(1080, 1920));
}
