// TASK-002 · TC-07, TC-08: điểm đổi provider giả ⇄ thật và khởi động app dưới ProviderScope.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/geolocator_location_service.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/shared/activity_extras/state/activity_extras_provider.dart';
import 'package:travel_connect/core/shared/destinations/data/remote_destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/shared/trip_members/data/remote_trip_members_repository.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';
import 'package:travel_connect/features/auth/data/unconfigured_identity_client.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_extras_lookup.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary_options/data/remote_planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/share/data/remote_trip_share_repository.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';
import 'package:travel_connect/features/tour/data/remote_tour_repository.dart';
import 'package:travel_connect/features/tour/state/tour_controllers.dart';
import 'package:travel_connect/features/trip_create/data/remote_destination_order_repository.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';
import 'package:travel_connect/features/trip_create/state/trip_submit_controller.dart';

import '../../support/auth_mocks.dart';
import '../../support/profile_scope.dart';

/// Nguồn chuyến cục bộ rỗng, chỉ để làm khoá của `tripManageRepositoryProvider`.
class _EmptySource implements LocalTripSource {
  @override
  List<TripSummary> snapshot() => const [];
  @override
  TripDeletionPreview? preview(String id) => null;
  @override
  bool remove(String id) => false;
  @override
  void addListener(void Function() listener) {}
  @override
  void removeListener(void Function() listener) {}
}

/// Hiện token của nguồn token hiện hành; null hiện chuỗi rỗng.
class _TokenProbe extends ConsumerWidget {
  const _TokenProbe();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(accessTokenSourceProvider);
    return FutureBuilder<String?>(
      future: source.token(),
      builder: (context, snapshot) => Text(
        snapshot.connectionState == ConnectionState.done ? 'token=[${snapshot.data ?? ''}]' : 'đang đọc',
        textDirection: TextDirection.ltr,
      ),
    );
  }
}

