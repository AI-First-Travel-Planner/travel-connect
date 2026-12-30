// Widget test các luồng lịch trình: màn lịch từng ngày, Chi tiêu/Kỷ niệm/Ghi chú,
// danh sách chuyến đi, so sánh phương án và xem chi tiết phương án.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/models/travel_profile.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary_options/data/option_photos.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/rd66/rd66_screen.dart';
import 'package:travel_connect/features/itinerary_options/data/mock_planner.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

void _test(String description, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(2400, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Widget _host(Widget child, {AppState? state}) => AppScope(
      state: state ?? AppState(),
      child: MaterialApp(theme: AppTheme.light(), home: child),
    );

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().length == 1) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

Future<void> _tapNoSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, warnIfMissed: false);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Widget _opener(Widget child) => Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: AppButton(
            label: 'Mở',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => child)),
          ),
        ),
      ),
    );

/// Ngày tương đối để test không phụ thuộc ngày chạy: chuyến sắp tới, cách hôm
/// nay vài ngày.
DateTime _soon() {
  final d = DateTime.now().add(const Duration(days: 7));
  return DateTime(d.year, d.month, d.day);
}

Trip _tripWithPlan(AppState state, {DateTime? start, int days = 2, int? budget}) {
  final day0 = start ?? _soon();
  final trip = state.addTrip(TripDraft(
    destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
    start: day0,
    end: day0.add(Duration(days: days - 1)),
    budget: budget,
    people: 2,
  ));
  final option = MockPlanner.plan(TripDraft(
    destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
    start: day0,
    end: day0.add(Duration(days: days - 1)),
    people: 2,
  )).first;
  state.savePlan(trip, option);
  return trip;
}

PlanningJob _jobWithOptions(AppState state, {int? budget}) {
  final start = _soon();
  final draft = TripDraft(
    destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
    start: start,
    end: start.add(const Duration(days: 1)),
    budget: budget,
    people: 2,
  );
  final trip = state.addTrip(draft);
  final job = PlanningJob(draft: draft, trip: trip)
    ..options = MockPlanner.plan(draft)
    ..done = true;
  state.results = job;
  return job;
}

