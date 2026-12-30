// Widget test luồng tạo chuyến đi (RD-01, RD-31): Trang chủ, Thông tin chuyến,
// chọn điểm đến, thứ tự điểm đến, ngày đi, ngân sách, số người và sở thích.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/app_bottom_nav.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/models/travel_profile.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/initials_avatar.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/profile/presentation/widgets/me_avatar.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/features/community/presentation/rd09_feed_screen.dart';
import 'package:travel_connect/features/community/presentation/rd50/rd50_camera_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

/// Khung hình điện thoại để trang và tấm trượt đủ chỗ (tránh tràn bố cục ở cỡ mặc định).
void _test(String description, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(2400, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Widget _host(Widget child, {AppState? state}) => _hostWith(child, state ?? AppState());

Widget _hostWith(Widget child, AppState state, {bool dark = false}) => AppScope(
      state: state,
      child: MaterialApp(theme: dark ? AppTheme.dark() : AppTheme.light(), home: child),
    );

/// Chạy ở đúng một cỡ khung để bắt tràn bố cục ở màn nhỏ.
void _testAt(String description, Size size, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (tester) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = size * 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

AppButton _button(WidgetTester tester, String label) =>
    tester.widget<AppButton>(find.widgetWithText(AppButton, label).first);

FilledButton _planButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.homePlan).first);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().length == 1) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

Future<void> _startFromInfo(WidgetTester tester) async {
  await _tapNoSettle(tester, find.widgetWithText(AppButton, L10n.homePlan));
  expect(find.byType(PlanningScreen), findsOneWidget);
}

Future<void> _startFromHome(WidgetTester tester) async {
  await _tapNoSettle(tester, find.widgetWithText(FilledButton, L10n.homePlan));
  expect(find.byType(TripInfoScreen), findsOneWidget);
  await _startFromInfo(tester);
}

/// Bấm rồi chỉ chờ khung hình chuyển màn, không chờ hoạt ảnh lặp (quả địa cầu quay).
Future<void> _tapNoSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, warnIfMissed: false);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Tìm trong tấm trượt dưới cùng, tránh trùng với chữ trên màn phía sau.
Finder _inSheet(Finder matching) =>
    find.descendant(of: find.byType(BottomSheet), matching: matching);

/// Mở màn chọn điểm đến, chọn lần lượt [names] rồi bấm Xong.
Future<void> _pickDestinations(WidgetTester tester, List<String> names) async {
  await _tap(tester, find.byIcon(Icons.add).first);
  expect(find.text(L10n.whereTitle), findsOneWidget);
  for (final name in names) {
    await tester.enterText(find.byType(TextField).first, name);
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(ListTile, name).first);
  }
  // Nút xác nhận đổi nhãn theo số nơi đã chọn ("Xong" hoặc "Chọn N nơi").
  await _tap(tester, find.byType(AppButton).last);
}

Future<void> _setBudget(WidgetTester tester, String amount) async {
  await _tap(tester, find.text(L10n.budgetWholeTrip));
  await tester.enterText(find.byType(TextField).last, amount);
  await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
}

Finder _dayOf(DateTime d) => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byWidgetPredicate((w) => w is Semantics && (w.properties.label ?? '') == 'Ngày ${d.day} tháng ${d.month} năm ${d.year}'),
    );

Future<void> _tapDay(WidgetTester tester, DateTime d) async {
  final month = find.descendant(of: find.byType(BottomSheet), matching: find.text('Tháng ${d.month}, ${d.year}'));
  while (month.evaluate().isEmpty) {
    await tester.tap(_inSheet(find.byIcon(Icons.chevron_right)).first);
    await tester.pumpAndSettle();
  }
  await tester.tap(_dayOf(d));
  await tester.pumpAndSettle();
}

Future<void> _setDates(WidgetTester tester, int from, int to) async {
  await _tap(tester, find.text(L10n.chooseDates));
  final now = DateTime.now();
  await _tapDay(tester, now.add(Duration(days: from)));
  await _tapDay(tester, now.add(Duration(days: to)));
  await _tap(tester, find.widgetWithText(AppButton, L10n.dateChooseDays(to - from + 1)));
}

/// Mở [child] bằng một nút, để kiểm tra được cả luồng quay lại.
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

