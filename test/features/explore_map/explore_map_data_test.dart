// TASK-133 · TC-T133-1, 2, 4, 5, 6: đọc nơi của một thành phố, thứ tự phổ biến và khung nhìn.
// TASK-134 · TC-T134-18: ảnh bìa.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/explore_map/data/explore_map_api.dart';
import 'package:travel_connect/features/explore_map/data/remote_explore_map_repository.dart';
import 'package:travel_connect/features/explore_map/domain/explore_map_repository.dart';
import 'package:travel_connect/features/explore_map/domain/explore_place.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.body, this.status);
  final Object body;
  final int status;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(RemoteExploreMapRepository, _Adapter) _repo(Object body, {int status = 200}) {
  final adapter = _Adapter(body, status);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteExploreMapRepository(api: ExploreMapApi(client)), adapter);
}

Map<String, Object?> _row(String id, {String type = 'dining', String? name = 'Quán'}) => {
  'id': id,
  'destinationId': 'd1',
  'type': type,
  'name': ?name,
  'address': '12 Trần Phú',
  'category': null,
  'diningCategory': 'cafe',
  'coordinates': {'lat': 16.06, 'lng': 108.22},
  'rating': 4.5,
  'ratingCount': 120,
  'coverPhoto': {'url': 'https://img.example.com/a.jpg', 'width': 320, 'height': 320, 'author': 'A'},
  'fieldLa': 1,
};

Object _page(List<Object?> rows, {int total = 1}) => {
  'success': true,
  'data': rows,
  'pagination': {'limit': 50, 'offset': 0, 'total': total},
};

ExplorePlace _place(String id, int? count) =>
    ExplorePlace(id: id, kind: ExplorePlaceKind.dining, name: id, ratingCount: count);

void main() {
  test('TC-T133-1: đúng đường dẫn, loại, trang; đọc total', () async {
    final (repo, adapter) = _repo(_page([_row('a')], total: 120));

    final first = (await repo.fetchPlaces('d1', ExplorePlaceKind.dining) as Ok<ExplorePlacePage>).value;
    await repo.fetchPlaces('d1', ExplorePlaceKind.attraction, offset: 50);

    expect(adapter.requests.first.path, '/api/app/v1/place/destinations/d1/places');
    expect(adapter.requests.first.queryParameters, {'type': 'dining', 'limit': 50, 'offset': 0});
    expect(adapter.requests.last.queryParameters, {'type': 'attraction', 'limit': 50, 'offset': 50});
    expect(first.total, 120);
    final place = first.items.single;
    expect((place.name, place.address, place.diningCategory), ('Quán', '12 Trần Phú', 'cafe'));
    expect(place.position, const MapLatLng(16.06, 108.22));
    expect((place.rating, place.ratingCount), (4.5, 120));
  });

  test('TC-T133-2: mục hỏng, sai loại bị bỏ riêng; field thiếu là null', () async {
    final (repo, _) = _repo(_page([
      _row('a'),
      _row('hong', name: null),
      _row('la', type: 'lodging'),
      {..._row('b'), 'coordinates': null, 'rating': null, 'address': null},
    ]));

    final items = (await repo.fetchPlaces('d1', ExplorePlaceKind.dining) as Ok<ExplorePlacePage>).value.items;

    expect([for (final p in items) p.id], ['a', 'b']);
    expect((items.last.position, items.last.rating, items.last.address), (null, null, null));
  });

  test('TC-T134-18: chỉ nhận ảnh https có tác giả; ảnh hỏng thì bỏ riêng ảnh', () async {
    const good = {'url': 'https://img.example.com/a.jpg', 'width': 320, 'height': 200, 'author': 'A'};
    final (repo, _) = _repo(_page([
      {..._row('co-anh'), 'coverPhoto': good},
      {..._row('vang')}..remove('coverPhoto'),
      {..._row('null'), 'coverPhoto': null},
      {..._row('http'), 'coverPhoto': {...good, 'url': 'http://img.example.com/a.jpg'}},
      {..._row('khong-may-chu'), 'coverPhoto': {...good, 'url': 'https:///a.jpg'}},
      {..._row('thieu-tac-gia'), 'coverPhoto': {...good, 'author': ' '}},
      {..._row('rong-0'), 'coverPhoto': {...good, 'width': 0}},
      {..._row('cao-0'), 'coverPhoto': {...good, 'height': 0}},
      {..._row('sai-kieu'), 'coverPhoto': 'a.jpg'},
      {..._row('thieu-url'), 'coverPhoto': {'author': 'A'}},
    ]));

    final items = (await repo.fetchPlaces('d1', ExplorePlaceKind.dining) as Ok<ExplorePlacePage>).value.items;

    expect(items, hasLength(10));
    expect(items.first.photoUrl, Uri.parse('https://img.example.com/a.jpg'));
    expect([for (final p in items.skip(1)) p.photoUrl], everyElement(isNull));
  });

  test('TC-T133-4: lỗi contract giữ mã, sai hình dạng là lỗi máy chủ', () async {
    final (missing, _) = _repo({
      'success': false,
      'error': {
        'code': 'PLACE_DESTINATION_NOT_FOUND',
        'messageVi': 'Không tìm thấy điểm đến.',
        'messageEn': 'Destination not found.',
      },
    }, status: 404);
    final failure = (await missing.fetchPlaces('d1', ExplorePlaceKind.dining) as Err).failure;
    expect((failure as ApiFailure).code, 'PLACE_DESTINATION_NOT_FOUND');

    final (broken, _) = _repo({'success': true, 'data': {'a': 1}});
    expect((await broken.fetchPlaces('d1', ExplorePlaceKind.dining) as Err).failure, isA<ServerFailure>());
  });

  test('TC-T133-5: nhiều lượt đánh giá trước, thiếu ở cuối, bằng nhau giữ thứ tự', () {
    final sorted = sortByPopularity([_place('a', 10), _place('b', null), _place('c', 300), _place('d', 10)]);
    expect([for (final p in sorted) p.id], ['c', 'a', 'd', 'b']);
  });

  test('TC-T133-6: khung nhìn bỏ nơi quá xa, một điểm thì giữ điểm đó', () {
    const near = [
      MapLatLng(16.060, 108.220),
      MapLatLng(16.065, 108.225),
      MapLatLng(16.050, 108.210),
      MapLatLng(16.070, 108.230),
      MapLatLng(16.055, 108.215),
    ];
    const far = MapLatLng(15.12, 108.80);
    expect(framePoints([...near, far]), near);
    expect(framePoints(const [far]), const [far]);
    expect(framePoints(const []), isEmpty);
  });
}
