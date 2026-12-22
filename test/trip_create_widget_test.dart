import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
// Widget test luồng tạo chuyến đi (RD-01, RD-31): Trang chủ, Thông tin chuyến,
// chọn điểm đến, thứ tự điểm đến, ngày đi, ngân sách, số người và sở thích.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/data/destination_catalog.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/models/travel_profile.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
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

/// TASK-020: màn Chọn điểm đến đọc danh mục qua `destinationCatalogRepositoryProvider`. Test cũ chọn "Huế",
/// "Vũng Tàu"… và tìm theo tỉnh thành, nên repository giả trả danh sách trong app; kỳ vọng giữ nguyên.
class _LocalCatalog implements DestinationCatalogRepository {
  @override
  Future<Result<List<Destination>>> fetchAll() async => const Ok(DestinationCatalog.all);
}

Widget _host(Widget child, {AppState? state}) => appRoot(
  remoteOverrides,
  child: ProviderScope(
    overrides: [destinationCatalogRepositoryProvider.overrideWithValue(_LocalCatalog())],
    child: AppScope(
      state: state ?? AppState(),
      child: MaterialApp(theme: AppTheme.light(), home: child),
    ),
  ),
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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().length == 1) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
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

/// Chọn khoảng ngày trong hộp chọn ngày: hôm nay + [from] tới hôm nay + [to].
Future<void> _setDates(WidgetTester tester, int from, int to) async {
  await _tap(tester, find.text(L10n.chooseDates));
  final now = DateTime.now();
  final start = now.add(Duration(days: from));
  final end = now.add(Duration(days: to));
  // Ô ngày có nhãn ngữ nghĩa "18, Friday, December 18, 2026": khớp theo ngày,
  // tên tháng và năm để không nhầm với nhãn giờ ở thanh tiêu đề.
  const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  Finder dayOf(DateTime d) {
    final month = months[d.month - 1];
    return find.byWidgetPredicate((w) {
      final label = w is Semantics ? (w.properties.label ?? '') : '';
      return label.startsWith('${d.day}, ') && label.contains(month) && label.contains('${d.year}');
    });
  }
  await tester.tap(dayOf(start));
  await tester.pumpAndSettle();
  await tester.tap(dayOf(end));
  await tester.pumpAndSettle();
  await _tap(tester, find.text(L10n.done).last);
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
      await _setDates(tester, 0, 15);
      expect(find.text(L10n.max14Days), findsOneWidget);
      expect(find.text(L10n.chooseDates), findsOneWidget);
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

    _test('nút lên lịch mở màn AI đang lên lịch', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _pickDestinations(tester, ['Huế']);
      await _setBudget(tester, '2000000');

      await _tapNoSettle(tester, find.widgetWithText(AppButton, L10n.homePlan));
      expect(find.text(L10n.planning), findsWidgets);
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
    _test('chọn chip ngày, người, ngân sách; chọn lại để bỏ', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));

      await _tap(tester, find.text(L10n.homeDays));
      await _tap(tester, _inSheet(find.text('3 ngày')));
      expect(find.text('3 ngày'), findsOneWidget);

      await _tap(tester, find.text(L10n.homePeople));
      await _tap(tester, _inSheet(find.text('Nhóm bạn')));
      expect(find.text('Nhóm bạn'), findsOneWidget);

      await _tap(tester, find.text(L10n.homeBudget));
      await _tap(tester, _inSheet(find.text('Tiết kiệm')));
      expect(find.text('Tiết kiệm'), findsOneWidget);

      // Chọn lại đúng mục đang chọn thì bỏ chọn.
      await _tap(tester, find.text('3 ngày'));
      await _tap(tester, _inSheet(find.text('3 ngày')));
      expect(find.text(L10n.homeDays), findsOneWidget);
    });

    _test('chọn ý tưởng điền sẵn câu và chip', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await _tap(tester, find.text('Đà Lạt').first);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Đà Lạt, thích cà phê và đi bộ');
      expect(find.text('3 ngày'), findsOneWidget);
      expect(find.text('2 người'), findsOneWidget);
    });

    _test('nút tạo mới mở tấm chọn cách tạo', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await _tap(tester, find.byIcon(Icons.auto_awesome).last);

      expect(find.text(L10n.tellAi), findsOneWidget);
      expect(find.text(L10n.fillInfo), findsOneWidget);
      expect(find.text(L10n.joinByCode), findsOneWidget);

      await _tap(tester, find.text(L10n.fillInfo));
      expect(find.text(L10n.infoNewTrip), findsOneWidget);
    });

    _test('thanh dưới mở Khám phá rồi quay lại Trang chủ', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await _tap(tester, find.text(L10n.navExplore));
      expect(find.text('RD-60 · ${L10n.navExplore}'), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back));
      expect(find.text(L10n.homeQuestion), findsOneWidget);
    });

    _test('có chuyến thì hiện mục chuyến của bạn và mở được', (tester) async {
      final state = AppState();
      final trip = state.addTrip(TripDraft(
        destinations: const [Destination(name: 'Huế', province: 'Huế')],
        start: DateTime(2026, 12, 20),
        end: DateTime(2026, 12, 22),
      ));
      await tester.pumpWidget(_host(const HomeScreen(), state: state));

      expect(find.text(L10n.homeMyTrips), findsOneWidget);
      await _tap(tester, find.text(trip.title).first);
      expect(find.text(L10n.tripIdle), findsOneWidget);
    });

    _test('xem tất cả mở màn Chuyến đi của tôi', (tester) async {
      final state = AppState()..addTrip(TripDraft());
      await tester.pumpWidget(_host(const HomeScreen(), state: state));
      await _tap(tester, find.text(L10n.homeSeeTrips));
      expect(find.text(L10n.myTrips), findsWidgets);
    });

    _test('lịch trình chia sẻ: dùng lịch mở màn lên lịch', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      // Kéo danh sách chính xuống tới dải lịch được chia sẻ ở cuối trang.
      for (var i = 0; i < 5 && find.text(L10n.homeUsePlan).evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -400));
        await tester.pumpAndSettle();
      }
      await _tapNoSettle(tester, find.text(L10n.homeUsePlan).first);
      expect(find.text(L10n.planning), findsWidgets);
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
    }
  });
}