void main() {
  group('Thông tin chuyến (RD-31)', () {
    _test('chuyến mới: chưa chọn gì thì nút lên lịch tắt, có nút lưu sau', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));

      expect(find.text(L10n.infoNewTrip), findsOneWidget);
      expect(_button(tester, L10n.homePlan).onPressed, isNull);
      expect(_button(tester, L10n.saveForLater).onPressed, isNull);
      expect(find.text(L10n.chooseDestination), findsOneWidget);
      expect(find.text(L10n.optional), findsOneWidget);
    });

    _test('chọn điểm đến, ngân sách rồi nút lên lịch bật', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));

      await _pickDestinations(tester, ['Huế']);
      expect(find.text(L10n.whereTitle), findsNothing);
      expect(find.text('Huế'), findsWidgets);

      await _setBudget(tester, '1500000');
      expect(find.text('1.500.000 ₫'), findsOneWidget);

      expect(_button(tester, L10n.homePlan).onPressed, isNotNull);
      expect(_button(tester, L10n.saveForLater).onPressed, isNotNull);
    });

    _test('chip ngân sách nhanh điền số tiền', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _tap(tester, find.text(L10n.budgetWholeTrip));
      await _tap(tester, _inSheet(find.text('3 triệu')));
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      expect(find.text('3.000.000 ₫'), findsOneWidget);
    });

    _test('số người: mặc định 2, tăng tới 3 rồi lưu', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _tap(tester, find.text(L10n.people));
      expect(_inSheet(find.text('2')), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.add_circle_outline));
      expect(_inSheet(find.text('3')), findsOneWidget);
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      expect(find.text('3 người'), findsOneWidget);
    });

    _test('sở thích: chọn hai mục, hiện tóm tắt, bỏ chọn được', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _tap(tester, find.text(L10n.interests));
      await _tap(tester, _inSheet(find.text('Ẩm thực')));
      await _tap(tester, _inSheet(find.text('Biển')));
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      expect(find.text('Ẩm thực, Biển'), findsOneWidget);

      await _tap(tester, find.text(L10n.interests));
      await _tap(tester, _inSheet(find.text('Ẩm thực')));
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      expect(find.text('Biển'), findsWidgets);
    });

    _test('phương tiện: chọn 3 mục chỉ hiện 2 đầu', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _tap(tester, find.text(L10n.transport));
      await _tap(tester, _inSheet(find.text('Máy bay')));
      await _tap(tester, _inSheet(find.text('Đi bộ')));
      await _tap(tester, _inSheet(find.text('Taxi, xe công nghệ')));
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      expect(find.text('Máy bay, Đi bộ'), findsOneWidget);
    });

    _test('phương tiện: hai nhóm riêng, Ô tô cá nhân chọn cả hai mà tóm tắt chỉ một lần', (tester) async {
      final state = AppState();
      await tester.pumpWidget(_host(const TripInfoScreen(), state: state));
      await _tap(tester, find.text(L10n.transport));

      expect(_inSheet(find.text(TravelOptions.moveFarTitle)), findsOneWidget);
      expect(_inSheet(find.text(TravelOptions.moveNearTitle)), findsOneWidget);
      // Ô tô cá nhân có ở cả hai nhóm như thiết kế, mỗi nhóm một nút riêng.
      expect(_inSheet(find.text('Ô tô cá nhân')), findsNWidgets(2));

      await _tap(tester, _inSheet(find.text('Ô tô cá nhân')).first);
      await _tap(tester, _inSheet(find.text('Ô tô cá nhân')).last);
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      // Tóm tắt gộp theo tên nên chỉ kể một lần.
      expect(find.text('Ô tô cá nhân'), findsOneWidget);

      // Mở lại: cả hai nút vẫn đang chọn.
      await _tap(tester, find.text(L10n.transport));
      final chips = tester.widgetList<AppChip>(
        _inSheet(find.widgetWithText(AppChip, 'Ô tô cá nhân')),
      );
      expect(chips.where((c) => c.selected), hasLength(2));

      // Bỏ nhóm gần, chỉ còn nhóm xa.
      await _tap(tester, _inSheet(find.text('Ô tô cá nhân')).last);
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      expect(find.text('Ô tô cá nhân'), findsOneWidget);
    });

    _test('chọn ngày: đặt ngày đi và về, hiện số ngày', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _setDates(tester, 1, 3);
      expect(find.text('3 ngày'), findsOneWidget);
    });

    _test('quá 14 ngày bị nhắc', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _tap(tester, find.text(L10n.chooseDates));
      final now = DateTime.now();
      await _tapDay(tester, now);
      await _tapDay(tester, now.add(const Duration(days: 15)));
      expect(_inSheet(find.text(L10n.max14Days)), findsOneWidget);
      expect(_inSheet(find.widgetWithText(AppButton, L10n.chooseDates)), findsOneWidget);
    });

    _test('nhiều điểm đến hơn số ngày: hiện cảnh báo và tắt nút', (tester) async {
      final trip = Trip(
        id: 1,
        destinations: const [
          Destination(name: 'Huế', province: 'Huế'),
          Destination(name: 'Hà Nội', province: 'Hà Nội'),
        ],
        start: DateTime(2026, 12, 10),
        end: DateTime(2026, 12, 10),
        budget: 1000000,
      );
      await tester.pumpWidget(_host(TripInfoScreen(existingTrip: trip)));

      expect(find.textContaining(L10n.tooManyDestinations), findsOneWidget);
      expect(_button(tester, L10n.homePlan).onPressed, isNull);
    });

    _test('thứ tự điểm đến: đổi thứ tự tay rồi dùng', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _pickDestinations(tester, ['Huế', 'Hà Nội']);

      await _tap(tester, find.text(L10n.destinationOrder));
      expect(find.byType(DestinationOrderScreen), findsOneWidget);

      await _tap(tester, find.byIcon(Icons.keyboard_arrow_down).first);
      // Đã đổi thứ tự so với ban đầu nên nút "Dùng" bật.
      expect(_button(tester, L10n.orderUse).onPressed, isNotNull);
      await _tap(tester, find.widgetWithText(AppButton, L10n.orderUse));
      expect(find.byType(DestinationOrderScreen), findsNothing);
    });

    _test('thứ tự điểm đến: xem đề xuất AI', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _pickDestinations(tester, ['Hà Nội', 'Đà Lạt']);

      await _tap(tester, find.text(L10n.destinationOrder));
      await _tap(tester, find.text(L10n.orderAi));
      expect(find.text(L10n.orderEstimate), findsOneWidget);
    });

    _test('nút lên lịch: không hỏi số người, vào thẳng màn chờ', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _pickDestinations(tester, ['Huế']);
      await _setBudget(tester, '2000000');

      await _tapNoSettle(tester, find.widgetWithText(AppButton, L10n.homePlan));
      expect(find.byType(PlanningScreen), findsOneWidget);
      expect(find.text(L10n.planning), findsWidgets);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    _test('lưu, lên lịch sau: báo đã lưu và quay lại', (tester) async {
      final state = AppState();
      await tester.pumpWidget(_host(_opener(const TripInfoScreen()), state: state));
      await _tap(tester, find.text('Mở'));
      await _pickDestinations(tester, ['Huế']);
      await _setBudget(tester, '2000000');

      await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
      expect(find.text('Mở'), findsOneWidget);
      expect(state.trips, hasLength(1));
      expect(state.trips.single.budget, 2000000);
    });

    _test('chuyến đã có: nạp lại thông tin, lưu thay đổi, mở lịch trình', (tester) async {
      final trip = Trip(
        id: 9,
        destinations: const [Destination(name: 'Huế', province: 'Huế')],
        start: DateTime(2026, 12, 10),
        end: DateTime(2026, 12, 12),
        budget: 3000000,
        people: 2,
      );
      final state = AppState()..trips.add(trip);
      await tester.pumpWidget(_host(_opener(TripInfoScreen(existingTrip: trip)), state: state));
      await _tap(tester, find.text('Mở'));

      expect(find.text(L10n.infoTripInfo), findsOneWidget);
      expect(find.text('3.000.000 ₫'), findsOneWidget);
      expect(find.text('2 người'), findsOneWidget);
      expect(find.text(L10n.saveForLater), findsNothing);
      expect(_button(tester, L10n.saveChanges).onPressed, isNull);

      await _setBudget(tester, '4000000');
      expect(_button(tester, L10n.saveChanges).onPressed, isNotNull);
      await _tap(tester, find.widgetWithText(AppButton, L10n.saveChanges));
      expect(find.text('Mở'), findsOneWidget);
      expect(state.trips.single.budget, 4000000);

      await _tap(tester, find.text('Mở'));
      await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
      expect(find.text(L10n.tripIdle), findsOneWidget);
    });
  });

  group('Chọn điểm đến (WhereScreen)', () {
    _test('tìm không thấy: hiện gợi ý', (tester) async {
      await tester.pumpWidget(_host(const WhereScreen(initial: [])));
      expect(find.text(L10n.whereRule), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'không có nơi này');
      await tester.pumpAndSettle();
      expect(find.text(L10n.noPlace), findsOneWidget);
      expect(find.text(L10n.noPlaceHint), findsOneWidget);
    });

    _test('đã chọn 5 nơi thì chọn thêm báo tối đa', (tester) async {
      await tester.pumpWidget(_host(const WhereScreen(initial: [
        Destination(name: 'Huế', province: 'Huế'),
        Destination(name: 'Hà Nội', province: 'Hà Nội'),
        Destination(name: 'Đà Lạt', province: 'Lâm Đồng'),
        Destination(name: 'Nha Trang', province: 'Khánh Hoà'),
        Destination(name: 'Hội An', province: 'Đà Nẵng'),
      ])));
      await _tap(tester, find.widgetWithText(ListTile, 'Vũng Tàu').first);
      expect(find.text(L10n.maxDestinations), findsOneWidget);
    });

    _test('chọn có sẵn: chip đánh số, bỏ chip, Xong trả danh sách', (tester) async {
      List<Destination>? result;
      await tester.pumpWidget(_host(Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: AppButton(
              label: 'Mở',
              onPressed: () async {
                result = await Navigator.of(context).push<List<Destination>>(
                  MaterialPageRoute(builder: (_) => const WhereScreen(initial: [])),
                );
              },
            ),
          ),
        ),
      )));
      await _tap(tester, find.text('Mở'));

      expect(_button(tester, L10n.done).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Đà Nẵng');
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(ListTile, 'Đà Nẵng').first);
      await _tap(tester, find.widgetWithText(ListTile, 'Hội An').first);
      expect(find.descendant(of: find.byType(AppChip), matching: find.text('1')), findsOneWidget);
      expect(find.descendant(of: find.byType(AppChip), matching: find.text('2')), findsOneWidget);

      // Bỏ chip đầu (Đà Nẵng), còn Hội An.
      await _tap(tester, find.widgetWithText(AppChip, 'Đà Nẵng'));
      expect(find.byType(AppChip), findsOneWidget);

      await _tap(tester, find.widgetWithText(AppButton, L10n.done));
      expect(result?.map((d) => d.name).toList(), ['Hội An']);
    });
  });

  group('Thứ tự điểm đến (DestinationOrderScreen)', () {
    _test('thiếu toạ độ: AI đề xuất báo chưa đủ dữ liệu', (tester) async {
      await tester.pumpWidget(_host(const DestinationOrderScreen(initial: [
        Destination(name: 'Phú Quốc', province: 'An Giang'),
        Destination(name: 'Lý Sơn', province: 'Quảng Ngãi'),
      ])));
      expect(find.text(L10n.notDetermined), findsWidgets);

      await _tap(tester, find.text(L10n.orderAi));
      expect(find.text(L10n.orderNoData), findsOneWidget);
      expect(find.text(L10n.orderNoDataHint), findsOneWidget);
    });

    _test('thứ tự đã đúng: báo đã là đề xuất, nút dùng tắt', (tester) async {
      await tester.pumpWidget(_host(const DestinationOrderScreen(initial: [
        Destination(name: 'Đà Lạt', province: 'Lâm Đồng', lat: 11.94, lng: 108.44),
      ])));
      await _tap(tester, find.text(L10n.orderAi));
      expect(find.text(L10n.orderSame), findsOneWidget);
      expect(_button(tester, L10n.orderUse).onPressed, isNull);
    });
  });

  group('Trang chủ (RD-01)', () {
    _test('chọn chip ngày, người; ngân sách nhập số tiền thật; chọn lại để bỏ', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));

      await _tap(tester, find.text(L10n.homeDays));
      await _tap(tester, _inSheet(find.text('3 ngày')));
      expect(find.text('3 ngày'), findsOneWidget);

      await _tap(tester, find.text(L10n.homePeople));
      await _tap(tester, _inSheet(find.text('Nhóm bạn')));
      expect(find.text('Nhóm bạn'), findsOneWidget);

      await _tap(tester, find.text(L10n.homeBudget));
      expect(_inSheet(find.byType(TextField)), findsOneWidget);
      await tester.enterText(_inSheet(find.byType(TextField)), '6000000');
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      expect(find.text('6.000.000 ₫'), findsOneWidget);

      final state = AppScope.read(tester.element(find.byType(HomeScreen)));
      await tester.enterText(find.byType(TextField), 'Đà Lạt, thích cà phê');
      await tester.pumpAndSettle();
      await _startFromHome(tester);
      expect(state.running?.draft.budget, 6000000);
      expect(state.running?.trip.budget, 6000000);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_host(const HomeScreen()));

      await _tap(tester, find.text(L10n.homeDays));
      await _tap(tester, _inSheet(find.text('2 ngày')));
      expect(find.text('2 ngày'), findsOneWidget);
      await _tap(tester, find.text('2 ngày'));
      await _tap(tester, _inSheet(find.text('2 ngày')));
      expect(find.text(L10n.homeDays), findsOneWidget);
    });

    _test('có lượt đang chạy: bấm lên lịch mở lại lượt đó, không tạo lượt mới', (tester) async {
      final state = AppState();
      await tester.pumpWidget(_host(const HomeScreen(), state: state));
      await tester.enterText(find.byType(TextField), 'Đà Lạt');
      await tester.pumpAndSettle();
      await _startFromHome(tester);
      final first = state.running;
      expect(first, isNotNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_host(const HomeScreen(), state: state));

      await tester.enterText(find.byType(TextField), 'Huế');
      await tester.pumpAndSettle();
      await _tapNoSettle(tester, find.widgetWithText(FilledButton, L10n.homePlan));
      expect(state.running, same(first));
      expect(find.byType(PlanningScreen), findsOneWidget);
      expect(find.text(L10n.planningOtherTrip), findsOneWidget);

      state.cancelPlanning(first!);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      state.dispose();
    });

    _test('chưa nhập ngân sách vẫn lên lịch được, nút bật khi có câu', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      expect(_planButton(tester).onPressed, isNull);
      await _tap(tester, find.text(L10n.homeDays));
      await _tap(tester, _inSheet(find.text('3 ngày')));
      await _tap(tester, find.text(L10n.homePeople));
      await _tap(tester, _inSheet(find.text('Nhóm bạn')));
      expect(_planButton(tester).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Đà Lạt');
      await tester.pumpAndSettle();
      expect(_planButton(tester).onPressed, isNotNull);
      final state = AppScope.read(tester.element(find.byType(HomeScreen)));
      await _startFromHome(tester);
      expect(state.running?.draft.budget, isNull);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    _test('chọn ý tưởng điền sẵn câu và chip', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await _tap(tester, find.text('Đà Lạt').first);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Đà Lạt, thích cà phê và đi bộ');
      expect(find.text('3 ngày'), findsOneWidget);
      expect(find.text('2 người'), findsOneWidget);
    });

    _test('nút máy ảnh mở thẳng Check-in RD-50', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await _tap(tester, find.byIcon(Icons.camera_alt));

      expect(find.byType(Rd50CameraScreen), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      expect(find.text(L10n.joinByCode), findsNothing);
    });

    _test('nút tự điền mở biểu mẫu trống', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await _tap(tester, find.text(L10n.fillInfoShort));
      expect(find.text(L10n.infoNewTrip), findsOneWidget);
    });

    _test('thanh trạng thái đổi màu biểu tượng khi cuộn qua đầu trang xanh', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await tester.pumpAndSettle();
      SystemUiOverlayStyle overlay() => tester
          .widget<AnnotatedRegion<SystemUiOverlayStyle>>(find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first)
          .value;
      expect(overlay().statusBarIconBrightness, Brightness.light);
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(overlay().statusBarIconBrightness, Brightness.dark);
      await tester.drag(find.byType(ListView).first, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(overlay().statusBarIconBrightness, Brightness.light);
    });

    _test('thanh dưới mở Khám phá rồi quay lại Trang chủ', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await _tap(tester, find.text(L10n.navExplore));
      expect(find.byType(Rd09FeedScreen), findsOneWidget);
      await _tap(tester, find.text(L10n.navHome));
      expect(find.text(L10n.homeQuestion), findsOneWidget);
    });

    _test('có chuyến thì hiện mục chuyến của bạn và mở được', (tester) async {
      final soon = DateTime.now().add(const Duration(days: 7));
      final state = AppState();
      final trip = state.addTrip(TripDraft(
        destinations: const [Destination(name: 'Huế', province: 'Huế')],
        start: DateTime(soon.year, soon.month, soon.day),
        end: DateTime(soon.year, soon.month, soon.day).add(const Duration(days: 2)),
      ));
      await tester.pumpWidget(_host(const HomeScreen(), state: state));

      expect(find.text(L10n.homeMyTrips), findsOneWidget);
      await _tap(tester, find.text(trip.title).first);
      expect(find.text(L10n.tripIdle), findsOneWidget);
    });

    _test('mũi tên ở tiêu đề mở màn Chuyến đi của tôi, vùng chạm ≥48dp', (tester) async {
      final state = AppState()..addTrip(TripDraft());
      await tester.pumpWidget(_host(const HomeScreen(), state: state));
      await tester.pumpAndSettle();
      final arrow = find.byIcon(Icons.arrow_forward);
      expect(arrow, findsOneWidget);
      expect(find.text(L10n.homeSeeTrips), findsNothing, reason: 'vẫn còn link chữ ở tiêu đề');
      final rect = tester.getRect(find.ancestor(of: arrow, matching: find.byType(IconButton)).first);
      expect(rect.width, greaterThanOrEqualTo(48));
      expect(rect.height, greaterThanOrEqualTo(48));
      expect(find.byTooltip('${L10n.homeSeeAll} ${L10n.homeSeeTrips}'), findsOneWidget);
      await _tap(tester, arrow);
      expect(find.text(L10n.myTrips), findsWidgets);
    });

    for (final size in const [Size(393, 852), Size(400, 650), Size(360, 640)]) {
      for (final dark in const [false, true]) {
        for (final scale in const [1.0, 1.3]) {
          _testAt('${size.width.toInt()}×${size.height.toInt()} ${dark ? 'tối' : 'sáng'} chữ ${(scale * 100).round()}%: mũi tên đủ chỗ, đúng màu',
              size, (tester) async {
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
            final state = AppState()..addTrip(TripDraft());
            await tester.pumpWidget(_hostWith(const HomeScreen(), state, dark: dark));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: 'tràn bố cục');
            final arrow = tester.widget<Icon>(find.byIcon(Icons.arrow_forward));
            expect(arrow.color, AppColors.primary);
            final rect = tester.getRect(find.ancestor(of: find.byIcon(Icons.arrow_forward), matching: find.byType(IconButton)).first);
            expect(rect.width, greaterThanOrEqualTo(48));
            expect(rect.height, greaterThanOrEqualTo(48));
          });
        }
      }
    }

    _test('lịch trình chia sẻ: dùng lịch mở tấm chọn cách dùng', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      // Kéo danh sách chính xuống tới dải lịch được chia sẻ ở cuối trang.
      for (var i = 0; i < 5 && find.text(L10n.homeUsePlan).evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -400));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text(L10n.homeUsePlan).first);
      await tester.pumpAndSettle();
      await _tapNoSettle(tester, find.text(L10n.homeUsePlan).first);
      await tester.pumpAndSettle();
      expect(find.text(L10n.rd10CopyWhole), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  group('Tấm trượt vừa màn nhỏ', () {
    for (final size in const [Size(400, 650), Size(360, 640)]) {
      final label = '${size.width.toInt()}×${size.height.toInt()}';

      _testAt('$label: tấm Phương tiện không tràn', size, (tester) async {
        await tester.pumpWidget(_host(const TripInfoScreen()));
        await _tap(tester, find.text(L10n.transport));
        expect(_inSheet(find.text(TravelOptions.moveFarTitle)), findsOneWidget);
        await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
        expect(tester.takeException(), isNull);
      });

      _testAt('$label: tấm Sở thích không tràn', size, (tester) async {
        await tester.pumpWidget(_host(const TripInfoScreen()));
        await tester.ensureVisible(find.text(L10n.interests));
        await _tap(tester, find.text(L10n.interests));
        await _tap(tester, _inSheet(find.text('Ẩm thực')));
        await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
        expect(find.text('Ẩm thực'), findsWidgets);
        expect(tester.takeException(), isNull);
      });

      _testAt('$label: tấm Số người không tràn', size, (tester) async {
        await tester.pumpWidget(_host(const TripInfoScreen()));
        await _tap(tester, find.text(L10n.people));
        await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
        expect(tester.takeException(), isNull);
      });

      _testAt('$label: tấm Ngân sách không tràn', size, (tester) async {
        await tester.pumpWidget(_host(const TripInfoScreen()));
        await _tap(tester, find.text(L10n.budgetWholeTrip));
        await _tap(tester, _inSheet(find.text('3 triệu')));
        await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
        expect(find.text('3.000.000 ₫'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      _testAt('$label: tấm chọn chip Trang chủ không tràn', size, (tester) async {
        await tester.pumpWidget(_host(const HomeScreen()));
        await _tap(tester, find.text(L10n.homeDays));
        await _tap(tester, _inSheet(find.text('3 ngày')));
        expect(find.text('3 ngày'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      _testAt('$label: tấm ngân sách Trang chủ không tràn', size, (tester) async {
        await tester.pumpWidget(_host(const HomeScreen()));
        await _tap(tester, find.text(L10n.homeBudget));
        await _tap(tester, _inSheet(find.text('3 triệu')));
        await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
        expect(find.text('3.000.000 ₫'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      _testAt('$label: Trang chủ và màn chờ AI không tràn', size, (tester) async {
        await tester.pumpWidget(_host(const HomeScreen()));
        expect(tester.takeException(), isNull);
        await tester.enterText(find.byType(TextField), 'Đà Lạt, thích cà phê');
        await tester.pumpAndSettle();
        await _startFromHome(tester);
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        AppScope.read(tester.element(find.byType(PlanningScreen).first)).dropPending();
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  });

  group('Chữ 130%', () {
    for (final size in const [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)]) {
      final label = '${size.width.toInt()}×${size.height.toInt()}';
      _testAt('$label: Trang chủ và màn chờ AI không tràn', size, (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(_host(const HomeScreen()));
        expect(tester.takeException(), isNull);
        await tester.enterText(find.byType(TextField), 'Đà Lạt');
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.widgetWithText(FilledButton, L10n.homePlan));
        await tester.pumpAndSettle();
        await _startFromHome(tester);
        expect(tester.takeException(), isNull);
        AppScope.read(tester.element(find.byType(PlanningScreen).first)).dropPending();
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  });

  group('Gõ thật vào ô kể chuyến', () {
    for (final size in const [Size(393, 852), Size(400, 650)]) {
      for (final dark in [false, true]) {
        final label = '${size.width.toInt()}×${size.height.toInt()} ${dark ? 'tối' : 'sáng'}';
        _testAt('$label: bấm ô nhập là focus, gõ từng ký tự giữ focus và bật nút', size, (tester) async {
          if (dark) {
            AppColors.apply(Brightness.dark);
            addTearDown(AppColors.reset);
          }
          await tester.pumpWidget(_host(const HomeScreen()));
          await tester.pumpAndSettle();

          final field = find.byType(TextField);
          final center = tester.getCenter(field);
          final hit = tester.hitTestOnBinding(center);
          expect(
            hit.path.any((e) => e.target.runtimeType.toString().contains('RenderEditable')),
            isTrue,
            reason: '$label: tâm ô nhập bị widget khác chặn: ${hit.path.map((e) => e.target.runtimeType).take(6).toList()}',
          );

          await tester.tapAt(center);
          await tester.pump();
          final editable = tester.widget<EditableText>(find.byType(EditableText));
          expect(editable.focusNode.hasFocus, isTrue, reason: '$label: bấm ô nhập không focus');

          var typed = '';
          for (final ch in 'Đà Lạt'.split('')) {
            typed += ch;
            tester.testTextInput.enterText(typed);
            await tester.pump();
            expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue, reason: '$label: mất focus sau "$ch"');
            expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, typed);
            if (typed.length == 1) expect(_planButton(tester).onPressed, isNotNull, reason: '$label: nút chưa bật sau ký tự đầu');
          }

          await _startFromHome(tester);
          AppScope.read(tester.element(find.byType(PlanningScreen).first)).dropPending();
          await tester.pumpWidget(const SizedBox.shrink());
        });
      }
    }
  });

  group('Chạm thật vào thành phần trên Trang chủ', () {
    bool reaches(WidgetTester tester, Offset point, String target) =>
        tester.hitTestOnBinding(point).path.any((e) => e.target.runtimeType.toString() == target);

    for (final size in const [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)]) {
      final label = '${size.width.toInt()}×${size.height.toInt()}';

      _testAt('$label: "Hỏi La Cà" bấm được ở tâm nút và nằm dưới tiêu đề', size, (tester) async {
        await tester.pumpWidget(_host(const HomeScreen()));
        await tester.pumpAndSettle();
        final ask = find.text(L10n.homeAskAi);
        final center = tester.getCenter(ask);
        expect(reaches(tester, center, 'RenderPointerListener'), isTrue, reason: '$label: tâm "Hỏi La Cà" bị chặn');
        final title = tester.getRect(find.text(L10n.homeQuestion));
        expect(tester.getRect(ask).bottom, greaterThan(title.top), reason: '$label: "Hỏi La Cà" không nằm dưới phần đầu tiêu đề');
        await tester.tapAt(center);
        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.byType(AssistantScreen), findsOneWidget);
      });

      _testAt('$label: chip mặc định xám, chọn mới hiện giá trị', size, (tester) async {
        await tester.pumpWidget(_host(const HomeScreen()));
        await tester.pumpAndSettle();
        for (final chip in [L10n.homeDays, L10n.homePeople, L10n.homeBudget]) {
          final center = tester.getCenter(find.text(chip));
          expect(reaches(tester, center, 'RenderPointerListener'), isTrue, reason: '$label: chip "$chip" bị chặn');
          final material = tester.widget<Material>(find.ancestor(of: find.text(chip), matching: find.byType(Material)).first);
          expect(material.color, AppColors.surfaceVariant, reason: '$label: chip "$chip" chưa chọn mà không xám');
        }
        await tester.tapAt(tester.getCenter(find.text(L10n.homeDays)));
        await tester.pumpAndSettle();
        await _tap(tester, _inSheet(find.text('3 ngày')));
        await tester.pumpAndSettle();
        expect(find.text('3 ngày'), findsOneWidget);
        expect(find.text(L10n.homeDays), findsNothing);
      });

      _testAt('$label: thanh dưới có nút máy ảnh, không lộ nội dung cuộn phía sau', size, (tester) async {
        await tester.pumpWidget(_host(const HomeScreen()));
        await tester.pumpAndSettle();
        final camera = tester.getCenter(find.byIcon(Icons.camera_alt));
        expect(reaches(tester, camera, 'RenderPointerListener'), isTrue, reason: '$label: tâm nút máy ảnh bị chặn');
        await tester.tapAt(camera);
        await tester.pumpAndSettle();
        expect(find.byType(Rd50CameraScreen), findsOneWidget, reason: '$label: bấm máy ảnh không mở màn máy ảnh RD-50');
        await tester.tapAt(Offset(size.width / 2, 8));
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(_host(const HomeScreen()));
        await tester.pumpAndSettle();
        final explore = tester.getCenter(find.text(L10n.navExplore));
        await tester.tapAt(explore);
        await tester.pumpAndSettle();
        expect(find.byType(Rd09FeedScreen), findsOneWidget, reason: '$label: bấm Khám phá không mở');
        await tester.tapAt(tester.getCenter(find.text(L10n.navHome)));
        await tester.pumpAndSettle();
        final backdrop = tester.getRect(find.byType(IgnorePointer).last);
        final nav = tester.getRect(find.byType(AppBottomNav));
        expect(backdrop.bottom, nav.bottom, reason: '$label: nền che không phủ hết thanh dưới');
      });
    }

    for (final size in const [Size(393, 852), Size(400, 650)]) {
      final label = '${size.width.toInt()}×${size.height.toInt()}';
      _testAt('$label: bố cục hero, bong bóng, mascot, thẻ nhập đúng prototype', size, (tester) async {
        await tester.pumpWidget(_host(const HomeScreen()));
        await tester.pumpAndSettle();
        void near(double actual, double expected, String name) => expect(
              (actual - expected).abs(),
              lessThanOrEqualTo(4),
              reason: '$label $name: $actual, kỳ vọng $expected ±4',
            );

        final hero = tester.getRect(find.ancestor(of: find.text(L10n.homeQuestion), matching: find.byType(Container)).last);
        final title = tester.getRect(find.text(L10n.homeQuestion));
        final avatar = tester.getRect(find.byType(MeAvatar).first);
        final mascot = tester.getRect(find.byWidgetPredicate((w) => w.runtimeType.toString() == 'AppMascot').first);
        final bubble = tester.getRect(find.ancestor(
          of: find.text(L10n.homeAskAi),
          matching: find.byWidgetPredicate((w) => w is SizedBox && w.width == 108),
        ));
        final card = tester.getRect(find.ancestor(of: find.byType(TextField), matching: find.byType(AnimatedContainer)).first);
        final field = tester.getRect(find.byType(TextField));
        final next = tester.getRect(find.text(L10n.homeIdeas));

        near(avatar.top, 68, 'avatar y');
        near(title.top, 126, 'tiêu đề dòng 1 y');
        near(mascot.top, 97, 'mascot y');
        near(mascot.bottom, 217, 'mascot đáy');
        near(bubble.top, 169, 'bong bóng y');
        near(bubble.left, size.width - 227, 'bong bóng trái');
        near(bubble.width, 108, 'bong bóng rộng');
        near(card.top, 217, 'thẻ nhập trên');
        near(card.bottom, 467, 'thẻ nhập đáy');
        near(hero.bottom, card.top + 76, 'đáy hero');
        near(next.top - card.bottom, 44, 'khoảng thẻ tới mục kế');

        expect(title.bottom, lessThanOrEqualTo(card.top), reason: '$label tiêu đề bị thẻ che');
        expect(mascot.bottom, lessThanOrEqualTo(card.top + 4), reason: '$label mascot đè thẻ');
        expect(bubble.bottom, lessThanOrEqualTo(card.top), reason: '$label bong bóng đè thẻ');
        expect(bubble.overlaps(field), isFalse, reason: '$label bong bóng che ô nhập');
        expect(find.text(L10n.homePlanHint), findsNothing, reason: '$label chữ gợi ý vẫn nằm trong thẻ');
      });
    }

    _testAt('393×852 chữ 130%: không che chữ, không đè thẻ', const Size(393, 852), (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(_host(const HomeScreen()));
      await tester.pumpAndSettle();
      final title = tester.getRect(find.text(L10n.homeQuestion));
      final card = tester.getRect(find.ancestor(of: find.byType(TextField), matching: find.byType(AnimatedContainer)).first);
      final bubble = tester.getRect(find.ancestor(
        of: find.text(L10n.homeAskAi),
        matching: find.byWidgetPredicate((w) => w is SizedBox && w.width == 108),
      ));
      final field = tester.getRect(find.byType(TextField));
      expect(tester.takeException(), isNull, reason: 'chữ 130% bị tràn');
      expect(title.bottom, lessThanOrEqualTo(card.top), reason: 'chữ 130% bị thẻ che');
      expect(bubble.overlaps(field), isFalse, reason: 'chữ 130% bong bóng che ô nhập');
    });

    _test('hồ sơ chưa có ảnh: avatar dùng cùng fallback với Trang cá nhân', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await tester.pumpAndSettle();
      final avatar = tester.widget<MeAvatar>(find.byType(MeAvatar).first);
      expect(avatar.photo, isNull);
      expect(find.descendant(of: find.byType(MeAvatar).first, matching: find.byIcon(Icons.person)), findsOneWidget);
      expect(find.image(const AssetImage(InitialsAvatar.defaultAsset)), findsNothing);
      expect(find.text(InitialsAvatar.letterOf(AppState().me.name)), findsNothing);
    });

    _test('đổi tên và ảnh ở Trang cá nhân: Trang chủ cập nhật ngay, không cần khởi động lại', (tester) async {
      final state = AppState();
      await tester.pumpWidget(_host(const HomeScreen(), state: state));
      await tester.pumpAndSettle();
      expect(find.textContaining(state.me.name), findsWidgets);

      state.saveMe(state.me.copy()..name = 'Lan Chi');
      state.changeMePhoto('dalat');
      await tester.pumpAndSettle();

      expect(find.textContaining('Lan Chi'), findsWidgets);
      expect(find.textContaining('Hoài An'), findsNothing);
      final avatar = tester.widget<MeAvatar>(find.byType(MeAvatar).first);
      expect(avatar.photo, 'dalat');
      expect(avatar.name, 'Lan Chi');
      expect(find.descendant(of: find.byType(MeAvatar).first, matching: find.byType(PlaceImage)), findsOneWidget);
    });

    _test('đăng xuất rồi đăng nhập tài khoản khác: không giữ avatar người trước', (tester) async {
      final state = AppState();
      state
        ..saveMe(state.me.copy()..name = 'Lan Chi')
        ..changeMePhoto('dalat');
      await tester.pumpWidget(_host(const HomeScreen(), state: state));
      await tester.pumpAndSettle();
      expect(tester.widget<MeAvatar>(find.byType(MeAvatar).first).photo, 'dalat');

      state.resetMe();
      await tester.pumpAndSettle();

      final avatar = tester.widget<MeAvatar>(find.byType(MeAvatar).first);
      expect(avatar.photo, isNull);
      expect(avatar.name, 'Hoài An');
      expect(find.textContaining('Lan Chi'), findsNothing);
    });

    _test('ô nhập có viền xanh khi focus, mất viền khi bỏ focus', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await tester.pumpAndSettle();
      BoxDecoration decoration() => tester
          .widget<AnimatedContainer>(find.ancestor(of: find.byType(TextField), matching: find.byType(AnimatedContainer)).first)
          .decoration! as BoxDecoration;
      expect(decoration().border, isNull);
      await tester.tapAt(tester.getCenter(find.byType(TextField)));
      await tester.pumpAndSettle();
      expect(decoration().border, isNotNull);
      expect((decoration().border! as Border).top.color, AppColors.primary);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(decoration().border, isNull);
    });

    _test('lời chào lấy tên từ hồ sơ', (tester) async {
      final state = AppState();
      await tester.pumpWidget(_host(const HomeScreen(), state: state));
      await tester.pumpAndSettle();
      expect(find.text('${L10n.homeGreeting} ${state.me.name}'), findsOneWidget);
      state.me.name = 'Lan Chi';
      state.saveMe(state.me);
      await tester.pumpAndSettle();
      expect(find.text('${L10n.homeGreeting} Lan Chi'), findsOneWidget);
    });

    _test('lên lịch xong thì ô nhập và chip trở về mặc định', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Đà Lạt');
      await tester.tapAt(tester.getCenter(find.text(L10n.homeDays)));
      await tester.pumpAndSettle();
      await _tap(tester, _inSheet(find.text('2 ngày')));
      await tester.pumpAndSettle();
      expect(find.text('2 ngày'), findsOneWidget);
      await _startFromHome(tester);
      AppScope.read(tester.element(find.byType(PlanningScreen).first)).dropPending();
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.text(L10n.homeDays), findsOneWidget);
      expect(find.text('2 ngày'), findsNothing);
      expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, isEmpty);
    });
  });
}
