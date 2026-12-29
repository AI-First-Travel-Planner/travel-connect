import 'dart:async';

import 'package:travel_connect/features/trips/state/trip_deletion_controller.dart';
import 'package:flutter/services.dart';
import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _body(String text, int status) => ResponseBody.fromString(
  text,
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

ApiClient _client(ResponseBody Function(RequestOptions) handler) =>
    ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource(null), adapter: _Adapter(handler));

class _BrokenPage extends FakeTripManageRepository {
  _BrokenPage(this.second);
  final TripListResult second;
  int calls = 0;
  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    calls++;
    if (calls > 2) throw StateError('Đọc trang lặp');
    return Ok(
      offset == 0
          ? const TripListResult(
              items: [_owner],
              pagination: (limit: 1, offset: 0, total: 2),
              counts: (past: 2, ongoing: 0, upcoming: 0),
            )
          : second,
    );
  }
}

const _owner = TripSummary(
  id: 'one',
  myRole: TripRole.owner,
  membership: TripMembership(status: MembershipStatus.active),
  phase: TripPhase.past,
);

void main() {
  test('404 khi xác nhận là đã xoá, 404 khi xem trước vẫn báo lỗi', () async {
    final store = FakeTripManageRepository(seed: const [_owner]);
    var refreshes = 0;
    final controller = TripDeletionController(store, () => refreshes++);
    final result = await controller.request('one', (_) async {
      await store.deleteTrip('one');
      return true;
    });
    expect(result, isA<Ok>());
    final absent = await controller.request('one', (_) async => fail('Không còn chuyến'));
    expect(((absent as Err).failure as ApiFailure).code, 'TRIP_NOT_FOUND');
    expect(refreshes, 2);
  });
  test('dừng khi trang tiếp rỗng, sai offset hoặc lặp ID', () async {
    for (final page in [
      const TripListResult(
        items: [],
        pagination: (limit: 1, offset: 1, total: 2),
        counts: (past: 2, ongoing: 0, upcoming: 0),
      ),
      const TripListResult(
        items: [_owner],
        pagination: (limit: 1, offset: 0, total: 2),
        counts: (past: 2, ongoing: 0, upcoming: 0),
      ),
      const TripListResult(
        items: [_owner],
        pagination: (limit: 1, offset: 1, total: 2),
        counts: (past: 2, ongoing: 0, upcoming: 0),
      ),
    ]) {
      final repo = _BrokenPage(page);
      await expectLater(loadTrips(repo, limit: 1), throwsA(isA<ServerFailure>()));
      expect(repo.calls, 2);
    }
  });
  test('chỉ xác nhận một lần, lỗi xoá giữ chuyến', () async {
    var scenario = MockScenario.normal;
    final store = FakeTripManageRepository(seed: const [_owner], scenario: () => scenario);
    var refreshes = 0;
    final controller = TripDeletionController(store, () => refreshes++);
    final confirmation = Completer<bool>();
    final first = controller.request('one', (_) => confirmation.future);
    expect(await controller.request('one', (_) async => true), isNull);
    confirmation.complete(false);
    expect(await first, isNull);
    final failed = await controller.request('one', (_) async {
      scenario = MockScenario.offline;
      return true;
    });
    expect((failed as Err).failure, isA<OfflineFailure>());
    scenario = MockScenario.normal;
    expect((await loadTrips(store)).items.single.id, 'one');
    expect(await controller.request('one', (_) async => true), isA<Ok<DeletedTrip>>());
    expect(refreshes, 1);
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  test('getEnvelope giữ counts, pagination và ánh xạ lỗi', () async {
    var response = _body('{"success":true,"data":[],"counts":{"past":0},"pagination":{"total":0}}', 200);
    final client = _client((_) => response);
    addTearDown(client.close);
    final page = (await client.getEnvelope('/trips') as Ok).value;
    expect(page['counts']['past'], 0);
    expect(page['pagination']['total'], 0);
    response = _body('{"success":false,"error":{"code":"TRIP_NOT_OWNER","messageVi":"Chỉ chủ chuyến"}}', 403);
    expect(((await client.getEnvelope('/trips') as Err).failure as ApiFailure).code, 'TRIP_NOT_OWNER');
    response = _body('bad', 200);
    expect((await client.getEnvelope('/trips') as Err).failure, isA<ServerFailure>());
  });
  final loader = FixtureLoader(rootBundle, Duration.zero);
  FakeTripManageRepository repo(String token) =>
      FakeTripManageRepository(loader: loader, tokens: StaticAccessTokenSource(token));
  test('phân trang, phân quyền và xoá đúng một lần', () async {
    final store = repo('mock:user-a');
    final page = await loadTrips(store, limit: 1);
    expect(page.items, hasLength(3));
    final id = page.items.first.id;
    expect(
      (await store.fetchTrips(phase: TripPhase.past) as Ok<TripListResult>).value.items.single.phase,
      TripPhase.past,
    );
    final editor = repo('mock:editor');
    expect(((await editor.fetchDeletionPreview(id) as Err).failure as ApiFailure).code, 'TRIP_NOT_OWNER');
    expect(await store.deleteTrip(id), isA<Ok<DeletedTrip>>());
    expect(((await store.deleteTrip(id) as Err).failure as ApiFailure).code, 'TRIP_NOT_FOUND');
    expect((await loadTrips(store)).items, hasLength(2));
    expect((await loadTrips(repo('mock:pending'))).items.single.isPending, isTrue);
  });
  test('kịch bản dữ liệu giả', () async {
    for (final scenario in MockScenario.values.skip(1)) {
      final result = await FakeTripManageRepository(scenario: () => scenario).fetchTrips();
      if (scenario == MockScenario.empty) {
        expect((result as Ok<TripListResult>).value.items, isEmpty);
      } else {
        expect((result as Err).failure.runtimeType, scenarioFailure(scenario).runtimeType);
      }
    }
  });

  // TASK-019 · TC-08: staging không trả counts và sắp theo updatedAt, nên loadTrips tự tính trên mọi trang.
  test('loadTrips tính counts từ mọi trang và sắp nhóm theo ngày', () async {
    TripSummary trip(String id, TripPhase phase, String start, String end) => TripSummary(
      id: id,
      phase: phase,
      startDate: start,
      endDate: end,
      membership: const TripMembership(status: MembershipStatus.active),
      myRole: TripRole.owner,
    );
    String day(int i) => (i % 27 + 1).toString().padLeft(2, '0');
    // Thứ tự máy chủ (updatedAt giảm): xen kẽ các nhóm, 60 chuyến chia hai trang.
    final all = [
      for (var i = 0; i < 60; i++)
        switch (i % 3) {
          0 => trip('past-$i', TripPhase.past, '2026-01-${day(i)}', '2026-02-${day(i)}'),
          1 => trip('next-$i', TripPhase.upcoming, '2027-03-${day(i)}', '2027-04-01'),
          _ => trip('now-$i', TripPhase.ongoing, '2026-12-20', '2026-12-25'),
        },
    ];
    final paged = _PagedRepo(all);

    final result = await loadTrips(paged);

    expect(paged.calls, 2);
    expect(result.items, hasLength(60));
    expect(result.counts, (ongoing: 20, upcoming: 20, past: 20));
    final order = result.items.map((t) => t.phase).toList();
    expect(order.take(20).every((p) => p == TripPhase.ongoing), isTrue);
    expect(order.skip(20).take(20).every((p) => p == TripPhase.upcoming), isTrue);
    expect(order.skip(40).every((p) => p == TripPhase.past), isTrue);
    final upcoming = result.items.where((t) => t.phase == TripPhase.upcoming).map((t) => t.startDate!).toList();
    expect(upcoming, [...upcoming]..sort());
    final past = result.items.where((t) => t.phase == TripPhase.past).map((t) => t.endDate!).toList();
    expect(past, [...past]..sort((a, b) => b.compareTo(a)));
  });
}

/// Repository trả đúng trang theo `limit`/`offset`, `counts` cố ý sai để chứng minh loadTrips không tin nó.
class _PagedRepo implements TripManageRepository {
  _PagedRepo(this.all);
  final List<TripSummary> all;
  int calls = 0;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    calls++;
    final size = limit.clamp(1, 50);
    return Ok(
      TripListResult(
        items: all.skip(offset).take(size).toList(),
        counts: (ongoing: 0, upcoming: 0, past: 0),
        pagination: (limit: size, offset: offset, total: all.length),
      ),
    );
  }

  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) => throw UnimplementedError();

  @override
  Future<Result<TripDeletionPreview>> fetchDeletionPreview(String tripId) => throw UnimplementedError();

  @override
  Future<Result<DeletedTrip>> deleteTrip(String tripId) => throw UnimplementedError();
}
