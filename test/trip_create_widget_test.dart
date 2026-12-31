import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
// Widget test luồng tạo chuyến đi (RD-01, RD-31): Trang chủ, Thông tin chuyến,
// chọn điểm đến, thứ tự điểm đến, ngày đi, ngân sách, số người và sở thích.

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/data/destination_catalog.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/models/travel_profile.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/notifications/state/unread_count_controller.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/explore/presentation/explore_screen.dart';
import 'package:travel_connect/features/explore/state/feed_controller.dart';
import 'package:travel_connect/features/explore/state/nearby_target.dart';
import 'package:travel_connect/features/trip_create/domain/trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/domain/trip_input.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/features/trip_create/state/home_shared_trips_controller.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';
import 'package:travel_connect/features/trip_create/state/trip_submit_controller.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import 'support/fake_notification_repository.dart';
import 'support/fake_destination_order_repository.dart';
import 'support/fake_location_service.dart';
import 'support/trip_dates.dart';

/// Khung hình điện thoại để trang và tấm trượt đủ chỗ (tránh tràn bố cục ở cỡ mặc định).
void _test(String description, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(2400, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

/// TASK-025: danh mục giả mang `id` như danh mục máy chủ, để "Lưu, lên lịch sau" gửi được `destinationIds`.
final _catalog = [
  for (final d in DestinationCatalog.all)
    Destination(id: 'test-${d.name}', name: d.name, province: d.province, lat: d.lat, lng: d.lng),
];

/// TASK-025: `POST /trip/trips` giả, luôn tạo được.
class _CreateRepo implements TripCreateRepository {
  final calls = <TripInput>[];

  @override
  Future<Result<CreatedTrip>> create(TripInput input, {required String idempotencyKey}) async {
    calls.add(input);
    return const Ok(CreatedTrip(id: 'trip-1', version: 1));
  }
}

/// TASK-082: lượt lên lịch giả, nhận rồi chạy mãi, để RD-61 ở đúng trạng thái đang lên lịch.
class _RunningPlanner implements PlannerRepository {
  static const _job = PlanJob(id: 'job-1', tripId: 'trip-1', kind: PlanJobKind.initial, status: PlanJobStatus.running);

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async => const Ok(_job);

  @override
  Future<Result<PlanJob>> get(String jobId) async => const Ok(_job);
}

/// TASK-020: màn Chọn điểm đến đọc danh mục qua `destinationCatalogProvider`. Test cũ chọn "Huế", "Vũng Tàu"…
/// và tìm theo tỉnh thành, nên scope con trả danh sách trong app; kỳ vọng giữ nguyên. Override thẳng provider mà
/// màn watch: provider phụ thuộc không tự chuyển sang scope con khi chỉ override repository. `SynchronousFuture`
/// để danh sách có ngay khung hình đầu như trước TASK-020 (vài test chạm nơi ngay sau `pumpWidget`).
/// TASK-025: cùng lý do, bộ gửi và danh sách RD-11 được dựng lại trong scope con để đọc repository giả của scope này.
/// TASK-083: thứ tự điểm đến cũng là repository giả ở scope con; bỏ trống [order] thì trả thứ tự đang gửi.
/// TASK-109: bảng tin Khám phá đọc dữ liệu mẫu, dựng lại controller ở scope con vì cùng lý do.
/// TASK-150: chuông Trang chủ đọc số chưa đọc; hộp máy chủ rỗng ở scope con, dựng lại controller vì cùng lý do.
/// TASK-161: tab đầu của Khám phá không có chuyến đang đi, quyền vị trí giả.
/// TASK-180: RD-31 đọc ảnh điểm đến; danh sách rỗng ở scope con để không gọi mạng, ảnh vẫn là bản đóng gói.
Widget _host(Widget child, {AppState? state, TripCreateRepository? create, FakeDestinationOrderRepository? order}) => appRoot(
  remoteOverrides,
  child: ProviderScope(
    overrides: [
      destinationCatalogProvider.overrideWith((ref) => SynchronousFuture(_catalog)),
      destinationPhotosProvider.overrideWith((ref) async => const []),
      tripCreateRepositoryProvider.overrideWithValue(create ?? _CreateRepo()),
      tripSubmitControllerProvider.overrideWith(TripSubmitController.new),
      tripManageRepositoryProvider.overrideWith((ref, source) => FakeTripManageRepository(source: source)),
      destinationOrderRepositoryProvider.overrideWithValue(order ?? FakeDestinationOrderRepository()),
      plannerRepositoryProvider.overrideWithValue(_RunningPlanner()),
      planJobControllerProvider.overrideWith(PlanJobController.new),
      feedRepositoryProvider.overrideWithValue(MockCommunityRepository(latency: Duration.zero)),
      feedControllerProvider.overrideWith2(FeedController.new),
      homeSharedTripsProvider.overrideWith((ref) async {
        final page = await ref.watch(feedRepositoryProvider).fetchFeed(FeedTab.forYou);
        return (page as Ok<CommunityPage<FeedPost>>).value.items.whereType<SharedTripPost>().toList();
      }),
      notificationRepositoryProvider.overrideWithValue(FakeNotificationRepository()),
      unreadCountControllerProvider.overrideWith(UnreadCountController.new),
      nearbyTargetProvider.overrideWith((ref, _) async => NearbyTarget.none),
      locationServiceProvider.overrideWith(FakeLocationService.new),
    ],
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

/// Chọn khoảng ngày trong tấm lịch tháng: hôm nay + [from] tới hôm nay + [to].
Future<void> _setDates(WidgetTester tester, int from, int to) async {
  await _tap(tester, find.text(L10n.chooseDates));
  final now = DateTime.now();
  await pickTripDates(tester, now.add(Duration(days: from)), now.add(Duration(days: to)));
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
      expect(find.text(L10n.saveForLater), findsNothing);
      expect(find.text(L10n.chooseDestination), findsOneWidget);
      expect(find.text(L10n.optional), findsOneWidget);
    });

    // TASK-025 §11 A1 (1), Type B Sang chốt 22/12: chuyến mới phải chọn ngày đi và về mới bật nút (AC-AI-17.5).
    _test('chọn điểm đến, ngân sách, ngày đi và về rồi nút lên lịch bật', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));

      await _pickDestinations(tester, ['Huế']);
      expect(find.text(L10n.whereTitle), findsNothing);
      expect(find.text('Huế'), findsWidgets);

      await _setBudget(tester, '1500000');
      expect(find.text('1.500.000 đ'), findsOneWidget);
      expect(_button(tester, L10n.homePlan).onPressed, isNull);
      expect(find.text(L10n.saveForLater), findsNothing);

      await _setDates(tester, 1, 3);
      expect(_button(tester, L10n.homePlan).onPressed, isNotNull);
      expect(_button(tester, L10n.saveForLater).onPressed, isNotNull);
    });

    _test('chip ngân sách nhanh điền số tiền', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _tap(tester, find.text(L10n.budgetWholeTrip));
      // Hậu tố ô nhập theo MASTER §8 (BUG-020).
      expect(tester.widget<TextField>(_inSheet(find.byType(TextField))).decoration?.suffixText, 'đ');
      await _tap(tester, _inSheet(find.text('3 triệu')));
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      expect(find.text('3.000.000 đ'), findsOneWidget);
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

    // TASK-025 §11 A1 (2), Type B Sang chốt 22/12: mỗi nhóm chọn một (FR-T025-6), chọn mục khác thì thay.
    _test('phương tiện: mỗi nhóm chọn một, tóm tắt gộp hai nhóm', (tester) async {
      await tester.pumpWidget(_host(const TripInfoScreen()));
      await _pickDestinations(tester, ['Huế', 'Hà Nội']);
      await _tap(tester, find.text(L10n.transport));
      await _tap(tester, _inSheet(find.text('Máy bay')));
      await _tap(tester, _inSheet(find.text('Tàu hoả')));
      await _tap(tester, _inSheet(find.text('Đi bộ')));
      await _tap(tester, _inSheet(find.text('Taxi, xe công nghệ')));
      await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
      expect(find.text('Tàu hoả, Taxi, xe công nghệ'), findsOneWidget);
    });

    // TASK-025 §11 A1 (3), Type B Sang chốt 22/12: nhóm giữa các thành phố chỉ hiện khi có từ 2 điểm đến.
    _test('phương tiện: hai nhóm riêng, Ô tô cá nhân chọn cả hai mà tóm tắt chỉ một lần', (tester) async {
      final state = AppState();
      await tester.pumpWidget(_host(const TripInfoScreen(), state: state));
      await _pickDestinations(tester, ['Huế', 'Hà Nội']);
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
      await tapTripDay(tester, now);
      await tapTripDay(tester, now.add(const Duration(days: 15)));
      expect(find.text(L10n.max14Days), findsOneWidget);
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();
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

    // TASK-025 §11 A1 (4), Type B Sang chốt 22/12: phải chọn ngày, và tạo chuyến trên máy chủ trước khi mở màn chờ.
    _test('nút lên lịch tạo chuyến trên máy chủ rồi mở màn AI đang lên lịch', (tester) async {
      final create = _CreateRepo();
      await tester.pumpWidget(_host(const TripInfoScreen(), create: create));
      await _pickDestinations(tester, ['Huế']);
      await _setBudget(tester, '2000000');
      await _setDates(tester, 1, 3);

      await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
      await _tapNoSettle(tester, find.text(L10n.introSkip));
      expect(create.calls, hasLength(1));
      expect(find.text(L10n.planning), findsWidgets);
    });

    // TASK-025 §11 A1 (5), Type B Sang chốt 22/12: lưu lên máy chủ, không tạo chuyến cục bộ, mở RD-11 (A2).
    _test('lưu, lên lịch sau: gửi máy chủ, báo đã lưu và mở Chuyến đi của tôi', (tester) async {
      final state = AppState();
      final create = _CreateRepo();
      await tester.pumpWidget(_host(_opener(const TripInfoScreen()), state: state, create: create));
      await _tap(tester, find.text('Mở'));
      await _pickDestinations(tester, ['Huế']);
      await _setBudget(tester, '2000000');
      await _setDates(tester, 1, 3);

      await _tap(tester, find.widgetWithText(AppButton, L10n.saveForLater));
      expect(find.text(L10n.tripSaved), findsOneWidget);
      expect(find.byType(TripsScreen), findsOneWidget);
      expect(state.trips, isEmpty);
      expect(create.calls.single.budgetVnd, 2000000);
      expect(create.calls.single.destinationIds, ['test-Huế']);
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
      expect(find.text('3.000.000 đ'), findsOneWidget);
      expect(find.text('2 người'), findsOneWidget);
      expect(find.text(L10n.saveForLater), findsNothing);
      expect(find.text(L10n.saveChanges), findsNothing);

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
      await tester.pumpWidget(_host(
        const DestinationOrderScreen(initial: [
          Destination(name: 'Phú Quốc', province: 'An Giang'),
          Destination(name: 'Lý Sơn', province: 'Quảng Ngãi'),
        ]),
        // TASK-083: thiếu dữ liệu nay do máy chủ báo, không còn suy từ toạ độ.
        order: FakeDestinationOrderRepository((_, _) => insufficient()),
      ));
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

    _test('nút giữa bung menu, Tạo lịch trình mở Thông tin chuyến', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await _tap(tester, find.byIcon(AppIcons.navCreate));

      await _tap(tester, find.text('Tạo lịch trình'));
      expect(find.text(L10n.infoNewTrip), findsOneWidget);
    });

    _test('thanh dưới mở Khám phá rồi quay lại Trang chủ', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      await _tap(tester, find.text(L10n.navExplore));
      expect(find.byType(ExploreScreen), findsOneWidget);
      // TASK-109: bảng tin đọc dữ liệu mẫu ở scope con, không gọi mạng.
      expect(find.byType(PostCard), findsWidgets);
      // Màn cấp đầu không có nút quay lại: về bằng mục Trang chủ ở thanh đáy.
      await _tap(tester, find.text(L10n.navHome).last);
      expect(find.text(L10n.homeQuestion), findsOneWidget);
    });

    _test('có chuyến thì hiện mục chuyến của bạn và mở được', (tester) async {
      // Ngày tính từ hôm nay: RD-01 ẩn chuyến đã đi (BUG-028), ngày cố định sẽ tự thành chuyến đã đi.
      final now = DateTime.now();
      final state = AppState();
      final trip = state.addTrip(TripDraft(
        destinations: const [Destination(name: 'Huế', province: 'Huế')],
        start: DateTime(now.year, now.month, now.day + 7),
        end: DateTime(now.year, now.month, now.day + 9),
      ));
      await tester.pumpWidget(_host(const HomeScreen(), state: state));

      expect(find.text(L10n.homeMyTrips), findsOneWidget);
      await _tap(tester, find.textContaining(trip.title).first);
      // Type B, Sang chốt 28/12 (BUG-028 AC 3): chuyến chưa có lịch mở thông tin chuyến theo mã máy chủ, thay cho
      // kỳ vọng cũ "thấy Chưa có lịch trình" ở RD-63.
      expect(tester.widget<TripInfoScreen>(find.byType(TripInfoScreen)).tripId, isNotNull);
      expect(find.byType(ItineraryScreen), findsNothing);
    });

    _test('xem tất cả mở màn Chuyến đi của tôi', (tester) async {
      final state = AppState()..addTrip(TripDraft());
      await tester.pumpWidget(_host(const HomeScreen(), state: state));
      await _tap(tester, find.byTooltip(L10n.homeSeeTrips));
      expect(find.text(L10n.myTrips), findsWidgets);
    });

    // Type B, Sang chốt 31/12: mở lại mục (thay chốt ẩn 24/12), đọc bảng tin.
    _test('lịch trình chia sẻ: cuối Trang chủ có mục và nút "Dùng lịch này"', (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));
      // Kéo tới cuối trang: mục nằm sau "Thử một ý tưởng" và chỉ được dựng khi cuộn tới.
      for (var i = 0; i < 5; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -400));
        await tester.pumpAndSettle();
      }
      expect(find.text(L10n.homeIdeas, skipOffstage: false), findsOneWidget);
      expect(find.text('Lịch trình mọi người đã đi', skipOffstage: false), findsOneWidget);
      expect(find.text('Dùng lịch này', skipOffstage: false), findsWidgets);
    });
  });

  group('Tấm trượt vừa màn nhỏ', () {
    for (final size in const [Size(400, 650), Size(360, 640)]) {
      final label = '${size.width.toInt()}×${size.height.toInt()}';

      // TASK-025, Type B Sang chốt 22/12: nhóm giữa các thành phố chỉ hiện khi có từ 2 nơi, nên chọn 2 nơi trước.
      _testAt('$label: tấm Phương tiện không tràn', size, (tester) async {
        await tester.pumpWidget(_host(const TripInfoScreen()));
        await _pickDestinations(tester, ['Huế', 'Hà Nội']);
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
        expect(find.text('3.000.000 đ'), findsOneWidget);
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
