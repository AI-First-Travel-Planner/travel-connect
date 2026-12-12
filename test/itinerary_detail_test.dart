import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/theme/app_theme.dart';
import 'package:travel_connect/features/trip_create/domain/itinerary_ops.dart';
import 'package:travel_connect/features/trip_create/domain/trip_request.dart';
import 'package:travel_connect/features/trip_create/presentation/itinerary_detail_screen.dart';

Widget _host(Widget home) => MaterialApp(theme: buildAppTheme(), home: home);

const _hueTrip = TripRequest(
  destinations: ['Huế'],
  departDate: '20/12/2026',
  returnDate: '22/12/2026',
  budget: 8000000,
);

Future<void> _pump(
  WidgetTester tester, {
  String optionName = 'Phương án 1',
  Size size = const Size(393, 852),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _host(ItineraryDetailScreen(trip: _hueTrip, optionName: optionName)),
  );
}

Finder get _list => find.byType(Scrollable).first;

Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(target, 200, scrollable: _list);
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

Future<void> _scrollToTop(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.drag(_list, const Offset(0, 400));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(ItineraryDraftStore.instance.clear);

  testWidgets('màn 07 hiện đủ ngày của chuyến và nội dung Huế ngày 1',
      (tester) async {
    await _pump(tester);

    expect(find.text('Phương án 1'), findsOneWidget);
    for (var i = 1; i <= 3; i++) {
      expect(find.text('Ngày $i'), findsOneWidget);
    }
    expect(find.text('Ngày 1 · 20/12/2026'), findsOneWidget);
    expect(find.text('Nhấn giữ và kéo để sắp xếp'), findsOneWidget);
    expect(find.text('Tham quan Đại Nội Huế'), findsOneWidget);
    expect(find.text('08:00 – 09:30 · 1 giờ 30 phút'), findsOneWidget);
    expect(find.text('≈ 15 phút · Xe máy'), findsOneWidget);
    expect(find.text('Ăn trưa tại Huế'), findsOneWidget);

    await _scrollTo(tester, find.text('Tham quan chùa Thiên Mụ'));
    expect(find.text('Tham quan chùa Thiên Mụ'), findsOneWidget);
    expect(
      find.text('Chưa có thời lượng – thêm giờ thủ công'),
      findsOneWidget,
    );
    expect(find.text('Chưa xác định thời gian di chuyển'), findsOneWidget);

    await _scrollTo(tester, find.text('Thêm hoạt động'));
    expect(find.text('Thêm hoạt động'), findsOneWidget);
    expect(find.text('Xem bản đồ'), findsOneWidget);
    expect(find.text('Lưu lịch trình'), findsOneWidget);
  });

  testWidgets('chọn ngày khác hiện lịch ngày đó', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Ngày 2'));
    await tester.pump();
    expect(find.text('Ngày 2 · 21/12/2026'), findsOneWidget);
    expect(find.text('Tham quan Hoàng thành'), findsOneWidget);
    expect(find.text('Tham quan Đại Nội Huế'), findsNothing);
  });

  testWidgets('hai phương án có nội dung khác nhau', (tester) async {
    await _pump(tester, optionName: 'Phương án 2');

    expect(find.text('Phương án 2'), findsOneWidget);
    expect(find.text('07:30 – 09:30 · 2 giờ'), findsOneWidget);
    expect(find.text('≈ 10 phút · Ô tô'), findsOneWidget);
  });

  testWidgets('thẻ chỉ còn icon sửa và xóa, không còn tay nắm hay mũi tên',
      (tester) async {
    await _pump(tester);
    await _scrollTo(tester, find.text('Tham quan chùa Thiên Mụ'));

    Finder withinList(Finder f) =>
        find.descendant(of: find.byType(ReorderableListView), matching: f);

    expect(find.byIcon(Icons.arrow_upward), findsNothing);
    expect(find.byIcon(Icons.arrow_downward), findsNothing);
    expect(find.byIcon(Icons.drag_indicator), findsNothing);
    expect(withinList(find.byIcon(Icons.edit_outlined)), findsNWidgets(3));
    expect(withinList(find.byIcon(Icons.delete_outline)), findsNWidgets(3));
  });

  testWidgets('nhấn giữ thân thẻ rồi kéo thì đổi thứ tự, giờ và chặng tính lại',
      (tester) async {
    await _pump(tester);

    final card = find.text('Tham quan Đại Nội Huế');
    final gesture = await tester.startGesture(tester.getCenter(card));
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.moveBy(const Offset(0, 60));
    await tester.pump(const Duration(milliseconds: 120));
    await gesture.moveBy(const Offset(0, 120));
    await tester.pump(const Duration(milliseconds: 120));
    await gesture.up();
    await tester.pumpAndSettle();

    final lunch = tester.getTopLeft(find.text('Ăn trưa tại Huế')).dy;
    final palace = tester.getTopLeft(find.text('Tham quan Đại Nội Huế')).dy;
    expect(lunch, lessThan(palace));
    expect(find.text('08:00 – 09:00 · 1 giờ'), findsOneWidget);
    expect(find.text('09:00 – 10:30 · 1 giờ 30 phút'), findsOneWidget);
  });

  testWidgets('vuốt dọc trên thẻ vẫn cuộn danh sách, không đổi thứ tự',
      (tester) async {
    await _pump(tester);

    final before = tester.getTopLeft(find.text('Tham quan Đại Nội Huế')).dy;
    await tester.drag(
      find.text('Tham quan Đại Nội Huế'),
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    final after = tester.getTopLeft(find.text('Tham quan Đại Nội Huế')).dy;
    expect(after, lessThan(before));
    expect(find.text('Tham quan Đại Nội Huế'), findsOneWidget);
  });

  testWidgets('thẻ đang kéo được nâng lên khi giữ', (tester) async {
    await _pump(tester);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Tham quan Đại Nội Huế')),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 200));

    final elevated = tester
        .widgetList<Material>(find.byType(Material))
        .where((m) => m.elevation > 0);
    expect(elevated, isNotEmpty);

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('form thêm hoạt động là bottom sheet có đủ trường và nút',
      (tester) async {
    await _pump(tester);
    await _scrollTo(tester, find.text('Thêm hoạt động'));
    await tester.tap(find.text('Thêm hoạt động'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Thêm hoạt động'), findsNWidgets(3));
    expect(find.text('Tên hoạt động'), findsOneWidget);
    expect(find.text('Địa điểm'), findsOneWidget);
    expect(find.text('Giờ bắt đầu'), findsOneWidget);
    expect(find.text('Thời lượng (phút)'), findsOneWidget);
    expect(find.text('Hủy'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('Kết thúc dự kiến 08:00'), findsNothing);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('form thêm báo lỗi khi thiếu tên và không làm đổi dữ liệu',
      (tester) async {
    await _pump(tester);
    await _scrollTo(tester, find.text('Thêm hoạt động'));
    await tester.tap(find.text('Thêm hoạt động'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thêm hoạt động').last);
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập tên hoạt động'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Tham quan Đại Nội Huế'), findsOneWidget);
  });

  testWidgets('form sửa tự điền dữ liệu và hiện giờ kết thúc dự kiến',
      (tester) async {
    await _pump(tester);

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Sửa hoạt động'), findsOneWidget);
    expect(find.text('Lưu thay đổi'), findsOneWidget);
    expect(find.text('Tham quan Đại Nội Huế'), findsWidgets);
    expect(find.text('08:00'), findsWidgets);
    expect(find.text('90'), findsOneWidget);
    expect(find.text('Kết thúc dự kiến 09:30'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(3), '45');
    await tester.pump();
    expect(find.text('Kết thúc dự kiến 08:45'), findsOneWidget);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Tham quan Đại Nội Huế'), findsOneWidget);
    expect(find.text('08:00 – 09:30 · 1 giờ 30 phút'), findsOneWidget);
  });

  testWidgets('xoá hoạt động chỉ ảnh hưởng ngày đang mở', (tester) async {
    await _pump(tester);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pump();
    expect(find.text('Tham quan Đại Nội Huế'), findsNothing);

    await tester.tap(find.text('Ngày 2'));
    await tester.pump();
    expect(find.text('Tham quan Hoàng thành'), findsOneWidget);
    await tester.tap(find.text('Ngày 1'));
    await tester.pump();
    expect(find.text('Tham quan Đại Nội Huế'), findsNothing);
  });

  testWidgets('thêm hoạt động vào đúng ngày đang mở', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Ngày 2'));
    await tester.pump();
    await _scrollTo(tester, find.text('Thêm hoạt động'));
    await tester.tap(find.text('Thêm hoạt động'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Uống cà phê muối');
    await tester.tap(find.text('Thêm hoạt động').last);
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Uống cà phê muối'));
    expect(find.text('Uống cà phê muối'), findsOneWidget);

    await _scrollToTop(tester);
    await tester.tap(find.text('Ngày 1'));
    await tester.pump();
    expect(find.text('Uống cà phê muối'), findsNothing);
  });

  testWidgets('thêm hoạt động có giờ và thời lượng thì tính được giờ kết thúc',
      (tester) async {
    await _pump(tester);

    await _scrollTo(tester, find.text('Thêm hoạt động'));
    await tester.tap(find.text('Thêm hoạt động'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Ngắm hoàng hôn');
    await tester.enterText(find.byType(TextField).at(3), '60');
    await tester.pump();

    expect(find.text('Vui lòng chọn giờ bắt đầu'), findsNothing);
    await tester.tap(find.text('Thêm hoạt động').last);
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng chọn giờ bắt đầu'), findsOneWidget);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Ngắm hoàng hôn'), findsNothing);
  });

  testWidgets('sửa hoạt động giữ thay đổi khi quay lại ngày cũ', (tester) async {
    await _pump(tester);

    await tester.tap(find.byIcon(Icons.edit_outlined).at(1));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).at(1),
      'Đại Nội Huế (đổi địa điểm)',
    );
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Đại Nội Huế (đổi địa điểm)'), findsOneWidget);

    await tester.tap(find.text('Ngày 2'));
    await tester.pump();
    await tester.tap(find.text('Ngày 1'));
    await tester.pump();
    expect(find.text('Đại Nội Huế (đổi địa điểm)'), findsOneWidget);
  });

  testWidgets('dữ liệu đã sửa được giữ khi mở lại màn', (tester) async {
    await _pump(tester);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pump();
    expect(find.text('Tham quan Đại Nội Huế'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    await _pump(tester);
    expect(find.text('Tham quan Đại Nội Huế'), findsNothing);
    expect(find.text('Ăn trưa tại Huế'), findsOneWidget);
  });

  testWidgets('form thêm ở 400x626 không overflow và cuộn được', (tester) async {
    await _pump(tester, size: const Size(400, 626));

    await _scrollTo(tester, find.text('Thêm hoạt động'));
    await tester.tap(find.text('Thêm hoạt động'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Tên hoạt động'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsWidgets);
    expect(find.text('Vui lòng nhập tên hoạt động'), findsNothing);

    await tester.tap(find.text('Thêm hoạt động').last);
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập tên hoạt động'), findsOneWidget);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets(
      'viewport 400x626: tên dài vẫn đọc được, nút dưới không che nội dung',
      (tester) async {
    await _pump(tester, size: const Size(400, 626));

    expect(find.text('Lưu lịch trình'), findsOneWidget);
    await _scrollTo(tester, find.text('Thêm hoạt động'));
    expect(find.text('Thêm hoạt động'), findsOneWidget);
    expect(find.text('Tham quan chùa Thiên Mụ'), findsOneWidget);

    final buttonTop = tester.getTopLeft(find.text('Lưu lịch trình')).dy;
    final lastCardBottom =
        tester.getBottomRight(find.text('Tham quan chùa Thiên Mụ')).dy;
    expect(lastCardBottom, lessThan(buttonTop));
  });
}