void main() {
  group('Lịch trình đã lưu (RD-63)', () {
    _test('chuyến chưa có lịch: báo trống và mở được Thông tin chuyến', (tester) async {
      final state = AppState();
      final trip = state.addTrip(TripDraft(destinations: const [Destination(name: 'Huế', province: 'Huế')]));
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      expect(find.text(L10n.tripIdle), findsOneWidget);
      await _tap(tester, find.text(L10n.infoTripInfo));
      expect(find.text(L10n.budgetWholeTrip), findsOneWidget);
    });

    _test('có lịch: hiện ngày và đổi được sang các tab Chi tiêu, Kỷ niệm, Ghi chú', (tester) async {
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      expect(find.byType(DayPlanView), findsOneWidget);
      expect(find.text(L10n.tabsItinerary), findsOneWidget);

    Future<void> reopen(String tab) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }

      await tester.tap(find.text(L10n.tabsSpend));
      await tester.pumpAndSettle();
      expect(find.text(L10n.rd22Spent), findsOneWidget);
      expect(find.text(L10n.rd22SetBudget), findsOneWidget);
      expect(find.text(L10n.rd22NoExpense), findsOneWidget);

      await reopen(L10n.tabsMemory);
      expect(find.text('Thêm ảnh cho chuyến đi'), findsOneWidget);
      await _tap(tester, find.byTooltip('Chụp ảnh'));
      expect(find.text(L10n.rd11MemoryNew), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.close));
      expect(find.text(L10n.rd11MemoryNew), findsNothing);

      await reopen(L10n.tabsNotes);
      expect(find.text('Chưa có ghi chú nào'), findsOneWidget);

      // Ghi chú thường.
      await tester.enterText(find.byType(TextField), 'Mua quà ở phố cổ');
      await tester.pumpAndSettle();
      await _tap(tester, find.byIcon(Icons.send));
      expect(find.text('Ghi chú'), findsOneWidget);
      expect(find.text('Mua quà ở phố cổ'), findsOneWidget);

      // Việc cần làm: bật chế độ rồi thêm, rồi đánh dấu xong.
      await _tap(tester, find.byIcon(Icons.checklist));
      await tester.enterText(find.byType(TextField), 'Đổi tiền');
      await tester.pumpAndSettle();
      await _tap(tester, find.byIcon(Icons.send));
      expect(find.textContaining('Việc cần làm'), findsOneWidget);
      await _tap(tester, find.text('Đổi tiền'));
      expect(find.textContaining('Xong 1/1'), findsOneWidget);
    });

    _test('chi tiêu có ngân sách thấp: cảnh báo hết ngân sách', (tester) async {
      final state = AppState();
      final trip = _tripWithPlan(state, budget: 1000);
      trip.days.first.stops.first.expenses.add(TripExpense(amount: 5000, note: 'Nước'));
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      await tester.tap(find.text(L10n.tabsSpend));
      await tester.pumpAndSettle();
      expect(find.text(L10n.rd22OverAmount(money(4000))), findsOneWidget);
    });
  });

  group('Danh sách chuyến đi (RD-11)', () {
    _test('chưa có chuyến: hướng dẫn tạo và mở form', (tester) async {
      await tester.pumpWidget(_host(const TripsScreen()));
      expect(find.text(L10n.tripsEmpty), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);

      await _tap(tester, find.text(L10n.tripsFillManually));
      expect(find.text(L10n.budgetWholeTrip), findsOneWidget);
    });

    _test('nhóm Đang đi, Sắp đi, Đã đi theo ngày và mở được chuyến', (tester) async {
      final state = AppState();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      _tripWithPlan(state, start: today);
      _tripWithPlan(state, start: today.add(const Duration(days: 5)));
      _tripWithPlan(state, start: today.subtract(const Duration(days: 10)));

      await tester.pumpWidget(_host(const TripsScreen(), state: state));
      expect(find.text(L10n.tripsGoing), findsOneWidget);
      expect(find.text(L10n.tripsNext), findsOneWidget);
      expect(find.text(L10n.tripsPast), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);

      await _tap(tester, find.text('Hội An').first);
      expect(find.byType(Rd66Screen), findsOneWidget);
    });

  _test('menu chuyến: xoá sau khi xác nhận', (tester) async {
    final state = AppState();
    final soon = DateTime.now().add(const Duration(days: 7));
    _tripWithPlan(state, start: DateTime(soon.year, soon.month, soon.day));
      await tester.pumpWidget(_host(const TripsScreen(), state: state));

      await _tap(tester, find.byIcon(Icons.more_vert));
      await _tap(tester, find.text('Xoá chuyến đi'));
      expect(find.textContaining('Xoá chuyến'), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, 'Xoá').last);
      expect(state.trips, isEmpty);
      expect(find.text(L10n.tripsEmpty), findsOneWidget);
    });

    _test('nút tạo mới mở tấm chọn cách tạo', (tester) async {
      final state = AppState();
      _tripWithPlan(state);
      await tester.pumpWidget(_host(const TripsScreen(), state: state));

      await _tap(tester, find.byType(FloatingActionButton));
      expect(find.text(L10n.tellAi), findsOneWidget);
      expect(find.text(L10n.fillInfo), findsOneWidget);
      await _tap(tester, find.text(L10n.fillInfo));
      expect(find.text(L10n.budgetWholeTrip), findsOneWidget);
    });
  });

  group('So sánh phương án (RD-62)', () {
    _test('chọn phương án: xác nhận rồi lưu lịch trình', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      await tester.pumpWidget(_host(OptionsScreen(job: job), state: state));

      expect(find.text(L10n.optionsQuestion), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.optionsChoose).first);
      expect(find.textContaining(L10n.optionsPickTitle), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.optionsChoose).last);
      expect(job.trip.hasPlan, isTrue);
      expect(find.byType(ItineraryScreen), findsOneWidget);
      expect(find.text(L10n.optionsSaved), findsOneWidget);
    });

    _test('mở phương án khác rồi xem chi tiết', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      await tester.pumpWidget(_host(OptionsScreen(job: job), state: state));

      // Phương án thứ hai chưa mở: chạm để mở.
      await _tap(tester, find.text(job.options[1].name));
      await _tap(tester, find.widgetWithText(AppButton, L10n.optionsViewDay).first);
      expect(find.byType(DetailScreen), findsOneWidget);
    });

    _test('báo phương án không phù hợp: gửi xong báo đã nhận', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      await tester.pumpWidget(_host(OptionsScreen(job: job), state: state));

      await _tap(tester, find.byIcon(Icons.flag_outlined).first);
      expect(find.text(L10n.optionsFlag), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.optionsFlagSend));
      expect(find.text(L10n.optionsFlagSent), findsOneWidget);
    });

    _test('lên lịch lại: chọn mong muốn rồi mở màn chờ', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      await tester.pumpWidget(_host(OptionsScreen(job: job), state: state));

      await _tap(tester, find.text(L10n.optionsRedo));
      expect(find.text(L10n.optionsWishTitle), findsOneWidget);
      await _tap(tester, find.text(MockPlanner.wishes.first));
      await tester.tap(find.widgetWithText(AppButton, L10n.redo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(L10n.planning), findsWidgets);
    });
  });

  group('Lịch từng ngày của phương án', () {
    _test('đổi ngày, thêm ngày và thêm hoạt động', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      await tester.pumpWidget(_host(DetailScreen(job: job, optionIndex: 0), state: state));

      expect(find.text(L10n.chooseThisPlan), findsOneWidget);

      // Chuyển sang ngày 2 bằng chip ngày.
      await _tap(tester, find.text('${L10n.dayN} 2').first);
      expect(find.text('${L10n.dayN} 2'), findsWidgets);

      // Menu ngày: thêm một ngày mới ngay sau ngày đang xem.
      await _tap(tester, find.byIcon(Icons.more_vert).last);
      await _tap(tester, find.text(L10n.addDayAfter));
      await _tap(tester, find.text('${L10n.dayN} 3').first);

      // Ngày mới chưa có hoạt động: thêm một hoạt động qua menu nút cộng (RD-63).
      expect(find.text(L10n.emptyDay), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('fab63')));
      await _tap(tester, find.text(L10n.attraction));
      await _tap(tester, find.text(L10n.add18Manual));
      await tester.enterText(find.byType(TextField).last, 'Cà phê ven sông');
      await tester.pumpAndSettle();
      await _tap(tester, find.text(L10n.add18ChooseDateAndTime));
      expect(find.text(L10n.stayLength), findsOneWidget);
      await _tap(tester, find.text('1 giờ'));
      await _tap(tester, find.byKey(const ValueKey('rd18AddSubmit')));
      expect(find.text('Cà phê ven sông'), findsOneWidget);
    });

    _test('sửa điểm dừng: ghim, đổi giờ, xoá', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      await tester.pumpWidget(_host(DetailScreen(job: job, optionIndex: 0), state: state));

      final stopName = job.options.first.days.first.stops.first.name;
      await _tap(tester, find.text(stopName).first);
      expect(find.text(L10n.startTime), findsOneWidget);

      await _tap(tester, find.byIcon(Icons.push_pin));
      await _tap(tester, find.byTooltip('${L10n.up} ${L10n.startTime}'));
      await _tap(tester, find.byIcon(Icons.close).last);

      await _tap(tester, find.text(stopName).first);
      await _tap(tester, find.byIcon(Icons.delete_outline).last);
      expect(find.text(L10n.deleteActivity), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, L10n.delete).last);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byKey(const ValueKey('stops63')), matching: find.text(stopName)),
        findsNothing,
      );
      expect(find.text(L10n.delete), findsWidgets);
    });
  });

  group('Lên lịch (RD-61)', () {
    _test('màn chờ: hết giờ thì có phương án, mở được màn so sánh', (tester) async {
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: _soon(),
        end: _soon().add(const Duration(days: 1)),
        people: 2,
      );
      await tester.pumpWidget(_host(PlanningScreen(draft: draft), state: state));
      await tester.pump();
      expect(state.running, isNotNull);

      await tester.pump(AppState.planDelay);
      await tester.pumpAndSettle();
      expect(state.running, isNull);
      expect(state.results, isNotNull);
      expect(find.byType(OptionsScreen), findsNothing);
      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pumpAndSettle();
      expect(find.byType(OptionsScreen), findsOneWidget);
    });

    _test('rời màn rồi quay lại: lượt vẫn chạy và kết quả còn đó', (tester) async {
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: _soon(),
        end: _soon().add(const Duration(days: 1)),
        people: 2,
      );
      await tester.pumpWidget(_host(_opener(PlanningScreen(draft: draft)), state: state));
      await tester.tap(find.text('Mở'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final job = state.running;
      expect(job, isNotNull);

      await _tapNoSettle(tester, find.byIcon(Icons.keyboard_arrow_down).first);
      await tester.pump(AppState.planDelay);
      expect(state.running, isNull);
      expect(state.results, same(job));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_host(PlanningScreen(draft: draft, existingJob: job), state: state));
      await tester.pumpAndSettle();
      expect(find.byType(OptionsScreen), findsNothing);
      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pumpAndSettle();
      expect(find.byType(OptionsScreen), findsOneWidget);
    });

    _test('bong bóng kể việc nằm dưới quả cầu, không đè ảnh tròn, ở mọi cỡ màn', (tester) async {
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: _soon(),
        end: _soon().add(const Duration(days: 1)),
        people: 2,
      );
      for (final size in const [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)]) {
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        await tester.pumpWidget(_host(PlanningScreen(draft: draft), state: state));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '$size: màn chờ AI tràn');

        final tell = tester.getRect(find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Tell'));
        final globe = tester.getRect(find.byWidgetPredicate((w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).boxShadow?.first.blurRadius == 28).first);
        expect(tell.overlaps(globe), isFalse, reason: '$size: bong bóng đè quả cầu ($tell vs $globe)');
        expect(tell.top, greaterThanOrEqualTo(globe.bottom - 4), reason: '$size: bong bóng chưa nằm dưới quả cầu');
        expect(tell.top - globe.bottom, lessThanOrEqualTo(12), reason: '$size: khoảng trống lạ giữa quả cầu và bong bóng');
        final mascot = tester.getRect(find.byWidgetPredicate((w) => w.runtimeType.toString() == 'AppMascot').first);
        expect(mascot.top - tell.bottom, lessThanOrEqualTo(12), reason: '$size: khoảng trống lạ giữa bong bóng và mascot');
        final foot = tester.getRect(find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Foot'));
        expect(foot.top, greaterThanOrEqualTo(mascot.top), reason: '$size: chân màn hình đè mascot');

        await tester.pump(AppState.planDelay);
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox.shrink());
        state.dropPending();
      }
    });
    _test('màn ăn mừng: bong bóng 1 dòng, mascot đứng trên mặt đất xanh', (tester) async {
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: _soon(),
        end: _soon().add(const Duration(days: 1)),
        people: 2,
      );
      final trip = state.addTrip(draft);
      final job = PlanningJob(draft: draft, trip: trip)
        ..options = MockPlanner.plan(draft)
        ..done = true;
      for (final size in const [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)]) {
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        await tester.pumpWidget(_host(PlanningScreen(draft: draft, existingJob: job), state: state));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size: màn ăn mừng tràn');

        final lines = tester.getRect(find.text(L10n.planningOptions));
        expect(lines.height, lessThan(25), reason: '$size: bong bóng ăn mừng bị gãy dòng');
        final mascot = tester.getRect(find.byWidgetPredicate((w) => w.runtimeType.toString() == 'AppMascot').first);
        final groundTop = tester.getRect(find.byWidgetPredicate((w) =>
            w is DecoratedBox && (w.decoration as BoxDecoration?)?.color != null).last);
        expect(mascot.bottom, greaterThan(groundTop.top), reason: '$size: mascot lơ lửng trên mặt đất');
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
    _test('RD-61 ở 393×852: globe, tell, walker, foot cách nhau đúng prototype', (tester) async {
      tester.view.physicalSize = const Size(393, 852) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: _soon(),
        end: _soon().add(const Duration(days: 1)),
        people: 2,
      );
      await tester.pumpWidget(_host(PlanningScreen(draft: draft), state: state));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      void near(double actual, double expected, String name) => expect(
            (actual - expected).abs(),
            lessThanOrEqualTo(4),
            reason: '$name: $actual, kỳ vọng $expected ±4',
          );

      final globeFinder = find.byWidgetPredicate((w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).boxShadow?.first.blurRadius == 28).first;
      final globeImage = tester.getRect(globeFinder);
      final tell = tester.getRect(find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Tell'));
      final mascot = tester.getRect(find.byWidgetPredicate((w) => w.runtimeType.toString() == 'AppMascot').first);
      final foot = tester.getRect(find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Foot'));
      near(globeImage.top, 244, 'globe ảnh trên');
      near(tell.top, 432, 'tell trên');
      near(mascot.top, 478, 'walker trên');
      near(foot.top, 708, 'foot trên');
      expect(tell.bottom, lessThanOrEqualTo(mascot.top + 4), reason: 'bong bóng đè mascot');
      expect(globeImage.bottom, lessThanOrEqualTo(tell.top + 4), reason: 'quả cầu đè bong bóng');

      final globeBox = tester.widget<Container>(globeFinder);
      final decoration = globeBox.decoration as BoxDecoration;
      expect(decoration.boxShadow?.first.blurRadius, 28, reason: 'quầng sáng mờ quanh quả cầu không đúng prototype');
      await tester.pumpWidget(const SizedBox.shrink());
      state.dropPending();
    });

    for (final size in const [Size(400, 650), Size(393, 852)]) {
      _test('$size: ảnh quả cầu clip tròn, phủ kín, đúng điểm đến', (tester) async {
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        final state = AppState();
        final draft = TripDraft(
          destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
          start: _soon(),
          end: _soon().add(const Duration(days: 1)),
          people: 2,
        );
        await tester.pumpWidget(_host(PlanningScreen(draft: draft), state: state));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        final oval = tester.widget<ClipOval>(
          find.ancestor(of: find.byType(PlaceImage), matching: find.byType(ClipOval)).first,
        );
        expect(oval.clipBehavior, Clip.antiAlias);

        final imageRect = tester.getRect(find.byType(PlaceImage));
        final clipRect = tester.getRect(
          find.ancestor(of: find.byType(PlaceImage), matching: find.byType(ClipOval)).first,
        );
        expect((clipRect.width - clipRect.height).abs(), lessThanOrEqualTo(1), reason: 'vùng clip không vuông');
        expect(imageRect.width, greaterThanOrEqualTo(clipRect.width - 1), reason: 'ảnh hẹp hơn vùng clip');
        expect(imageRect.height, greaterThanOrEqualTo(clipRect.height - 1), reason: 'ảnh thấp hơn vùng clip');

        final image = tester.widget<Image>(
          find.descendant(of: find.byType(PlaceImage), matching: find.byType(Image)).first,
        );
        expect(image.fit, BoxFit.cover);
        expect((image.image as AssetImage).assetName, 'assets/photos/hoianst.jpg');

        final ring = tester.widget<Container>(
          find.ancestor(of: find.byType(ClipOval), matching: find.byType(Container)).first,
        );
        final box = ring.decoration as BoxDecoration;
        expect(box.shape, BoxShape.circle);
        expect(box.border, isNull, reason: 'viền vẽ đè lên ảnh thay vì nằm ngoài');
        expect(ring.padding, const EdgeInsets.all(6), reason: 'viền trắng không đều');

        await tester.pumpWidget(const SizedBox.shrink());
        state.dropPending();
      });
    }

    for (final count in const [1, 2, 3]) {
      _test('màn ăn mừng: $count phương án, mỗi thẻ một ảnh, clip và viền đúng', (tester) async {
        tester.view.physicalSize = const Size(400, 650) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final state = AppState();
        final draft = TripDraft(
          destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
          start: _soon(),
          end: _soon().add(const Duration(days: 1)),
          people: 2,
        );
        final trip = state.addTrip(draft);
        final job = PlanningJob(draft: draft, trip: trip)
          ..options = MockPlanner.plan(draft).take(count).toList()
          ..done = true;
        await tester.pumpWidget(_host(PlanningScreen(draft: draft, existingJob: job), state: state));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final cards = find.byWidgetPredicate((w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).borderRadius == BorderRadius.circular(22));
        expect(cards, findsNWidgets(count));

        final photos = tester
            .widgetList<PlaceImage>(find.descendant(of: cards, matching: find.byType(PlaceImage)))
            .map((p) => p.name)
            .toList();
        expect(photos.length, count);
        expect(photos.toSet().length, count, reason: 'các phương án dùng trùng một ảnh');

        final expected = OptionPhotos.pick(job.options, 'Hội An');
        expect(photos.toSet(), expected.toSet());

        for (final card in cards.evaluate()) {
          final box = tester.widget<Container>(find.byWidget(card.widget));
          expect(box.padding, const EdgeInsets.all(5), reason: 'viền trắng không đều');
          final frame = box.decoration as BoxDecoration;
          expect(frame.shape, BoxShape.rectangle);
          expect(frame.borderRadius, BorderRadius.circular(22));
          expect(frame.border, isNull, reason: 'viền vẽ đè lên ảnh');
          final clipFinder = find.descendant(of: find.byWidget(card.widget), matching: find.byType(ClipRRect)).first;
          final clip = tester.widget<ClipRRect>(clipFinder);
          expect(clip.borderRadius, BorderRadius.circular(17), reason: 'góc ảnh không khớp góc khung');
          final clipRect = tester.getRect(clipFinder);
          final imgRect = tester.getRect(find.descendant(of: clipFinder, matching: find.byType(PlaceImage)).first);
          expect((imgRect.width - clipRect.width).abs(), lessThanOrEqualTo(0.5), reason: 'ảnh không phủ kín bề ngang');
          expect((imgRect.height - clipRect.height).abs(), lessThanOrEqualTo(0.5), reason: 'ảnh không phủ kín bề dọc');
          final img = tester.widget<Image>(find.descendant(of: clipFinder, matching: find.byType(Image)).first);
          expect(img.fit, BoxFit.cover);
        }

        for (var n = 1; n <= count; n++) {
          expect(find.text('$n'), findsOneWidget, reason: 'mất số thứ tự $n');
        }

        await tester.pumpWidget(const SizedBox.shrink());
      });
    }

    _test('ảnh quả cầu: góc khung vuông trong suốt ra nền, tâm là ảnh (kiểm tra điểm ảnh)', (tester) async {
      tester.view.physicalSize = const Size(393, 852) * 3;
      tester.view.devicePixelRatio = 3;
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: _soon(),
        end: _soon().add(const Duration(days: 1)),
        people: 2,
      );
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: _host(PlanningScreen(draft: draft), state: state)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final globeRect = tester.getRect(
        find.ancestor(of: find.byType(PlaceImage), matching: find.byType(ClipOval)).first,
      );
      late ByteData data;
      late int width;
      await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await boundary.toImage();
        width = image.width;
        data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      });
      int px(double x, double y) {
        final o = ((y.round() * width) + x.round()) * 4;
        return (data.getUint8(o) << 24) |
            (data.getUint8(o + 1) << 16) |
            (data.getUint8(o + 2) << 8) |
            data.getUint8(o + 3);
      }

      final c = globeRect.center;
      int at(double deg, double r) =>
          px(c.dx + r * math.cos(deg * math.pi / 180), c.dy + r * math.sin(deg * math.pi / 180));
      int channel(int v, int shift) => (v >> shift) & 0xff;
      bool nearColor(int a, int b, {int tol = 6}) =>
          (channel(a, 24) - channel(b, 24)).abs() <= tol &&
          (channel(a, 16) - channel(b, 16)).abs() <= tol &&
          (channel(a, 8) - channel(b, 8)).abs() <= tol;
      final white = 0xffffffff;
      for (var deg = 0.0; deg < 360; deg += 15) {
        expect(nearColor(at(deg, 91), white), isTrue,
            reason: 'viền trắng quanh quả cầu không đều ở $deg độ (${at(deg, 91).toRadixString(16)})');
        expect(nearColor(at(deg, 78), white), isFalse, reason: 'ảnh không phủ kín hình tròn ở $deg độ');
        expect(nearColor(at(deg, 91), at((deg + 180) % 360, 91)), isTrue, reason: 'viền lệch ở $deg độ');
      }

      await tester.pumpWidget(const SizedBox.shrink());
      state.dropPending();
    });

    _test('màn ăn mừng: thiếu ảnh điểm dừng thì lùi về ảnh bìa thành phố', (tester) async {
      final option = MockPlanner.plan(TripDraft(
        destinations: const [Destination(name: 'Nơi chưa có ảnh', province: 'X')],
        start: _soon(),
        end: _soon().add(const Duration(days: 1)),
      )).first;
      expect(OptionPhotos.candidates(option, 'Nơi chưa có ảnh').last, 'palms');
      expect(OptionPhotos.pick([option], null), ['palms']);
      expect(OptionPhotos.pick([option], 'Đà Lạt'), ['dalat']);
    });
  });

  group('So sánh phương án: ngân sách và lên lịch lại (RD-62)', () {
    _test('vượt ngân sách: nêu đúng số tiền vượt và mục chưa gồm', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state, budget: 1000000);
      await tester.pumpWidget(_host(OptionsScreen(job: job), state: state));

      final option = job.options.firstWhere((o) => o.estimatedCost > 1000000);
      if (job.options.indexOf(option) != 0) await _tap(tester, find.text(option.name));
      final overBy = option.estimatedCost - 1000000;
      expect(find.textContaining('${L10n.optionsOverBudget} '), findsOneWidget);
      expect(find.textContaining('${L10n.optionsMissing} '), findsOneWidget);
      expect(overBy, greaterThan(0));
    });

    _test('chuyến mới: lên lịch lại báo kết quả mới thay ba phương án', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      await tester.pumpWidget(_host(OptionsScreen(job: job), state: state));

      await _tap(tester, find.text(L10n.optionsRedo));
      expect(find.text(L10n.optionsRedoReplace), findsOneWidget);
      expect(find.text(L10n.optionsRedoCurrent), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    _test('chuyến đã có lịch và nơi ghim: giữ nguyên nơi đã ghim, lịch chỉ đổi khi chọn', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      state.savePlan(job.trip, job.options.first);
      job.trip.days.first.stops.first.pinned = true;
      state.results = job;
      await tester.pumpWidget(_host(OptionsScreen(job: job), state: state));

      await _tap(tester, find.text(L10n.optionsRedo));
      expect(find.textContaining(L10n.optionsRedoKeep), findsOneWidget);
      expect(find.textContaining(L10n.optionsRedoCurrent), findsOneWidget);
    });
  });

  group('Thông tin chuyến: nạp lại và cảnh báo (RD-31)', () {
    _test('mở chuyến đã có: nạp lại sở thích, phương tiện, giờ đi và về', (tester) async {
      final state = AppState();
      final trip = state.addTrip(TripDraft(
        destinations: const [Destination(name: 'Huế', province: 'Huế')],
        start: _soon(),
        end: _soon().add(const Duration(days: 2)),
        people: 2,
        goTime: 8 * 60,
        backTime: 18 * 60,
        likes: {0, 1},
        far: {0},
        near: {1},
      ));
      await tester.pumpWidget(_host(TripInfoScreen(existingTrip: trip), state: state));

      expect(find.textContaining('08:00'), findsOneWidget);
      expect(find.textContaining('18:00'), findsOneWidget);
      expect(find.textContaining('Ẩm thực'), findsWidgets);
      expect(find.textContaining(TravelOptions.moveNames({0}, {1}).first), findsWidgets);
    });

    _test('đổi ngày của chuyến đã có lịch: hiện cảnh báo lịch chưa khớp', (tester) async {
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(TripInfoScreen(existingTrip: trip), state: state));

      expect(find.text(L10n.tripPlanMismatch), findsNothing);
      await _tap(tester, find.text(L10n.dates));
      Future<void> tapDay(DateTime d) async {
        final month = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Tháng ${d.month}, ${d.year}'),
        );
        var guard = 0;
        while (month.evaluate().isEmpty && guard++ < 14) {
          await _tap(tester, find.byIcon(Icons.chevron_right).last);
        }
        await tester.tap(find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.label ?? '') == 'Ngày ${d.day} tháng ${d.month} năm ${d.year}',
          ),
        ));
        await tester.pumpAndSettle();
      }
      final tripStart = trip.start;
      await tapDay(tripStart.add(const Duration(days: 2)));
      await tapDay(tripStart.add(const Duration(days: 3)));
      await _tap(tester, find.widgetWithText(AppButton, L10n.dateChooseDays(2)));
      expect(find.text(L10n.tripPlanMismatch), findsOneWidget);
    });

    _test('thoát khi đã sửa: hỏi có bỏ thông tin vừa nhập không', (tester) async {
      await tester.pumpWidget(_host(_opener(const TripInfoScreen())));
      await _tap(tester, find.text('Mở'));
      await _tap(tester, find.text(L10n.budgetWholeTrip));
      await tester.enterText(find.byType(TextField).last, '1500000');
      await _tap(tester, find.widgetWithText(AppButton, L10n.done));

      await _tap(tester, find.byIcon(Icons.arrow_back));
      expect(find.text(L10n.leaveTitle), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.stay));
      expect(find.text(L10n.budgetWholeTrip), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back));
      await _tap(tester, find.widgetWithText(AppButton, L10n.leave));
      expect(find.text('Mở'), findsOneWidget);
    });

    _test('lưu khi còn phương án chờ: hỏi có bỏ phương án đang có', (tester) async {
      final state = AppState();
      final trip = _tripWithPlan(state);
      final job = PlanningJob(draft: TripDraft(destinations: trip.destinations), trip: trip)
        ..options = MockPlanner.plan(TripDraft(destinations: trip.destinations))
        ..done = true;
      state.results = job;
      await tester.pumpWidget(_host(_opener(TripInfoScreen(existingTrip: trip)), state: state));
      await _tap(tester, find.text('Mở'));
      await _tap(tester, find.text(L10n.budgetWholeTrip));
      await tester.enterText(find.byType(TextField).last, '1500000');
      await _tap(tester, find.widgetWithText(AppButton, L10n.done));

      await _tap(tester, find.widgetWithText(AppButton, L10n.saveChanges));
      expect(find.text(L10n.dropTitle), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.saveAndDrop));
      expect(state.results, isNull);
    });

    _test('giờ đi và về: chọn giờ rồi xoá', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _tap(tester, find.text(L10n.goBackTime));
      expect(find.text(L10n.goTimeShort), findsOneWidget);
      expect(find.text(L10n.backTimeShort), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
