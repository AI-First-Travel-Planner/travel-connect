import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
// Widget test các luồng lịch trình: màn lịch từng ngày, Chi tiêu/Kỷ niệm/Ghi chú,
// danh sách chuyến đi, so sánh phương án và xem chi tiết phương án.

import 'package:flutter/material.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary_options/data/mock_planner.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

void _test(String description, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(2400, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Widget _host(Widget child, {AppState? state}) => appRoot(remoteOverrides, child: AppScope(
      state: state ?? AppState(),
      child: MaterialApp(theme: AppTheme.light(), home: child),
    ));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().length == 1) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

Trip _tripWithPlan(AppState state, {DateTime? start, int days = 2, int? budget}) {
  final day0 = start ?? DateTime(2026, 12, 20);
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
  final draft = TripDraft(
    destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
    start: DateTime(2026, 12, 20),
    end: DateTime(2026, 12, 21),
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
 _test('RD-11: bản dev có ba nhóm và xem trước xoá', (tester) async {
 await tester.pumpWidget(appRoot(fakeOverrides,child: AppScope(state:AppState(),child:MaterialApp(theme:AppTheme.light(),home:const TripsScreen()))));
 await tester.pump(const Duration(milliseconds:310));
 expect(find.byType(Skeleton),findsOneWidget);
 await tester.pumpAndSettle();
 expect(find.text('Ngày 2/3'),findsOneWidget);
 expect(find.text('12:00 Quán Bà Dưỡng'),findsOneWidget);
 expect(find.byTooltip('Lên lịch chuyến mới'),findsOneWidget);
 await _tap(tester,find.byIcon(Icons.more_vert).first);
 await _tap(tester,find.text('Xoá chuyến đi'));
 await tester.pump(const Duration(milliseconds:450));
 await tester.pumpAndSettle();
 expect(find.text('Xoá chuyến Đà Nẵng · Hội An?'),findsOneWidget);
 expect(find.textContaining('Cả nhóm 2 người khác'), findsOneWidget);
 await _tap(tester,find.text('Huỷ'));
 expect(find.text('Đà Nẵng · Hội An'), findsOneWidget);
 });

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
        await _tap(tester, find.text(tab));
      }

      await _tap(tester, find.text(L10n.tabsSpend));
      expect(find.text('Đã chi (ước tính)'), findsOneWidget);
      expect(find.text('Chưa có ngân sách cho chuyến này'), findsOneWidget);

      await reopen(L10n.tabsMemory);
      expect(find.text('Thêm ảnh cho chuyến đi'), findsOneWidget);
      await _tap(tester, find.byTooltip('Chụp ảnh'));
      expect(find.textContaining('cần quyền camera'), findsOneWidget);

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
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      await _tap(tester, find.text(L10n.tabsSpend));
      expect(find.textContaining('Đã hết ngân sách'), findsOneWidget);
      expect(find.text('Đã dùng hết ngân sách của chuyến đi.'), findsOneWidget);
    });
  });

  group('Danh sách chuyến đi (RD-11)', () {
    _test('chưa có chuyến: hướng dẫn tạo và mở form', (tester) async {
      await tester.pumpWidget(_host(const TripsScreen()));
      await tester.pumpAndSettle();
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
      await tester.pumpAndSettle();
      expect(find.text(L10n.tripsGoing), findsOneWidget);
      expect(find.text(L10n.tripsNext), findsOneWidget);
      expect(find.text(L10n.tripsPast), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);

      await _tap(tester, find.text('Hội An').first);
      expect(find.byType(ItineraryScreen), findsOneWidget);
    });

    _test('menu chuyến: xoá sau khi xác nhận', (tester) async {
      final state = AppState();
      _tripWithPlan(state);
      // Cố định "hôm nay" trước ngày bắt đầu 20/12/2026 để chuyến luôn ở nhóm Sắp đi (BUG-001).
      await tester.pumpWidget(_host(TripsScreen(today: DateTime(2026, 12, 10)), state: state));
      await tester.pumpAndSettle();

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
      await tester.pumpAndSettle();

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

      // Ngày mới chưa có hoạt động: thêm một hoạt động từ gợi ý.
      expect(find.text(L10n.emptyDay), findsOneWidget);
      await _tap(tester, find.textContaining(L10n.addActivity).first);
      expect(find.text('Cà phê ven sông'), findsOneWidget);
      await _tap(tester, find.text('Cà phê ven sông'));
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
      await _tap(tester, find.byIcon(Icons.add).first);
      await _tap(tester, find.byIcon(Icons.close).last);

      await _tap(tester, find.text(stopName).first);
      await _tap(tester, find.byIcon(Icons.delete_outline).last);
      expect(find.text('Đã xoá'), findsOneWidget);
    });
  });
}
