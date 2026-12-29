// TASK-134 · TC-T134-1, 2, 3, 17: thành phố lúc mở, Tìm gần đây, chuyến đang đi ở một thành phố.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/explore_map/state/explore_city_controller.dart';

Destination _city(int i) => Destination(id: 'd$i', name: 'Nơi $i', province: '');

class _Catalog implements DestinationCatalogRepository {
  List<Destination> cities = [for (var i = 1; i <= 9; i++) _city(i)];

  @override
  Future<Result<List<Destination>>> fetchAll() async => Ok(cities);
}

class _Source implements LocalTripSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Trips implements TripManageRepository {
  _Trips([this.items = const []]);

  final List<TripSummary> items;
  Failure? failure;
  Duration delay = Duration.zero;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failure case final f?) return Err(f);
    return Ok(TripListResult(
      items: items,
      pagination: (limit: limit, offset: offset, total: items.length),
      counts: (ongoing: 0, upcoming: 0, past: 0),
    ));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

TripSummary _trip(
  String id,
  List<int> cities, {
  TripPhase phase = TripPhase.ongoing,
  String start = '2026-12-28',
  bool pending = false,
}) => TripSummary(
  id: id,
  phase: phase,
  startDate: start,
  endDate: '2026-12-31',
  destinations: [
    // Đảo thứ tự: app phải theo `order`, không theo vị trí trong mảng.
    for (final (i, c) in cities.indexed.toList().reversed)
      TripDestinationRef(destinationId: 'd$c', name: 'Nơi $c', order: i + 1),
  ],
  membership: TripMembership(status: pending ? MembershipStatus.pendingApproval : MembershipStatus.active),
);

final _source = _Source();

class _Rig {
  _Rig(_Trips trips, {bool open = true}) {
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        destinationCatalogRepositoryProvider.overrideWithValue(_Catalog()),
        tripManageRepositoryProvider.overrideWith((ref, _) => trips),
      ],
    );
    if (open) this.open();
  }

  /// Mở màn: bắt đầu nghe thành phố đang xem.
  void open() => container.listen(exploreCityControllerProvider(_source), (_, _) {});

  late final ProviderContainer container;

  AsyncValue<Destination?> get state => container.read(exploreCityControllerProvider(_source));
  String? get cityId => state.value?.id;
  List<String?> get recents => [for (final c in container.read(recentCitiesProvider)) c.id];
  void select(int i) => container.read(exploreCityControllerProvider(_source).notifier).select(_city(i));
}

void main() {
  testWidgets('TC-T134-1: mở ở điểm đến đầu của chuyến đang đi', (tester) async {
    final rig = _Rig(_Trips([
      _trip('sap-di', [2], phase: TripPhase.upcoming),
      _trip('cho-duyet', [4], start: '2026-12-01', pending: true),
      _trip('dang-di', [3, 5]),
    ]));
    await tester.pump();
    expect(rig.cityId, 'd3');
    rig.container.dispose();
  });

  testWidgets('nhiều chuyến đang đi: ngày đi sớm nhất, bằng nhau thì theo mã', (tester) async {
    final rig = _Rig(_Trips([
      _trip('c', [6], start: '2026-12-28'),
      _trip('b', [5], start: '2026-12-27'),
      _trip('a', [4], start: '2026-12-27'),
    ]));
    await tester.pump();
    expect(rig.cityId, 'd4');
    rig.container.dispose();
  });

  testWidgets('điểm đến của chuyến không có trong danh mục thì mở mục đầu', (tester) async {
    final rig = _Rig(_Trips([_trip('a', [77])]));
    await tester.pump();
    expect(rig.cityId, 'd1');
    rig.container.dispose();
  });

  testWidgets('TC-T134-2: không có chuyến, danh sách lỗi: mở mục đầu', (tester) async {
    for (final trips in [_Trips(), _Trips([_trip('a', [3])])..failure = const ServerFailure()]) {
      final rig = _Rig(trips);
      await tester.pump();
      expect(rig.cityId, 'd1');
      rig.container.dispose();
    }
  });

  testWidgets('TC-T134-2: danh sách chuyến về sau 3 giây: hết 2 giây mở mục đầu, không đổi về sau', (tester) async {
    final rig = _Rig(_Trips([_trip('a', [3])])..delay = const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 1900));
    expect(rig.state.isLoading, isTrue);
    await tester.pump(const Duration(milliseconds: 200));
    expect(rig.cityId, 'd1');
    await tester.pump(const Duration(seconds: 2));
    expect(rig.cityId, 'd1');
    rig.container.dispose();
  });

  testWidgets('danh sách chuyến lỗi đang được tải lại thì vẫn chờ, không coi là lỗi ngay', (tester) async {
    final trips = _Trips([_trip('a', [3])])..failure = const ServerFailure();
    final rig = _Rig(trips, open: false);
    rig.container.listen(tripListControllerProvider(_source), (_, _) {});
    await tester.pump();
    trips
      ..failure = null
      ..delay = const Duration(milliseconds: 300);
    rig.container.invalidate(tripListControllerProvider(_source));
    rig.open();
    await tester.pump(const Duration(milliseconds: 100));
    expect(rig.state.isLoading, isTrue);
    await tester.pump(const Duration(milliseconds: 300));
    expect(rig.cityId, 'd3');
    rig.container.dispose();
  });

  testWidgets('TC-T134-3: Tìm gần đây xếp nơi vừa rời trước, không trùng, tối đa 5', (tester) async {
    final rig = _Rig(_Trips());
    await tester.pump();
    for (final i in [2, 3, 2]) {
      rig.select(i);
      await tester.pump();
    }
    expect(rig.cityId, 'd2');
    expect(rig.recents, ['d3', 'd1']);

    for (final i in [4, 5, 6, 7, 8, 9]) {
      rig.select(i);
      await tester.pump();
    }
    expect(rig.recents, ['d8', 'd7', 'd6', 'd5', 'd4']);

    rig.select(9);
    expect(rig.recents, ['d8', 'd7', 'd6', 'd5', 'd4'], reason: 'chọn lại nơi đang xem thì không ghi thêm');

    rig.container.read(recentCitiesProvider.notifier).clear();
    expect(rig.recents, isEmpty);
    rig.container.dispose();
  });

  testWidgets('TC-T134-17: đổi tài khoản thì Tìm gần đây rỗng', (tester) async {
    final rig = _Rig(_Trips());
    await tester.pump();
    rig.select(2);
    await tester.pump();
    expect(rig.recents, ['d1']);
    rig.container.invalidate(communitySessionProvider);
    await tester.pump();
    expect(rig.recents, isEmpty);
    rig.container.dispose();
  });

  test('chuyến đang đi qua thành phố đang xem, kể cả khi không phải điểm đến đầu', () {
    final trips = [
      _trip('muon', [2, 3], start: '2026-12-29'),
      _trip('som', [1, 3], start: '2026-12-27'),
      _trip('da-di', [3], phase: TripPhase.past, start: '2026-01-01'),
    ];
    expect(ongoingTripAt(trips, 'd3')?.id, 'som');
    expect(ongoingTripAt(trips, 'd2')?.id, 'muon');
    expect(ongoingTripAt(trips, 'd9'), isNull);
  });
}
