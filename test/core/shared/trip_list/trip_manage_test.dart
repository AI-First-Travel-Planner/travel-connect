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

ApiClient _client(ResponseBody Function(RequestOptions) handler) => ApiClient(
  baseUrl: 'https://api.test',
  tokens: StaticAccessTokenSource(null),
  adapter: _Adapter(handler),
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('getEnvelope giữ counts, pagination và ánh xạ lỗi', () async {
    var response = _body(
      '{"success":true,"data":[],"counts":{"past":0},"pagination":{"total":0}}',
      200,
    );
    final client = _client((_) => response);
    addTearDown(client.close);
    final page = (await client.getEnvelope('/trips') as Ok).value;
    expect(page['counts']['past'], 0);
    expect(page['pagination']['total'], 0);
    response = _body(
      '{"success":false,"error":{"code":"TRIP_NOT_OWNER","messageVi":"Chỉ chủ chuyến"}}',
      403,
    );
    expect(
      ((await client.getEnvelope('/trips') as Err).failure as ApiFailure).code,
      'TRIP_NOT_OWNER',
    );
    response = _body('bad', 200);
    expect(
      (await client.getEnvelope('/trips') as Err).failure,
      isA<ServerFailure>(),
    );
  });
  final loader = FixtureLoader(rootBundle, Duration.zero);
  FakeTripManageRepository repo(String token) => FakeTripManageRepository(
    loader: loader,
    tokens: StaticAccessTokenSource(token),
  );
  test('phân trang, phân quyền và xoá đúng một lần', () async {
    final store = repo('mock:user-a');
    final page = await loadTrips(store, limit: 1);
    expect(page.items, hasLength(3));
    final id = page.items.first.id;
    expect(
      (await store.fetchTrips(
        phase: TripPhase.past,
      ) as Ok<TripListResult>).value.items.single.phase,
      TripPhase.past,
    );
    final editor = repo('mock:editor');
    expect(
      ((await editor.fetchDeletionPreview(id) as Err).failure as ApiFailure)
          .code,
      'TRIP_NOT_OWNER',
    );
    expect(await store.deleteTrip(id), isA<Ok<DeletedTrip>>());
    expect(
      ((await store.deleteTrip(id) as Err).failure as ApiFailure).code,
      'TRIP_NOT_FOUND',
    );
    expect((await loadTrips(store)).items, hasLength(2));
    expect(
      (await loadTrips(repo('mock:pending'))).items.single.isPending,
      isTrue,
    );
  });
  test('kịch bản dữ liệu giả', () async {
    for (final scenario in MockScenario.values.skip(1)) {
      final result = await FakeTripManageRepository(scenario: () => scenario)
          .fetchTrips();
      if (scenario == MockScenario.empty) {
        expect((result as Ok<TripListResult>).value.items, isEmpty);
      } else {
        expect(
          (result as Err).failure.runtimeType,
          scenarioFailure(scenario).runtimeType,
        );
      }
    }
  });
}
