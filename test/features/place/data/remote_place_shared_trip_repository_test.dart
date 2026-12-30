// TASK-185 · TC-T185-1, 2, 16: đọc lịch trình công khai có ghé nơi này qua community-api §2.11.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/place/data/place_shared_trip_api.dart';
import 'package:travel_connect/features/place/data/remote_place_shared_trip_repository.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.body);
  final Object body;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(RemotePlaceSharedTripRepository, _Adapter) _repo(Object body) {
  final adapter = _Adapter(body);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemotePlaceSharedTripRepository(api: PlaceSharedTripApi(client)), adapter);
}

Map<String, Object?> _trip(String id, {bool isMine = false}) => {
  'id': id,
  'author': {'accountId': 'a1', 'displayName': 'Minh Anh', 'username': null, 'avatar': null, 'isFollowing': false},
  'isMine': isMine,
  'level': 'public',
  'destinations': [
    {'id': 'd1', 'name': 'Đà Nẵng'},
    {'id': 'd2', 'name': 'Hội An'},
  ],
  'dayCount': 3,
  'activityCount': 9,
  'publishedAt': '2026-12-01T00:00:00Z',
  'updatedAt': '2026-12-02T00:00:00Z',
};

Map<String, Object?> _body(List<Object?> rows, {int? total}) => {
  'success': true,
  'data': rows,
  if (total != null) 'pagination': {'limit': 20, 'offset': 0, 'total': total},
};

void main() {
  test('TC-T185-1 · trang đầu: đúng đường dẫn, đủ chuyến và total', () async {
    final (repo, adapter) = _repo(_body([_trip('t1'), _trip('t2', isMine: true)], total: 2));

    final page = ((await repo.fetch('p1', limit: 20, offset: 0)) as Ok<CommunityPage<SharedTripSummary>>).value;

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/app/v1/community/places/p1/shared-trips');
    expect(request.queryParameters, {'limit': 20, 'offset': 0});
    expect(page.total, 2);
    expect(page.items.map((t) => t.id), ['t1', 't2']);
    expect(page.items.first.destinationNames, ['Đà Nẵng', 'Hội An']);
    expect(page.items.first.author.displayName, 'Minh Anh');
    expect(page.items.first.dayCount, 3);
    expect(page.items.map((t) => t.isMine), [false, true]);
  });

  test('TC-T185-2 · thiếu pagination: lỗi máy chủ, không ném ngoại lệ', () async {
    final (repo, _) = _repo(_body([_trip('t1')]));

    expect(((await repo.fetch('p1', limit: 20, offset: 0)) as Err).failure, isA<ServerFailure>());
  });

  test('TC-T185-16 · một mục thiếu dayCount: bỏ riêng mục đó', () async {
    final (repo, _) = _repo(_body([_trip('t1')..remove('dayCount'), _trip('t2')], total: 2));

    final page = ((await repo.fetch('p1', limit: 20, offset: 0)) as Ok<CommunityPage<SharedTripSummary>>).value;

    expect(page.items.map((t) => t.id), ['t2']);
    expect(page.total, 2);
  });

  test('cả trang sai hình dạng: là lỗi, không phải trang rỗng', () async {
    final (repo, _) = _repo(_body([_trip('t1')..remove('dayCount'), 'lạ'], total: 2));

    expect(((await repo.fetch('p1', limit: 20, offset: 0)) as Err).failure, isA<ServerFailure>());
  });
}
