import 'package:flutter/material.dart';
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
