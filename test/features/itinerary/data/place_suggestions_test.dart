// RD-63 dải gợi ý (journal 2026-12-29-rd-63-dai-goi-y): đọc nơi quanh mốc và nơi của điểm đến (place-api v0.4 §2.1, §2.3,
// §3.6, §3.7), chọn nguồn khi không có mốc.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_api.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/place_suggestions.dart';
import 'package:travel_connect/features/itinerary/state/day_suggestions_controller.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.data);
  final Object data;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({'success': true, 'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(RemoteItineraryRepository, _Adapter) _repo(Object data) {
  final adapter = _Adapter(data);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteItineraryRepository(api: ItineraryApi(client)), adapter);
}

Map<String, Object?> _place(String id, {Object? photo}) => {
  'id': id,
  'destinationId': 'd1',
  'type': 'dining',
  'name': 'Quán $id',
  'coverPhoto': photo,
};

class _Source implements PlaceSuggestionRepository {
  _Source({this.around = const Ok([]), this.all = const Ok([])});
  final Result<List<SuggestedPlace>> around;
  final Result<List<SuggestedPlace>> all;
  final calls = <String>[];

  @override
  Future<Result<List<SuggestedPlace>>> nearPlace(String placeId, ActivityKind type) async {
    calls.add('near:$placeId:${type.name}');
    return around;
  }

  @override
  Future<Result<List<SuggestedPlace>>> inDestination(String destinationId, ActivityKind type) async {
    calls.add('all:$destinationId:${type.name}');
    return all;
  }
}

SuggestedPlace _suggested(String id) => SuggestedPlace(
  place: ActivityPlace(
    id: id,
    origin: PlaceOrigin.unknown,
    type: ActivityKind.dining,
    name: id,
    destinationId: 'd1',
    openingHours: const OpeningHours(status: DataStatus.unknown),
    price: const PlacePrice(status: DataStatus.unknown),
  ),
);

void main() {
  test('AC-1: nơi quanh mốc đọc đúng route, loại, khoảng cách; mục hỏng bị bỏ', () async {
    final (repo, adapter) = _repo([
      {'place': _place('a'), 'distanceMeters': 277},
      {'place': {'id': 'hỏng'}, 'distanceMeters': 300},
      {'place': _place('b'), 'distanceMeters': 1200},
    ]);

    final places = (await repo.nearPlace('p1', ActivityKind.dining) as Ok<List<SuggestedPlace>>).value;

    expect([for (final p in places) (p.place.id, p.distanceMeters)], [('a', 277), ('b', 1200)]);
    final request = adapter.requests.single;
    expect(request.uri.path, '/api/app/v1/place/places/p1/nearby');
    expect(request.uri.queryParameters, {'type': 'dining', 'limit': '30', 'offset': '0'});
  });

  test('AC-2: nơi của điểm đến không có khoảng cách', () async {
    final (repo, adapter) = _repo([_place('a')]);

    final place = (await repo.inDestination('d1', ActivityKind.attraction) as Ok<List<SuggestedPlace>>).value.single;

    expect((place.place.id, place.distanceMeters), ('a', null));
    expect(adapter.requests.single.uri.path, '/api/app/v1/place/destinations/d1/places');
    expect(adapter.requests.single.uri.queryParameters['type'], 'attraction');
  });

  test('AC-3: chỉ nhận ảnh https có tác giả để ghi công; ảnh thiếu hoặc sai dạng là không có ảnh, nơi vẫn còn', () async {
    final (repo, _) = _repo([
      _place('a', photo: {'url': 'https://cdn.example.com/a.jpg', 'author': 'Hiên'}),
      _place('b', photo: {'url': 'http://cdn.example.com/b.jpg', 'author': 'Hiên'}),
      _place('c', photo: 'sai'),
      _place('d'),
      _place('e', photo: {'url': 'https://cdn.example.com/e.jpg', 'author': ' '}),
      _place('g', photo: {'url': 'https://cdn.example.com/g.jpg'}),
    ]);

    final places = (await repo.inDestination('d1', ActivityKind.dining) as Ok<List<SuggestedPlace>>).value;

    expect([for (final p in places) p.photoUrl?.host], ['cdn.example.com', null, null, null, null, null]);
  });

  group('chọn nguồn', () {
    Future<PlaceSuggestions> read(_Source source, String? anchorId) {
      final container = ProviderContainer(overrides: [placeSuggestionRepositoryProvider.overrideWithValue(source)]);
      addTearDown(container.dispose);
      final query = (destinationId: 'd1', anchorId: anchorId, type: ActivityKind.dining);
      container.listen(placeSuggestionsProvider(query), (_, _) {});
      return container.read(placeSuggestionsProvider(query).future);
    }

    test('AC-1: có mốc và quanh mốc có nơi → chỉ hỏi quanh mốc', () async {
      final source = _Source(around: Ok([_suggested('a')]), all: Ok([_suggested('z')]));
      final result = await read(source, 'p1');
      expect((result.places.single.place.id, result.nearAnchor), ('a', true));
      expect(source.calls, ['near:p1:dining']);
    });

    test('AC-2: không có mốc → hỏi cả điểm đến', () async {
      final source = _Source(all: Ok([_suggested('z')]));
      final result = await read(source, null);
      expect((result.places.single.place.id, result.nearAnchor), ('z', false));
      expect(source.calls, ['all:d1:dining']);
    });

    test('AC-2: quanh mốc rỗng hoặc lỗi → lấy cả điểm đến', () async {
      for (final around in <Result<List<SuggestedPlace>>>[const Ok([]), const Err(ServerFailure())]) {
        final result = await read(_Source(around: around, all: Ok([_suggested('z')])), 'p1');
        expect((result.places.single.place.id, result.nearAnchor), ('z', false));
      }
    });

    test('AC-6: cả hai lỗi → rỗng, không ném lỗi', () async {
      final result = await read(_Source(around: const Err(ServerFailure()), all: const Err(ServerFailure())), 'p1');
      expect(result.places, isEmpty);
    });
  });
}
