import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/time_wheel.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary_options/data/mock_planner.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

DateTime _soon() {
  final d = DateTime.now().add(const Duration(days: 7));
  return DateTime(d.year, d.month, d.day);
}

Widget _host(Widget child, {AppState? state, bool dark = false}) => AppScope(
      state: state ?? AppState(),
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: child,
      ),
    );

Trip _tripWithPlan(AppState state, {int days = 2}) {
  final start = _soon();
  final draft = TripDraft(
    destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
    start: start,
    end: start.add(Duration(days: days - 1)),
    people: 2,
  );
  final trip = state.addTrip(draft);
  state.savePlan(trip, MockPlanner.plan(draft).first);
  return trip;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void _phone(WidgetTester tester, {Size size = const Size(393, 852), double scale = 1}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}

void main() {
  group('RD-63n bánh xe chọn giờ', () {
    testWidgets('mở bánh xe, vuốt đổi giờ và phút, Xong trả số phút', (tester) async {
      _phone(tester);
      int? got;
      await tester.pumpWidget(_host(Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: AppButton(
              label: 'Mở',
              onPressed: () async => got = await showTimeWheel(context, initial: 8 * 60 + 20),
            ),
          ),
        ),
      )));
      await _tap(tester, find.text('Mở'));

      expect(find.byType(TimeWheelSheet), findsOneWidget);
      expect(find.text(L10n.chooseTime), findsOneWidget);
      expect(find.text('08'), findsWidgets);
      expect(find.text('20'), findsWidgets);

      final hourRect = tester.getRect(find.byKey(const ValueKey('wheel-hour')));
      final minuteRect = tester.getRect(find.byKey(const ValueKey('wheel-minute')));
      expect(hourRect.width, 96, reason: 'cột giờ không đúng bề ngang .wh63');
      expect(hourRect.height, 240, reason: 'cột giờ không đúng chiều cao .wh63 (5 nấc × 48)');
      expect(minuteRect.width, 96);
      expect(minuteRect.left, greaterThan(hourRect.right), reason: 'phút phải nằm bên phải giờ');

      await tester.drag(find.byKey(const ValueKey('wheel-hour')), const Offset(0, -48));
      await tester.pumpAndSettle();
      await tester.drag(find.byKey(const ValueKey('wheel-minute')), const Offset(0, -48));
      await tester.pumpAndSettle();

      await _tap(tester, find.widgetWithText(AppButton, L10n.done));
      expect(got, 9 * 60 + 25);
    });

    testWidgets('phút chỉ chạy mốc 5 phút, đủ 12 nấc', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_host(TimeWheelSheet(initial: 0)));
      final wheel = find.byKey(const ValueKey('wheel-minute'));
      final seen = <String>{};
      for (var i = 0; i < 12; i++) {
        seen.addAll(tester
            .widgetList<Text>(find.descendant(of: wheel, matching: find.byType(Text)))
            .map((t) => t.data)
            .whereType<String>());
        await tester.drag(wheel, const Offset(0, -48));
        await tester.pumpAndSettle();
      }
      expect(seen, containsAll(['00', '05', '10', '55']));
      expect(seen.any((v) => int.parse(v) % 5 != 0), isFalse, reason: 'có nấc không phải mốc 5 phút: $seen');
    });

    testWidgets('bánh xe ở 360×800, giao diện tối, chữ 130% vẫn không tràn', (tester) async {
      _phone(tester, size: const Size(360, 800), scale: 1.3);
      AppColors.apply(Brightness.dark);
      addTearDown(AppColors.reset);
      await tester.pumpWidget(_host(TimeWheelSheet(initial: 23 * 60 + 55), dark: true));
      expect(tester.takeException(), isNull);
      final xong = tester.getRect(find.widgetWithText(AppButton, L10n.done));
      expect(xong.height, greaterThanOrEqualTo(48), reason: 'nút Xong nhỏ hơn vùng chạm 48dp');
      expect(xong.bottom, lessThanOrEqualTo(800));
    });

    testWidgets('Thông tin chuyến: giờ đi và về dùng bánh xe thay hộp chọn giờ Material', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _tap(tester, find.text(L10n.goBackTime));
      await _tap(tester, find.text(L10n.goTimeShort));

      expect(find.byType(TimeWheelSheet), findsOneWidget);
      expect(find.byType(TimePickerDialog), findsNothing);
      await _tap(tester, find.widgetWithText(AppButton, L10n.done).last);
      expect(find.textContaining('08:00'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('RD-63i giữ lâu một nơi', () {
    testWidgets('giữ lâu mở Chỉ đường, Chuyển, Cố định, Xoá; Cố định đổi nhãn', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final stop = trip.days.first.stops.first;
      await tester.longPress(find.text(stop.name).first);
      await tester.pumpAndSettle();

      expect(find.text(L10n.directions), findsOneWidget);
      expect(find.text(L10n.moveDay), findsOneWidget);
      expect(find.text(L10n.pin), findsOneWidget);
      expect(find.text(L10n.delete), findsOneWidget);

      for (final label in [L10n.directions, L10n.moveDay, L10n.pin, L10n.delete]) {
        expect(tester.getRect(find.text(label)).height, greaterThan(0));
      }

      await _tap(tester, find.text(L10n.pin));
      expect(stop.pinned, isTrue);
      await tester.longPress(find.text(stop.name).first);
      await tester.pumpAndSettle();
      expect(find.text(L10n.unpin), findsOneWidget);
      await _tap(tester, find.text(L10n.unpin));
      expect(stop.pinned, isFalse);
    });

    testWidgets('Xoá trong popup: hỏi xác nhận rồi bỏ khỏi ngày', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final stop = trip.days.first.stops.first;
      final before = trip.days.first.stops.length;
      await tester.longPress(find.text(stop.name).first);
      await tester.pumpAndSettle();
      await _tap(tester, find.text(L10n.delete));
      expect(find.text(L10n.deleteActivity), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.delete).last);
      expect(trip.days.first.stops.length, before - 1);
    });

    testWidgets('Chuyển bị khoá khi chuyến chỉ có một ngày', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state, days: 1);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.longPress(find.text(trip.days.first.stops.first.name).first);
      await tester.pumpAndSettle();
      final tile = tester.widget<InkWell>(
        find.ancestor(of: find.text(L10n.moveDay), matching: find.byType(InkWell)).first,
      );
      expect(tile.onTap, isNull, reason: 'Chuyển phải bị khoá khi chỉ có một ngày');
    });

    testWidgets('giữ lâu ở 360×800, tối, chữ 130%: popup không tràn', (tester) async {
      _phone(tester, size: const Size(360, 800), scale: 1.3);
      AppColors.apply(Brightness.dark);
      addTearDown(AppColors.reset);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state, dark: true));
      await tester.longPress(find.text(trip.days.first.stops.first.name).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text(L10n.delete)).height, greaterThan(0));
    });
  });

  group('RD-31k / RD-31l lịch trình chưa khớp', () {
    testWidgets('ngày đổi sau khi lưu: màn lịch trình hiện banner và nút Lên lịch lại', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      expect(trip.planMismatch, isFalse);

      state.updateTrip(trip, TripDraft(
        destinations: trip.destinations,
        start: trip.start.add(const Duration(days: 1)),
        end: trip.end.add(const Duration(days: 1)),
      ));
      final updated = state.trips.first;
      expect(updated.planMismatch, isTrue);

      await tester.pumpWidget(_host(ItineraryScreen(trip: updated), state: state));
      expect(find.text(L10n.itineraryMismatch), findsOneWidget);
      expect(find.text(L10n.itineraryMismatchBody), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.redo), findsWidgets);

      await _tap(tester, find.widgetWithText(AppButton, L10n.redo).first);
      expect(find.byType(PlanningScreen), findsOneWidget);
    });

    testWidgets('điểm đến đổi cũng báo chưa khớp; lịch khớp thì không hiện banner', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      expect(find.text(L10n.itineraryMismatch), findsNothing);

      state.updateTrip(trip, TripDraft(
        destinations: const [Destination(name: 'Huế', province: 'Huế')],
        start: trip.start,
        end: trip.end,
      ));
      await tester.pumpWidget(_host(ItineraryScreen(trip: state.trips.first), state: state));
      expect(find.text(L10n.itineraryMismatch), findsOneWidget);
    });

    testWidgets('31l: sửa chuyến đang có phương án chờ chọn thì hỏi bỏ phương án', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      final draft = TripDraft(destinations: trip.destinations, start: trip.start, end: trip.end, people: 2);
      final job = PlanningJob(draft: draft, trip: trip)
        ..options = MockPlanner.plan(draft)
        ..done = true;
      state.results = job;

      await tester.pumpWidget(_host(const SizedBox.shrink(), state: state));
      await tester.pumpWidget(_host(_Opener(child: TripInfoScreen(existingTrip: trip)), state: state));
      await _tap(tester, find.text('Mở'));
      await _tap(tester, find.text(L10n.budgetWholeTrip));
      await tester.enterText(find.byType(TextField).last, '1500000');
      await _tap(tester, find.widgetWithText(AppButton, L10n.done));

      await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
      expect(find.text(L10n.dropTitle), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.saveAndDrop));
      expect(state.results, isNull);
    });
  });

  group('RD-63k đổi phương tiện từng chặng', () {
    testWidgets('bấm chặng mở sheet, chọn phương tiện đổi thời gian theo mock', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final from = trip.days.first.stops.first;
      await _tap(tester, find.byIcon(Icons.directions_walk).first);
      expect(find.text(L10n.inCity), findsOneWidget);
      expect(find.text(L10n.goFar), findsOneWidget);

      await _tap(tester, find.widgetWithText(AppChip, 'Xe máy'));
      expect(from.leg, LegMode.motorbike);
      final km = (from.id + trip.days.first.stops[1].id) % 3;
      const kmValues = [0.6, 3.1, 4.8];
      final expected = LegMode.motorbike.minutesFor(kmValues[km]);
      expect(find.text('$expected ${L10n.minutesShort}'), findsWidgets);
    });

    testWidgets('đi bộ và taxi cho thời gian, chi phí khác nhau', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      final from = trip.days.first.stops.first;

      await _tap(tester, find.byIcon(Icons.directions_walk).first);
      await _tap(tester, find.widgetWithText(AppChip, 'Đi bộ'));
      expect(from.leg, LegMode.walk);
      await _tap(tester, find.byIcon(Icons.directions_walk).first);
      await _tap(tester, find.widgetWithText(AppChip, 'Taxi, xe công nghệ'));
      expect(from.leg, LegMode.taxi);
      expect(LegMode.taxi.minutesFor(3.1), lessThan(LegMode.walk.minutesFor(3.1)));
      expect(LegMode.taxi.costFor(3.1), greaterThan(0));
    });

    testWidgets('sheet chặng ở 400×650, tối, chữ 130%: không tràn, nút ≥48dp', (tester) async {
      _phone(tester, size: const Size(400, 650), scale: 1.3);
      AppColors.apply(Brightness.dark);
      addTearDown(AppColors.reset);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state, dark: true));
      await _tap(tester, find.byIcon(Icons.directions_walk).first);
      expect(tester.takeException(), isNull);
      final chip = tester.getRect(find.widgetWithText(AppChip, 'Xe máy'));
      expect(chip.height, greaterThanOrEqualTo(48), reason: 'chip phương tiện nhỏ hơn 48dp');
    });
  });
  group('RD-63 bố cục theo prototype', () {
    testWidgets('bìa phủ tận đỉnh, không AppBar; nút quay lại trái, ⋮ phải, không mascot trên bìa', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      expect(find.byType(AppBar), findsNothing, reason: 'còn AppBar riêng phía trên');
      final cover = tester.getRect(find.byKey(const ValueKey('cover63')));
      expect(cover.top, 0, reason: 'ảnh bìa không bắt đầu ở đỉnh màn hình');
      expect(cover.height, greaterThanOrEqualTo(248));

      final back = tester.getRect(find.byKey(const ValueKey('coverBack')));
      final menu = tester.getRect(find.byKey(const ValueKey('coverMenu')));
      expect(back.left, lessThan(80), reason: 'nút quay lại không ở góc trái');
      expect(menu.right, lessThanOrEqualTo(393));
      expect(find.byKey(const ValueKey('coverAssistant')), findsNothing, reason: 'còn nút mascot trên ảnh bìa');
      expect(back.width, greaterThanOrEqualTo(40));
    });

    testWidgets('bốn tab nằm trong thanh bo tròn đè dưới đáy ảnh bìa', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final tabs = tester.getRect(find.byKey(const ValueKey('tabs63')));
      final cover = tester.getRect(find.byKey(const ValueKey('cover63')));
      expect(tabs.bottom, lessThanOrEqualTo(cover.bottom));
      expect(tabs.top, greaterThan(cover.top));
      for (final label in [L10n.tabsItinerary, L10n.tabsSpend, L10n.tabsMemory, L10n.tabsNotes]) {
        final r = tester.getRect(find.text(label));
        expect(tabs.contains(r.center), isTrue, reason: '$label nằm ngoài thanh tab');
      }
      final first = tester.getRect(find.text(L10n.tabsItinerary));
      final last = tester.getRect(find.text(L10n.tabsNotes));
      expect(first.left, lessThan(last.left), reason: 'thứ tự tab sai');
    });

    testWidgets('chip ngày đang chọn có nút ⋮ ngay cạnh; thẻ điểm trắng bo 20; cột trái 52; FAB dưới phải', (tester) async {
      _phone(tester, size: const Size(393, 852));
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final chip = tester.getRect(find.byKey(const ValueKey('dayChip0')));
      final dots = tester.getRect(find.byKey(const ValueKey('dayMenu63')));
      expect(dots.left, greaterThan(chip.right - 1), reason: '⋮ không nằm ngay sau chip ngày đang chọn');

      final card = tester.widget<Container>(find.byKey(const ValueKey('stopCard63')).first);
      final deco = card.decoration! as BoxDecoration;
      expect(deco.color, AppColors.surface);
      expect((deco.borderRadius! as BorderRadius).topLeft.x, 20);

      final axis = tester.getRect(find.byKey(const ValueKey('axis63')).first);
      expect(axis.width, 52);

      final fab = tester.getRect(find.byKey(const ValueKey('fab63')));
      expect(fab.width, greaterThanOrEqualTo(56));
      expect(fab.right, closeTo(393 - 16, 1), reason: 'FAB không ở mép phải');
      expect(fab.bottom, closeTo(852 - 24, 1), reason: 'FAB không ở đáy phải');

      final night = tester.widget<Container>(find.byKey(const ValueKey('night63')));
      final nightDeco = night.decoration! as BoxDecoration;
      expect(nightDeco.color, AppColors.surface);
      expect((nightDeco.borderRadius! as BorderRadius).topLeft.x, 20);
    });

    testWidgets('tên thành phố dài ở 360 không bị cụm nút trên bìa che', (tester) async {
      _phone(tester, size: const Size(360, 800));
      final state = AppState();
      final start = _soon();
      final trip = state.addTrip(TripDraft(
        destinations: const [Destination(name: 'Vịnh Nha Trang', province: 'Khánh Hoà')],
        start: start,
        end: start.add(const Duration(days: 1)),
        people: 2,
      ));
      state.savePlan(trip, MockPlanner.plan(TripDraft(destinations: trip.destinations, start: start, end: start.add(const Duration(days: 1)), people: 2)).first);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final title = tester.getRect(find.byKey(const ValueKey('coverTitle63')));
      final menu = tester.getRect(find.byKey(const ValueKey('coverMenu')));
      expect(title.top, greaterThan(menu.bottom), reason: 'tiêu đề chạm cụm nút trên');
      expect(title.right, lessThanOrEqualTo(393));
      expect(tester.takeException(), isNull);
    });

    testWidgets('mascot dưới góc mở trợ lý 28d; ⋮ mở menu chuyến', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      await _tap(tester, find.byKey(const ValueKey('coverMenu')));
      expect(find.text(L10n.estimateCost), findsOneWidget);
      expect(find.text(L10n.infoTripInfo), findsOneWidget);
      await _tap(tester, find.text(L10n.estimateCost));
      expect(find.text(L10n.rd64Title), findsOneWidget);

      await _tap(tester, find.byType(BackButton));

      await _tap(tester, find.byKey(const ValueKey('assistantFab63')));
      expect(find.text(L10n.askHiTripFor(trip.title)), findsOneWidget);
      expect(find.text(L10n.askStartLate), findsOneWidget);
    });

    testWidgets('bản tối và 360×800 chữ 130%: không tràn, chữ trên bìa đọc được', (tester) async {
      _phone(tester, size: const Size(360, 800), scale: 1.3);
      AppColors.apply(Brightness.dark);
      addTearDown(AppColors.reset);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state, dark: true));
      expect(tester.takeException(), isNull);
      final chip = tester.getRect(find.byKey(const ValueKey('dayChip0')));
      expect(chip.height, greaterThan(0));
      final fab = tester.getRect(find.byKey(const ValueKey('fab63')));
      expect(fab.bottom, lessThanOrEqualTo(800));
    });

    testWidgets('FAB mở menu thêm hoạt động như 63l', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await _tap(tester, find.byKey(const ValueKey('fab63')));
      expect(find.text('Địa điểm tham quan'), findsOneWidget);
      expect(find.text('Tìm tour'), findsOneWidget);
      expect(find.text('Khách sạn, nơi lưu trú'), findsOneWidget);
      expect(find.text('Nhà hàng'), findsOneWidget);
      expect(find.text(L10n.travelTime), findsOneWidget);
      expect(find.text(L10n.tabsSpend).last, findsOneWidget);
      expect(find.text('Quét hoá đơn'), findsOneWidget);
      expect(find.text('Check-in'), findsOneWidget);
    });

    testWidgets('mascot nằm ngay trên nút +, cùng trục dọc, cách 12dp', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final mascot = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
      final fab = tester.getRect(find.byKey(const ValueKey('fab63')));
      expect(mascot.center.dx, moreOrLessEquals(fab.center.dx, epsilon: 1), reason: 'lệch trục dọc');
      expect(fab.top - mascot.bottom, moreOrLessEquals(12, epsilon: 1), reason: 'khoảng cách không phải 12dp');
      expect(mascot.width, greaterThanOrEqualTo(48));
      expect(mascot.height, greaterThanOrEqualTo(48));
      expect(mascot.width, lessThanOrEqualTo(fab.width));
      expect(mascot.right, lessThanOrEqualTo(fab.right));
      expect(mascot.left, greaterThanOrEqualTo(fab.left));
    });

    testWidgets('mascot dùng nền sáng và viền xanh token ở cả hai bản màu', (tester) async {
      for (final dark in [false, true]) {
        if (dark) {
          AppColors.apply(Brightness.dark);
        } else {
          AppColors.reset();
        }
        _phone(tester);
        final state = AppState();
        final trip = _tripWithPlan(state);
        await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state, dark: dark));
        final material = tester.widget<Material>(find.byKey(const ValueKey('assistantMascot63')));
        expect(material.color, AppColors.surface);
        final shape = material.shape! as CircleBorder;
        expect(shape.side.color, AppColors.primary);
        expect(shape.side.width, 2);
        expect(tester.takeException(), isNull);
      }
      AppColors.reset();
    });

    testWidgets('semantics mascot là "Nhờ La Cà sửa lịch"; không còn tooltip đổi quán', (tester) async {
      final handle = tester.ensureSemantics();
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      expect(find.bySemanticsLabel(L10n.askEditPlan), findsOneWidget);
      expect(find.byType(Tooltip), findsNothing);
      final swap = find.byIcon(Icons.swap_horiz);
      if (swap.evaluate().isNotEmpty) {
        await _tap(tester, swap.first);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text(L10n.swapEatery), findsNothing);
      }
      handle.dispose();
    });

    testWidgets('danh sách cuộn qua được cả mascot và nút +', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final mascot = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
      final scroll = find.byKey(const ValueKey('mainScroll63'));
      await tester.drag(scroll, const Offset(0, -4000));
      await tester.pumpAndSettle();
      final nearby = tester.getRect(find.text('Mọi người hay đến').last);
      expect(nearby.bottom, lessThan(mascot.top), reason: 'nội dung cuối vẫn bị cụm nút che');
    });

    for (final width in [360.0, 400.0]) {
      testWidgets('chip ngày đang chọn nằm trọn vùng nhìn thấy khi đổi ngày ở ${width.toInt()}', (tester) async {
        _phone(tester, size: Size(width, 800));
        final state = AppState();
        final trip = _tripWithPlan(state);
        await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

        final last = find.byKey(const ValueKey('dayChip1'));
        await tester.ensureVisible(last);
        await tester.pumpAndSettle();
        await _tap(tester, last);
        await tester.pumpAndSettle();
        final chip = tester.getRect(last);
        expect(chip.left, greaterThanOrEqualTo(0));
        expect(chip.right, lessThanOrEqualTo(width));
      });
    }

    testWidgets('chip ngày đang chọn nằm trọn trong dải ngày, không bị cắt mép', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final rail = tester.getRect(find.byType(ListView).first);
      final chip = tester.getRect(find.byKey(const ValueKey('dayChip0')));
      expect(chip.left, greaterThanOrEqualTo(rail.left));
      expect(chip.right, lessThanOrEqualTo(rail.right));
    });

    testWidgets('vòng tròn clip kín ảnh và huy hiệu ✨ ở góc trên phải', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final oval = find.descendant(of: find.byKey(const ValueKey('assistantMascot63')), matching: find.byType(ClipOval));
      expect(oval, findsOneWidget);
      final ovalRect = tester.getRect(oval);
      final button = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
      expect(ovalRect.width, moreOrLessEquals(button.width, epsilon: 1));
      expect(ovalRect.height, moreOrLessEquals(button.height, epsilon: 1));

      final zoom = tester.widget<Transform>(find.byKey(const ValueKey('assistantZoom63')));
      final scale = zoom.transform.storage[0];
      expect(scale, inInclusiveRange(1.1, 1.25));
      expect(zoom.alignment, Alignment.topCenter);

      final badge = tester.getRect(find.byKey(const ValueKey('assistantBadge63')));
      expect(badge.center.dx, greaterThan(button.center.dx), reason: 'huy hiệu không ở bên phải');
      expect(badge.center.dy, lessThan(button.center.dy), reason: 'huy hiệu không ở phía trên');
      expect(badge.width, lessThanOrEqualTo(24));
      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    });

    testWidgets('bong bóng hiện lần đầu, tự ẩn sau 4 giây, không hiện lại', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pump();
      expect(find.byKey(const ValueKey('assistantHint63')), findsOneWidget);
      expect(find.text(L10n.assistantHint), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      expect(find.byKey(const ValueKey('assistantHint63')), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('assistantHint63')), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pump();
      expect(find.byKey(const ValueKey('assistantHint63')), findsNothing, reason: 'bong bóng hiện lại trong cùng phiên');
    });

    testWidgets('chạm bong bóng mở 28d và ẩn ngay', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('assistantHint63')));
      await tester.pumpAndSettle();
      expect(find.text(L10n.askHiTripFor(trip.title)), findsOneWidget);
      expect(find.byKey(const ValueKey('assistantHint63')), findsNothing);
    });

    testWidgets('cuộn danh sách ẩn bong bóng', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pump();
      expect(find.byKey(const ValueKey('assistantHint63')), findsOneWidget);

      await tester.drag(find.byKey(const ValueKey('mainScroll63')), const Offset(0, -80));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('assistantHint63')), findsNothing);
    });

    testWidgets('bỏ màn khi bong bóng đang chờ: timer huỷ, không setState sau dispose', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pump();
      expect(find.byKey(const ValueKey('assistantHint63')), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
      expect(tester.takeException(), isNull);
    });

    testWidgets('kéo nút sang trái: nút di chuyển, hít mép trái, không mở 28d', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pump();

      final before = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
      await tester.drag(find.byKey(const ValueKey('assistantFab63')), const Offset(-260, -120));
      await tester.pumpAndSettle();
      final after = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
      expect(after.center.dx, lessThan(before.center.dx - 100));
      expect(after.center.dy, lessThan(before.center.dy - 50));
      expect(after.left, closeTo(16, 1), reason: 'không hít mép trái');
      expect(find.text(L10n.askHiTripFor(trip.title)), findsNothing, reason: 'kéo lại mở 28d');
      expect(state.assistantButtonSpot, isNotNull);
    });

    testWidgets('chạm nhẹ nút trợ lý vẫn mở 28d', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('assistantFab63')));
      await tester.pumpAndSettle();
      expect(find.text(L10n.askHiTripFor(trip.title)), findsOneWidget);
    });

    testWidgets('vị trí đã kéo được nhớ cho chuyến khác và kẹp trong vùng an toàn', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pump();

      await tester.drag(find.byKey(const ValueKey('assistantFab63')), const Offset(-260, -300));
      await tester.pumpAndSettle();
      final dragged = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
      final saved = state.assistantButtonSpot!;

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pumpAndSettle();
      final reopened = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
      expect(reopened.center.dx, moreOrLessEquals(dragged.center.dx, epsilon: 1));
      expect(reopened.center.dy, moreOrLessEquals(dragged.center.dy, epsilon: 1));
      expect(saved.dx, inInclusiveRange(0, 1));
      expect(saved.dy, inInclusiveRange(0, 1));
    });

    testWidgets('kéo không đè nút + và không đè nút quay lại', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pump();

      await tester.drag(find.byKey(const ValueKey('assistantFab63')), const Offset(0, 400));
      await tester.pumpAndSettle();
      final mascot = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
      final fab = tester.getRect(find.byKey(const ValueKey('fab63')));
      expect(mascot.overlaps(fab), isFalse, reason: 'nút trợ lý đè nút +');

      await tester.drag(find.byKey(const ValueKey('assistantFab63')), const Offset(-400, -900));
      await tester.pumpAndSettle();
      final up = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
      final back = tester.getRect(find.byKey(const ValueKey('coverBack')));
      final menu = tester.getRect(find.byKey(const ValueKey('coverMenu')));
      expect(up.top, greaterThanOrEqualTo(menu.bottom - 1), reason: 'nút trợ lý chui vào thanh trên');
      expect(up.overlaps(back), isFalse);
      expect(up.left, greaterThanOrEqualTo(0));
    });

    for (final width in [360.0, 400.0]) {
      testWidgets('nút trợ lý và bong bóng không tràn ở ${width.toInt()} chữ 130%, bản tối', (tester) async {
        AppColors.apply(Brightness.dark);
        addTearDown(AppColors.reset);
        _phone(tester, size: Size(width, 800), scale: 1.3);
        final state = AppState();
        final trip = _tripWithPlan(state);
        await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state, dark: true));
        await tester.pump();

        final mascot = tester.getRect(find.byKey(const ValueKey('assistantFab63')));
        final hint = tester.getRect(find.byKey(const ValueKey('assistantHint63')));
        expect(mascot.right, lessThanOrEqualTo(width));
        expect(mascot.left, greaterThanOrEqualTo(0));
        expect(hint.left, greaterThanOrEqualTo(0));
        expect(hint.right, lessThanOrEqualTo(width));
        expect(hint.bottom, lessThanOrEqualTo(mascot.top));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('nút trợ lý: đọc pixel thật — không lộ nền trắng, hai tai nằm trong vòng tròn', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      final key = find.byKey(const ValueKey('assistantFace63'));
      expect(key, findsOneWidget);
      final boundary = tester.renderObject<RenderRepaintBoundary>(key);
      final image = (await tester.runAsync(() => boundary.toImage(pixelRatio: 1)))!;
      final data = (await tester.runAsync(() => image.toByteData(format: ui.ImageByteFormat.rawRgba)))!;
      final n = image.width;
      (int, int, int) rgb(int x, int y) {
        final i = (y * n + x) * 4;
        return (data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2));
      }

      final bg = AppColors.primaryContainer;
      final bgRgb = ((bg.r * 255).round(), (bg.g * 255).round(), (bg.b * 255).round());
      final center = (n - 1) / 2;
      var white = 0;
      var ink = 0;
      for (var y = 0; y < n; y++) {
        for (var x = 0; x < n; x++) {
          final inside = (x - center) * (x - center) + (y - center) * (y - center) <= center * center;
          if (!inside) continue;
          final c = rgb(x, y);
          if (c == (255, 255, 255)) white++;
          if (c != bgRgb) ink++;
        }
      }
      expect(white, 0, reason: 'lộ nền trắng trong vòng tròn');
      expect(ink, greaterThan(n * n ~/ 2), reason: 'ảnh không phủ kín vòng tròn');

      int earInk(int x, int y) {
        final c = rgb(x, y);
        return c != bgRgb && c != (255, 255, 255) ? 1 : 0;
      }

      final earY = (n * 0.42).round();
      expect(earInk(2, earY), 1, reason: 'tai trái bị cắt');
      expect(earInk(n - 3, earY), 1, reason: 'tai phải bị cắt');
      final topC = rgb(n ~/ 2, 2);
      expect(topC != bgRgb && topC != (255, 255, 255), isTrue, reason: 'đỉnh nón sát mép vòng tròn');
    });
  });
}

class _Opener extends StatelessWidget {
  const _Opener({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: AppButton(
            label: 'Mở',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => child)),
          ),
        ),
      );
}