void main() {
  group('TC-07 · devOverrides và remoteOverrides', () {
    // Sang chốt 21/12: bản dev đăng nhập thật, token lấy từ danh tính (chưa cấu hình Firebase là null).
    testWidgets('bản dev chưa có Firebase nên token là null, không còn token giả', (tester) async {
      await tester.pumpWidget(ProviderScope(overrides: devOverrides, child: const _TokenProbe()));
      await tester.pump();

      expect(find.text('token=[]'), findsOneWidget);
    });

    testWidgets('bản thật chưa có backend nên token là null', (tester) async {
      await tester.pumpWidget(ProviderScope(overrides: remoteOverrides, child: const _TokenProbe()));
      await tester.pump();

      expect(find.text('token=[]'), findsOneWidget);
    });

    test('provider nền không override thì ném UnimplementedError', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(() => container.read(apiClientProvider), throwsA(_unimplemented));
      expect(() => container.read(accessTokenSourceProvider), throwsA(_unimplemented));
      expect(() => container.read(fixtureLoaderProvider), throwsA(_unimplemented));
    });

    test('cả hai bản đều có ApiClient để trộn domain thật với giả', () {
      final fake = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(fake.dispose);
      addTearDown(remote.dispose);

      expect(fake.read(apiClientProvider), isNotNull);
      expect(remote.read(apiClientProvider), isNotNull);
    });

    // TASK-019, Type B theo Q3 (Sang chốt 21/12, A3): bản dev không còn đọc fixture chuyến đi.
    test('cả hai bản đều không có fixture loader, chuyến đi qua RemoteTripManageRepository', () {
      final dev = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);
      final source = _EmptySource();

      expect(() => dev.read(fixtureLoaderProvider), throwsA(_unimplemented));
      // Luật master plan: main.dart không đọc assets/fixtures/.
      expect(() => remote.read(fixtureLoaderProvider), throwsA(_unimplemented));
      expect(dev.read(tripManageRepositoryProvider(source)), isA<RemoteTripManageRepository>());
      expect(remote.read(tripManageRepositoryProvider(source)), isA<RemoteTripManageRepository>());
    });

    // TASK-029: RD-62 hỏi nơi mang ghi chú, ngân sách, dự phòng; thiếu ở một bản là không chọn được phương án.
    test('cả hai bản đều đọc ghi chú, ngân sách, dự phòng qua ItineraryExtrasLookup', () {
      final dev = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(activityExtrasLookupProvider), isA<ItineraryExtrasLookup>());
      expect(remote.read(activityExtrasLookupProvider), isA<ItineraryExtrasLookup>());
    });

    // TASK-160 · FR-T160-1: vị trí của máy ở cả hai bản.
    test('cả hai bản đều đọc vị trí qua GeolocatorLocationService', () {
      final dev = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(locationServiceProvider), isA<GeolocatorLocationService>());
      expect(remote.read(locationServiceProvider), isA<GeolocatorLocationService>());
    });

    // TASK-020 · TC-13: danh mục điểm đến đọc `GET /trip/destinations` ở cả hai bản.
    test('cả hai bản đều đọc danh mục điểm đến qua RemoteDestinationCatalogRepository', () {
      final dev = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(destinationCatalogRepositoryProvider), isA<RemoteDestinationCatalogRepository>());
      expect(remote.read(destinationCatalogRepositoryProvider), isA<RemoteDestinationCatalogRepository>());
    });

    test('provider danh mục điểm đến không override thì ném UnimplementedError', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(() => container.read(destinationCatalogRepositoryProvider), throwsA(_unimplemented));
    });

    // TASK-180 · FR-T180-2: ảnh điểm đến đọc cùng route, qua provider riêng.
    test('cả hai bản đều đọc ảnh điểm đến qua RemoteDestinationCatalogRepository', () {
      final dev = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(destinationPhotosRepositoryProvider), isA<RemoteDestinationCatalogRepository>());
      expect(remote.read(destinationPhotosRepositoryProvider), isA<RemoteDestinationCatalogRepository>());
    });

    // TASK-025 · TC-21: tạo chuyến qua `POST /trip/trips` ở cả hai bản.
    test('cả hai bản đều tạo chuyến qua RemoteTripCreateRepository', () {
      final dev = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(tripCreateRepositoryProvider), isA<RemoteTripCreateRepository>());
      expect(remote.read(tripCreateRepositoryProvider), isA<RemoteTripCreateRepository>());
    });

    test('TASK-037 · cả hai bản đều đọc thành viên qua RemoteTripMembersRepository', () {
      final dev = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(tripMembersRepositoryProvider), isA<RemoteTripMembersRepository>());
      expect(remote.read(tripMembersRepositoryProvider), isA<RemoteTripMembersRepository>());
    });

    // TASK-026 · TC-20: đọc và sửa chuyến qua `GET`, `PATCH /trip/trips/{id}` ở cả hai bản.
    test('cả hai bản đều sửa chuyến qua RemoteTripEditRepository', () {
      final dev = ProviderContainer(overrides: devOverridesWith(const UnconfiguredIdentityClient()));
      final remote = ProviderContainer(overrides: remoteOverridesWith(const UnconfiguredIdentityClient()));
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(tripEditRepositoryProvider), isA<RemoteTripEditRepository>());
      expect(remote.read(tripEditRepositoryProvider), isA<RemoteTripEditRepository>());
    });

    test('provider sửa chuyến không override thì ném UnimplementedError', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(() => container.read(tripEditRepositoryProvider), throwsA(_unimplemented));
    });

    // TASK-021 · TC-20: lượt lên lịch qua `plan-jobs` ở cả hai bản.
    test('cả hai bản đều lên lịch qua RemotePlannerRepository', () {
      final dev = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(plannerRepositoryProvider), isA<RemotePlannerRepository>());
      expect(remote.read(plannerRepositoryProvider), isA<RemotePlannerRepository>());
    });

    // TASK-083 · TC-20: thứ tự điểm đến qua `GET /routing/destination-order` ở cả hai bản.
    test('cả hai bản đều lấy thứ tự điểm đến qua RemoteDestinationOrderRepository', () {
      final dev = ProviderContainer(overrides: devOverridesWith(const UnconfiguredIdentityClient()));
      final remote = ProviderContainer(overrides: remoteOverridesWith(const UnconfiguredIdentityClient()));
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(destinationOrderRepositoryProvider), isA<RemoteDestinationOrderRepository>());
      expect(remote.read(destinationOrderRepositoryProvider), isA<RemoteDestinationOrderRepository>());
    });

    test('provider thứ tự điểm đến không override thì ném UnimplementedError', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(() => container.read(destinationOrderRepositoryProvider), throwsA(_unimplemented));
    });

    test('provider lên lịch không override thì ném UnimplementedError', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(() => container.read(plannerRepositoryProvider), throwsA(_unimplemented));
    });

    test('provider tạo chuyến không override thì ném UnimplementedError', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(() => container.read(tripCreateRepositoryProvider), throwsA(_unimplemented));
    });
  });

  _itinerarySuite();

  // TASK-049 · TC-11: chia sẻ chuyến nối backend ở cả hai bản, không có bản giả trong `lib/`.
  group('TC-11 (TASK-049) · chia sẻ chuyến nối backend', () {
    test('cả hai bản gắn RemoteTripShareRepository', () {
      for (final overrides in [devOverrides, remoteOverrides]) {
        final container = ProviderContainer(overrides: overrides);
        addTearDown(container.dispose);
        expect(container.read(tripShareRepositoryProvider), isA<RemoteTripShareRepository>());
      }
    });

    test('provider chia sẻ không override thì ném UnimplementedError', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(() => container.read(tripShareRepositoryProvider), throwsA(_unimplemented));
    });
  });

  test('TASK-034: cả hai bản đọc tour qua RemoteTourRepository', () {
    for (final overrides in [devOverrides, remoteOverrides]) {
      final container = ProviderContainer(overrides: overrides);
      addTearDown(container.dispose);
      expect(container.read(tourRepositoryProvider), isA<RemoteTourRepository>());
    }
  });

  group('TC-08 · app dưới ProviderScope', () {
    testWidgets('Trang chủ hiện y như trước khi đã hướng dẫn và đã đăng nhập', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: devOverrides,
          // Trang chủ đọc hồ sơ để chào bằng tên: scope trong thay bản nối backend bằng bản giả.
          child: withFakeProfile(
            TravelConnectApp(authRepository: MockAuthRepository(), launch: LaunchStore(onboarded: true, signedIn: true)),
          ),
        ),
      );

      expect(find.text(L10n.homeQuestion), findsOneWidget);
      // Chờ hồ sơ giả đọc xong để không còn việc dở khi cây bị gỡ.
      await tester.pumpAndSettle();
    });
  });
}

