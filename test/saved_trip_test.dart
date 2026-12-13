import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/theme/app_theme.dart';
import 'package:travel_connect/features/home/presentation/home_screen.dart';
import 'package:travel_connect/features/map/presentation/map_placeholder_screen.dart';
import 'package:travel_connect/features/trip_create/domain/itinerary_ops.dart';
import 'package:travel_connect/features/trip_create/domain/saved_trip_store.dart';
import 'package:travel_connect/features/trip_create/domain/trip_request.dart';
import 'package:travel_connect/features/trip_create/presentation/itinerary_detail_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_options_result_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_saved_screen.dart';

Widget _host(Widget home) => MaterialApp(theme: buildAppTheme(), home: home);

const _hueTrip = TripRequest(
  destinations: ['Huế'],
  departDate: '20/12/2026',
  returnDate: '22/12/2026',
  budget: 8000000,
);

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(393, 852),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(home));
  await tester.pumpAndSettle();
}

Future<void> _openItineraryFromHome(
  WidgetTester tester, {
  int? travelers,
  int? estimate,
  bool waitForNotice = true,
}) async {
  await _pump(tester, const HomeScreen());
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => ItineraryDetailScreen(
        trip: _hueTrip,
        optionName: 'Phương án 1',
        travelers: travelers,
        estimate: estimate,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Lưu lịch trình'));
  await tester.pumpAndSettle();
  if (waitForNotice) {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() {
    ItineraryDraftStore.instance.clear();
    SavedTripStore.instance.clear();
  });

  testWidgets('Lưu lịch trình ở màn 07 mở màn 35 với dữ liệu chuyến vừa tạo', (
    tester,
  ) async {
    await _openItineraryFromHome(tester, travelers: 3, estimate: 7350000);

    expect(find.byType(TripSavedScreen), findsOneWidget);
    expect(find.text('Chuyến đi'), findsOneWidget);
    expect(find.text('Huế'), findsWidgets);
    expect(find.text('20/12 – 22/12/2026 · 3 ngày'), findsOneWidget);
    expect(find.text('Ngân sách tham khảo: 8.000.000 ₫'), findsOneWidget);
    expect(find.text('Chi phí dự kiến: ≈ 7.350.000 ₫'), findsOneWidget);
    expect(find.text('Phương án đã chọn: Phương án 1'), findsOneWidget);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('Mở lịch trình'), findsOneWidget);
    expect(find.text('Xem bản đồ'), findsOneWidget);
    expect(find.text('Về trang chủ'), findsNothing);
  });

  testWidgets('có số người thì hiện số đó và không hiện ô thông báo', (
    tester,
  ) async {
    await _openItineraryFromHome(tester, travelers: 2);

    expect(find.text('Số người: 2'), findsOneWidget);
    expect(find.text('Số người: chưa nhập'), findsNothing);
    expect(find.textContaining('Chưa nhập số người'), findsNothing);
  });

  testWidgets('bỏ trống số người thì ghi chưa nhập và hiện ô thông báo', (
    tester,
  ) async {
    await _openItineraryFromHome(tester);

    expect(find.text('Số người: chưa nhập'), findsOneWidget);
    expect(
      find.text(
        'Chưa nhập số người. Bổ sung để tính các chi phí phụ thuộc số người.',
      ),
      findsOneWidget,
    );
    expect(find.text('Chi phí dự kiến: chưa xác định'), findsOneWidget);
  });

  testWidgets('thanh thông báo đã lưu hiện ở đáy rồi tự ẩn', (tester) async {
    await _openItineraryFromHome(tester, travelers: 2, waitForNotice: false);

    expect(find.text('Đã lưu lịch trình vào tài khoản'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Đã lưu lịch trình vào tài khoản'), findsNothing);
  });

  testWidgets('mũi tên quay lại ở màn 35 về Trang chủ, xoá luồng tạo chuyến', (
    tester,
  ) async {
    await _openItineraryFromHome(tester, travelers: 2);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(TripSavedScreen), findsNothing);
    expect(find.byType(ItineraryDetailScreen), findsNothing);
  });

  testWidgets('nút Back của thiết bị ở màn 35 về Trang chủ', (tester) async {
    await _openItineraryFromHome(tester, travelers: 2);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(TripSavedScreen), findsNothing);
  });

  testWidgets('lưu cùng một chuyến hai lần chỉ cập nhật, không nhân bản', (
    tester,
  ) async {
    await _openItineraryFromHome(tester, travelers: 2);
    expect(SavedTripStore.instance.trips, hasLength(1));

    await tester.tap(find.text('Mở lịch trình'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chỉnh sửa lịch trình'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();

    final trips = SavedTripStore.instance.trips;
    expect(trips, hasLength(1));
    final day = trips.first.days.first;
    expect(
      day.activities.any((a) => a.title == 'Tham quan Đại Nội Huế'),
      isFalse,
    );
  });

  testWidgets('lưu phương án ở màn 06 sang màn 35 với phương án đang chọn', (
    tester,
  ) async {
    await _pump(
      tester,
      const TripOptionsResultScreen(trip: _hueTrip, travelers: 2),
    );

    await tester.tap(find.text('Phương án 3'));
    await tester.pump();

    await tester.tap(find.text('Lưu phương án đã chọn'));
    await tester.pumpAndSettle();

    expect(find.byType(TripSavedScreen), findsOneWidget);
    expect(find.text('Phương án đã chọn: Phương án 3'), findsOneWidget);
    expect(find.text('Chi phí dự kiến: ≈ 10.500.000 ₫'), findsOneWidget);
    expect(find.text('Số người: 2'), findsOneWidget);
  });

  testWidgets('Mở lịch trình từ màn 35 giữ chỉnh sửa, Back về lại màn 35', (
    tester,
  ) async {
    await _openItineraryFromHome(tester, travelers: 2);

    await tester.tap(find.text('Mở lịch trình'));
    await tester.pumpAndSettle();

    expect(find.byType(ItineraryDetailScreen), findsOneWidget);
    expect(find.text('Phương án 1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(TripSavedScreen), findsOneWidget);
  });

  testWidgets('Xem bản đồ mở màn 09 giữ chỗ', (tester) async {
    await _openItineraryFromHome(tester, travelers: 2);

    await tester.tap(find.text('Xem bản đồ'));
    await tester.pumpAndSettle();

    expect(find.byType(MapPlaceholderScreen), findsOneWidget);
  });

  testWidgets('màn 35 ở 400x626 vẫn đọc được và không overflow', (
    tester,
  ) async {
    await _pump(
      tester,
      const ItineraryDetailScreen(
        trip: _hueTrip,
        optionName: 'Phương án 1',
        travelers: 2,
        estimate: 7350000,
      ),
      size: const Size(400, 626),
    );

    await tester.tap(find.text('Lưu lịch trình'));
    await tester.pumpAndSettle();

    expect(find.text('Chuyến đi'), findsOneWidget);
    expect(find.text('Phương án đã chọn: Phương án 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
