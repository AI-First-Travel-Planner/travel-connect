import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/time_wheel.dart';
import 'package:travel_connect/features/expenses/presentation/rd22/rd22_expense_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/stop_detail_screen.dart';
import 'package:travel_connect/features/itinerary_options/data/mock_planner.dart';

DateTime _soon() {
  final d = DateTime.now().add(const Duration(days: 7));
  return DateTime(d.year, d.month, d.day);
}

Trip _trip(AppState state, {int days = 2}) {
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

Widget _host(Widget child, {required AppState state, bool dark = false}) => AppScope(
      state: state,
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: child,
      ),
    );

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

Widget _detail(Trip trip, {bool preview = false, int dayIndex = 0, int? stopId}) =>
    StopDetailScreen(
      trip: trip,
      dayIndex: dayIndex,
      stopId: stopId ?? trip.days[dayIndex].stops.first.id,
      preview: preview,
    );

void main() {
  testWidgets('RD-57a mở đúng hoạt động từ RD-63, đúng dữ liệu và quay lại giữ ngày', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[1];

    await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
    await tester.pumpAndSettle();

    await _tap(tester, find.text(stop.name).first);
    expect(find.byType(StopDetailScreen), findsOneWidget);
    expect(find.text(stop.name), findsWidgets);
    expect(find.text(clock(stop.time)), findsWidgets);
    expect(find.byKey(const ValueKey('rd57PlaceCard')), findsOneWidget);
    expect(find.byKey(const ValueKey('rd57AddBackup')), findsOneWidget);
    expect(find.byKey(const ValueKey('rd57Pin')), findsOneWidget);
    expect(find.byKey(const ValueKey('rd57Budget'), skipOffstage: false), findsOneWidget);

    await _tap(tester, find.bySemanticsLabel(L10n.back).first);
    expect(find.byType(StopDetailScreen), findsNothing);
    expect(find.byType(ItineraryScreen), findsOneWidget);
  });

  testWidgets('RD-57b cảnh báo trùng giờ và nút Đổi sang thời gian rảnh', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final day = trip.days[0].stops;
    day[1].time = day[0].time + 30;

    await tester.pumpWidget(_host(_detail(trip, stopId: day[1].id), state: state));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('rd57Warning')), findsOneWidget);
    final suggest = find.byKey(const ValueKey('rd57SuggestTime'));
    expect(suggest, findsOneWidget);
    final before = day[1].time;
    await _tap(tester, suggest);
    expect(day[1].time, isNot(before));
    expect(state.trips.single.days[0].stops[1].time, day[1].time);
  });

  testWidgets('RD-57c đầy đủ dự phòng, ngân sách, ghi chú, chi tiêu', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[1];
    stop.note = 'Ăn trưa, gọi thêm chả bắp.';
    stop.backups = ['Cơm gà Bà Lan'];
    stop.budget = 150000;
    stop.memos = ['Quán đông lúc 12 giờ, nên tới sớm'];
    stop.expenses = [TripExpense(amount: 120000, note: 'Hai tô cao lầu', dayIndex: 0)];

    await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state));
    await tester.pumpAndSettle();
    final scrollable = find.descendant(
      of: find.byKey(const ValueKey('rd57Scroll')),
      matching: find.byType(Scrollable).first,
    );
    await tester.drag(scrollable, const Offset(0, -4000));
    await tester.pumpAndSettle();
    expect(find.text('Ăn trưa, gọi thêm chả bắp.'), findsOneWidget);
    expect(find.byKey(const ValueKey('rd57Budget')), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is Text && w.textSpan?.toPlainText().contains(money(150000)) == true),
      findsOneWidget,
    );
    expect(find.text(money(120000)), findsOneWidget);
    expect(find.text(L10n.editBudget), findsOneWidget);
    expect(find.byKey(const ValueKey('rd57Expense0')), findsOneWidget);
  });

  testWidgets('RD-57d chọn giờ bắt đầu cập nhật đúng hoạt động', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[1];

    await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('rd57TimeChip')));
    expect(find.byType(TimeWheelSheet), findsOneWidget);

    await _tap(tester, find.text(L10n.done));
    expect(state.trips.single.days[0].stops.any((s) => s.id == stop.id), isTrue);
  });

  testWidgets('RD-57e chuyển sang ngày khác không đổi ngày còn lại', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state, days: 3);
    final stop = trip.days[0].stops[1];
    final otherCount = trip.days[1].stops.length;
    final firstId = trip.days[0].stops[0].id;

    await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('rd57DayChip')));
    expect(find.text(L10n.moveToOtherDay), findsOneWidget);
    await _tap(tester, find.text('${L10n.dayN} 2').first);

    expect(trip.days[1].stops.any((s) => s.id == stop.id), isTrue);
    expect(trip.days[0].stops.any((s) => s.id == stop.id), isFalse);
    expect(trip.days[0].stops.any((s) => s.id == firstId), isTrue);
    expect(trip.days[1].stops.length, otherCount + 1);
  });

  testWidgets('RD-57f thêm dự phòng bằng sheet', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[1];

    await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('rd57AddBackup')));
    expect(find.text(L10n.addBackup), findsWidgets);
    final rows = find.textContaining('Cách', skipOffstage: false);
    if (rows.evaluate().isEmpty) {
      expect(find.text(L10n.noBackupNearby), findsOneWidget);
    } else {
      await _tap(tester, rows.first);
      expect(stop.backups, isNotEmpty);
    }
  });

  testWidgets('RD-57g menu tuỳ chọn: đưa lên trước, đưa vào dự phòng', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[1];
    final first = trip.days[0].stops[0];

    await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state));
    await tester.pumpAndSettle();
    await _tap(tester, find.bySemanticsLabel(L10n.activityOptions).first);
    expect(find.text(L10n.moveUp), findsOneWidget);
    expect(find.text(L10n.moveToSpare), findsOneWidget);
    await _tap(tester, find.text(L10n.moveUp));
    expect(trip.days[0].stops.first.id, stop.id);
    expect(trip.days[0].stops.any((s) => s.id == first.id), isTrue);
  });

  testWidgets('RD-57h thêm chi tiêu cập nhật tổng đã chi', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[1];

    await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('rd57ToolExpense')));
    expect(find.byType(Rd22ExpenseScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), '45000');
    await tester.enterText(find.byType(TextField).at(1), 'Nước mía');
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(AppButton, L10n.rd22AddExpenseAction));

    expect(stop.expenses.length, 1);
    expect(stop.expenses.first.amount, 45000);
    expect(stop.expenses.first.note, 'Nước mía');
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('rd57Expense0')),
      300,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('rd57Scroll')),
        matching: find.byType(Scrollable).first,
      ),
    );
    expect(find.byKey(const ValueKey('rd57Expense0')), findsOneWidget);
  });

  testWidgets('RD-57i thiếu giờ mở cửa hiện cảnh báo, không gợi ý giờ', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[2];
    stop.openHours = null;

    await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state));
    await tester.pumpAndSettle();

    expect(find.text(L10n.noOpenHours), findsWidgets);
    expect(find.byKey(const ValueKey('rd57SuggestTime')), findsNothing);
  });

  testWidgets('RD-57 lưu và huỷ ghi chú, bật cố định, chỉnh độ dài', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[1];

    await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state));
    await tester.pumpAndSettle();

    await _tap(tester, find.byKey(const ValueKey('rd57ToolMemo')));
    await tester.enterText(find.byKey(const ValueKey('rd57FormText')), 'Nhớ mang vé');
    await _tap(tester, find.byKey(const ValueKey('rd57FormSubmit')));
    expect(stop.memos, contains('Nhớ mang vé'));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('rd57Pin')),
      300,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('rd57Scroll')),
        matching: find.byType(Scrollable).first,
      ),
    );
    await _tap(tester, find.byKey(const ValueKey('rd57Pin')));
    expect(stop.pinned, isTrue);

    final oldLength = stop.length;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('rd57LengthChip')),
      -300,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('rd57Scroll')),
        matching: find.byType(Scrollable).first,
      ),
    );
    await _tap(tester, find.byKey(const ValueKey('rd57LengthChip')));
    await _tap(tester, find.byKey(const ValueKey('rd57Length90')));
    expect(stop.length, 90);
    expect(stop.length, isNot(oldLength));
  });

  testWidgets('RD-57 phương án xem trước không đổi lịch trình chính', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[1];
    final originalName = stop.name;
    final originalTime = stop.time;

    await tester.pumpWidget(_host(_detail(trip, preview: true, stopId: stop.id), state: state));
    await tester.pumpAndSettle();

    await _tap(tester, find.byKey(const ValueKey('rd57Pin')));
    expect(stop.pinned, isFalse);
    expect(stop.name, originalName);
    expect(stop.time, originalTime);
  });

  testWidgets('RD-57 responsive 360x640, 400x650, 430x932, text 130%, sáng/tối', (tester) async {
    for (final size in const [Size(360, 640), Size(400, 650), Size(430, 932)]) {
      for (final dark in [false, true]) {
        _phone(tester, size: size, scale: 1.3);
        final state = AppState();
        final trip = _trip(state);
        final stop = trip.days[0].stops[1];
        stop
          ..name = 'Nhà hàng và quán cà phê có tên rất dài ở phố cổ Hội An'
          ..address = 'Số 123 đường Trần Phú, phường Minh An, thành phố Hội An, tỉnh Quảng Nam'
          ..backups = ['Cơm gà Bà Lan']
          ..memos = ['Ghi chú dài để kiểm tra không bị tràn dòng khi phóng chữ'];
        await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state, dark: dark));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.drag(find.byKey(const ValueKey('rd57Scroll')), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('RD-57 dữ liệu thiếu không tạo exception', (tester) async {
    _phone(tester);
    final state = AppState();
    final trip = _trip(state);
    final stop = trip.days[0].stops[1];
    stop
      ..name = 'Địa điểm chưa rõ'
      ..address = ''
      ..openHours = null
      ..entryFee = null
      ..budget = null;

    await tester.pumpWidget(_host(_detail(trip, stopId: stop.id), state: state));
    await tester.pumpAndSettle();
    expect(find.text(L10n.notDetermined), findsNothing);
    expect(find.text(L10n.ratingUnknown), findsOneWidget);
    expect(find.text(L10n.noOpenHours), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