void _itinerarySuite() {
  // TASK-028 · TC-15, sửa theo TASK-051 AC-09 (Sang chốt Type B 23/12): lịch trình đọc backend ở cả hai bản,
  // app không còn scope con thay repository bằng bản giả đọc AppState.
  group('TC-15 · lịch trình nối backend', () {
    test('cả hai bản gắn RemoteItineraryRepository', () {
      for (final overrides in [devOverrides, remoteOverrides]) {
        final container = ProviderContainer(overrides: overrides);
        addTearDown(container.dispose);
        expect(container.read(itineraryRepositoryProvider), isA<RemoteItineraryRepository>());
      }
    });

    testWidgets('trong app vẫn là RemoteItineraryRepository, không có scope con thay bản giả', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: devOverrides,
          child: withFakeProfile(
            TravelConnectApp(authRepository: MockAuthRepository(), launch: LaunchStore(onboarded: true, signedIn: true)),
          ),
        ),
      );
      final container = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      expect(container.read(itineraryRepositoryProvider), isA<RemoteItineraryRepository>());
      await tester.pumpAndSettle();
    });
  });
}

/// Riverpod 3 có thể bọc lỗi của provider trong ProviderException; chấp nhận cả hai dạng.
final _unimplemented = anyOf(
  isA<UnimplementedError>(),
  isA<ProviderException>().having((e) => e.exception, 'exception', isA<UnimplementedError>()),
);
