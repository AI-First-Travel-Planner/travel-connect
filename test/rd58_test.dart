import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mock_data.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/rd63/rd63_widgets.dart';
import 'package:travel_connect/features/itinerary/presentation/rd58/rd58_data.dart';
import 'package:travel_connect/features/itinerary_options/data/mock_planner.dart';

DateTime _fixedStart() => DateTime(2027, 4, 12);

Widget _host(Widget child, {required AppState state, bool dark = false}) => AppScope(
      state: state,
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: child,
      ),
    );

Trip _tripWithPlan(AppState state) {
  final start = _fixedStart();
  final draft = TripDraft(
    destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
    start: start,
    end: start.add(const Duration(days: 2)),
    people: 2,
  );
  final trip = state.addTrip(draft);
  state.savePlan(trip, MockPlanner.plan(draft).first);
  return trip;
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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openLegDetail(WidgetTester tester, Widget screen, AppState state) async {
  await tester.pumpWidget(_host(screen, state: state));
  await _tap(tester, find.byIcon(Icons.directions_walk).first);
  await _tap(tester, find.byKey(const ValueKey('rd63SeeLeg')));
}

Future<void> _openAddMove(WidgetTester tester, Widget screen, AppState state) async {
  await tester.pumpWidget(_host(screen, state: state));
  await _tap(tester, find.byKey(const ValueKey('fab63')));
  await _tap(tester, find.text(L10n.travelTime));
}

void main() {
  group('RD-58 dữ liệu', () {
    test('nhóm điểm theo ngày, bến xe nhà ga sân bay và các ngày khác', () {
      final state = AppState();
      final trip = _tripWithPlan(state);
      final groups = Rd58Data.groups(
        city: 'Hội An',
        dayIndex: 0,
        days: trip.days,
        other: '',
        query: '',
      );
      expect(groups.map((g) => g.$1), contains(L10n.hubPlacesTitle));
      expect(groups.map((g) => g.$1), contains(L10n.otherDays));
      expect(groups.first.$2, contains(trip.days.first.stops.first.name));
      expect(
        groups
            .firstWhere((g) => g.$1 == L10n.hubPlacesTitle)
            .$2
            .any((n) => n.startsWith('Sân bay')),
        isTrue,
      );
    });

    test('tìm kiếm không dấu và loại trừ điểm đầu kia', () {
      final state = AppState();
      final trip = _tripWithPlan(state);
      final first = trip.days.first.stops.first.name;
      final groups = Rd58Data.groups(
        city: 'Hội An',
        dayIndex: 0,
        days: trip.days,
        other: first,
        query: formatBare(first),
      );
      expect(groups.expand((g) => g.$2), isNot(contains(first)));
    });
  });

  group('RD-58 artboard', () {
    testWidgets('chặng: hiện giờ xong, giờ bắt đầu, thông số và đổi phương tiện', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await _openLegDetail(tester, ItineraryScreen(trip: trip), state);

      final from = trip.days.first.stops.first;
      final to = trip.days.first.stops[1];
      expect(find.text(from.name), findsWidgets);
      expect(find.text(to.name), findsWidgets);
      expect(find.text('${L10n.doneAt} ${clock(from.time + from.length)}'), findsOneWidget);
      expect(find.text('${L10n.startTime}: ${clock(to.time)}'), findsOneWidget);
      expect(find.text(L10n.inCity), findsOneWidget);
      expect(find.text(L10n.goFar), findsOneWidget);
      expect(find.byKey(const ValueKey('rd58PlanDeparture')), findsOneWidget);
      expect(find.text(L10n.directions), findsOneWidget);

      await _tap(tester, find.byKey(ValueKey('rd58Vehicle${LegMode.taxi.index}')));
      expect(from.leg, LegMode.taxi);
    });

    testWidgets('chặng: hiện cảnh báo trễ khi tới muộn hơn giờ bắt đầu', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      final from = trip.days.first.stops.first;
      final to = trip.days.first.stops[1];
      from.leg = LegMode.walk;
      to.time = from.time + from.length + 5;
      await _openLegDetail(tester, ItineraryScreen(trip: trip), state);
      expect(find.byType(Rd63WarningBox), findsWidgets);
    });

    testWidgets('b: thêm di chuyển từ FAB, mở đầy đủ các trường', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await _openAddMove(tester, ItineraryScreen(trip: trip), state);

      expect(find.text(L10n.addMove), findsOneWidget);
      expect(find.text(L10n.fromPlace), findsOneWidget);
      expect(find.text(L10n.toPlace), findsOneWidget);
      expect(find.text(L10n.chooseOrigin), findsOneWidget);
      expect(find.text(L10n.transport), findsOneWidget);
      expect(find.byKey(const ValueKey('rd58Departure')), findsOneWidget);
      expect(find.byKey(const ValueKey('rd58Arrival')), findsOneWidget);
      expect(find.byKey(const ValueKey('rd58Note')), findsOneWidget);
      expect(find.byKey(const ValueKey('rd58SaveMove')), findsOneWidget);
      expect(
        tester.widget<AppButton>(find.byKey(const ValueKey('rd58SaveMove'))).onPressed,
        isNull,
      );
    });

    testWidgets('c: chọn điểm xuất phát theo nhóm và gõ tên riêng', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await _openAddMove(tester, ItineraryScreen(trip: trip), state);
      await _tap(tester, find.byKey(const ValueKey('rd58From')));

      expect(find.text(L10n.choosePlaceTitle(true)), findsOneWidget);
      expect(find.byKey(const ValueKey('rd58PlaceQuery')), findsOneWidget);
      expect(find.text(L10n.hubPlacesTitle), findsOneWidget);
      expect(find.text(L10n.otherDays), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('rd58PlaceQuery')), 'Nhà riêng của Minh Anh');
      await tester.pumpAndSettle();
      await _tap(tester, find.byKey(const ValueKey('rd58CustomPlace')));
      expect(find.text('Nhà riêng của Minh Anh'), findsWidgets);
    });

    testWidgets('d: điền sẵn điểm, phương tiện máy bay và giờ; lưu vào lịch', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await _openAddMove(tester, ItineraryScreen(trip: trip), state);
      await _tap(tester, find.byKey(const ValueKey('rd58From')));
      await _tap(tester, find.byKey(const ValueKey('rd58Place-Ga Đà Nẵng')));
      await _tap(tester, find.byKey(const ValueKey('rd58To')));
      await _tap(tester, find.byKey(const ValueKey('rd58Place-Nhà vườn An Nhiên')));
      await tester.pumpAndSettle();
      final chip = find.byKey(ValueKey('rd58Mode${LegMode.plane.index}'));
      await _tap(tester, chip);
      await tester.pumpAndSettle();
      await entry(tester, const ValueKey('rd58Note'), 'Chuyến bay sáng');

      await _tap(tester, find.byKey(const ValueKey('rd58SaveMove')));
      expect(trip.days.first.moves.length, 1);
      final move = trip.days.first.moves.single;
      expect(move.from, 'Ga Đà Nẵng');
      expect(move.to, 'Nhà vườn An Nhiên');
      expect(move.mode, LegMode.plane);
      expect(move.note, 'Chuyến bay sáng');
      expect(find.byKey(ValueKey('rd58Move${move.id}')), findsOneWidget);
    });

    testWidgets('e: chọn giờ tới và ngày tới qua bánh xe', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await _openAddMove(tester, ItineraryScreen(trip: trip), state);
      await _tap(tester, find.byKey(const ValueKey('rd58From')));
      await _tap(tester, find.byKey(const ValueKey('rd58Place-Ga Đà Nẵng')));
      await _tap(tester, find.byKey(const ValueKey('rd58To')));
      await _tap(tester, find.byKey(const ValueKey('rd58Place-Nhà vườn An Nhiên')));
      await _tap(tester, find.byKey(const ValueKey('rd58Arrival')));
      expect(find.text(L10n.arriveAt), findsOneWidget);
      expect(find.byKey(const ValueKey('rd58Day1')), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('rd58Day1')));
      await _tap(tester, find.byKey(const ValueKey('rd58TimeConfirm')));
      expect(find.text(' 2'), findsWidgets);
    });

    testWidgets('f: chuyến đi lại nằm trong lịch, sửa và xoá có hoàn tác', (tester) async {
      _phone(tester);
      final state = AppState();
      final trip = _tripWithPlan(state);
      await _openAddMove(tester, ItineraryScreen(trip: trip), state);
      await _tap(tester, find.byKey(const ValueKey('rd58From')));
      await _tap(tester, find.byKey(const ValueKey('rd58Place-Ga Đà Nẵng')));
      await _tap(tester, find.byKey(const ValueKey('rd58To')));
      await _tap(tester, find.byKey(const ValueKey('rd58Place-Nhà vườn An Nhiên')));
      await _tap(tester, find.byKey(const ValueKey('rd58SaveMove')));
      final move = trip.days.first.moves.single;
      expect(find.byKey(ValueKey('rd58Move${move.id}')), findsOneWidget);
      expect(find.text('${ItineraryMockData.legLabel(move.mode)} · ${L10n.arriveAt} ${clock(move.arrival % 1440)}'), findsOneWidget);

      await _tap(tester, find.byKey(ValueKey('rd58Move${move.id}')));
      expect(find.text(L10n.editMove), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel(L10n.deleteMove));
      expect(trip.days.first.moves, isEmpty);
      await _tap(tester, find.text(L10n.undo));
      expect(trip.days.first.moves.length, 1);
    });
  });

  group('RD-58 bố cục', () {
    for (final size in const [
      Size(360, 640),
      Size(393, 852),
      Size(400, 650),
      Size(430, 932),
    ]) {
      for (final dark in [false, true]) {
        testWidgets('chặng ${size.width}x${size.height}, tối=$dark, chữ 130%: không tràn, nút ≥48dp', (tester) async {
          _phone(tester, size: size, scale: 1.3);
          if (dark) {
            AppColors.apply(Brightness.dark);
            addTearDown(AppColors.reset);
          }
          final state = AppState();
          final trip = _tripWithPlan(state);
          await _openLegDetail(tester, ItineraryScreen(trip: trip), state);
          expect(tester.takeException(), isNull);
          final row = tester.getRect(find.byKey(ValueKey('rd58Vehicle${LegMode.motorbike.index}')));
          expect(row.height, greaterThanOrEqualTo(AppSize.touchMin));
          final plan = tester.getRect(find.byKey(const ValueKey('rd58PlanDeparture')));
          expect(plan.height, greaterThanOrEqualTo(AppSize.touchMin));
        });

        testWidgets('thêm di chuyển ${size.width}x${size.height}, tối=$dark, chữ 130%: không tràn, nút ≥48dp', (tester) async {
          _phone(tester, size: size, scale: 1.3);
          if (dark) {
            AppColors.apply(Brightness.dark);
            addTearDown(AppColors.reset);
          }
          final state = AppState();
          final trip = _tripWithPlan(state);
          await _openAddMove(tester, ItineraryScreen(trip: trip), state);
          expect(tester.takeException(), isNull);
          final from = tester.getRect(find.byKey(const ValueKey('rd58From')));
          expect(from.height, greaterThanOrEqualTo(AppSize.touchMin));
          final chip = tester.getRect(find.byKey(ValueKey('rd58Mode${LegMode.motorbike.index}')));
          expect(chip.height, greaterThanOrEqualTo(AppSize.touchMin));
        });
      }
    }
  });
}

Future<void> entry(WidgetTester tester, Key key, String text) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(key), text);
  await tester.pumpAndSettle();
}
