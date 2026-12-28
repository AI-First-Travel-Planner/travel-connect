// TASK-148 · TC-T148-1 đến 5: đọc, lưu, bỏ lưu nơi và đọc lịch trình đã lưu qua community-api v0.1.3 §2.10.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/saved/data/remote_saved_repository.dart';
import 'package:travel_connect/core/shared/saved/data/saved_api.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

ResponseBody _page(List<Object?> data, {required int total, int offset = 0}) => _json({
      'success': true,
      'data': data,
      'pagination': {'limit': 50, 'offset': offset, 'total': total},
    });

ResponseBody _error(int status, String code, String messageVi) => _json({
      'success': false,
      'error': {'code': code, 'messageVi': messageVi},
    }, status: status);

(RemoteSavedRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteSavedRepository(SavedApi(client)), adapter);
}

Map<String, Object?> _place(String id, {String? address = 'Đà Nẵng', String type = 'attraction'}) => {
      'id': id,
      'type': type,
      'name': 'Nơi $id',
      'address': address,
      'category': 'beach',
      'diningCategory': null,
      // Field ngoài phần app đọc (§5): bỏ qua.
      'coordinates': {'lat': 16.06, 'lng': 108.24},
      'rating': 4.5,
    };

Map<String, Object?> _placeItem(String id, {String? note, String savedAt = '2026-12-20T03:00:00Z', String? address}) =>
    {'kind': 'place', 'savedAt': savedAt, 'note': note, 'place': _place(id, address: address), 'sharedTrip': null};

Map<String, Object?> _tripItem(String id) => {
      'kind': 'shared_trip',
      'savedAt': '2026-12-21T03:00:00Z',
      'note': null,
      'place': null,
      'sharedTrip': {
        'id': id,
        'author': {'accountId': 'a1', 'displayName': 'Thu Hà', 'username': 'thuha', 'isFollowing': false},
        'destinations': [
          {'id': 'd1', 'name': 'Hội An'},
          {'id': 'd2', 'name': 'Đà Nẵng'},
        ],
        'dayCount': 3,
        'activityCount': 9,
        'isSaved': true,
        'updatedAt': '2026-12-20T03:00:00Z',
      },
    };

const _base = 'https://api.example.com/api/app/v1/community';

void main() {
  group('fetchPlaces', () {
    test('TC-T148-1 · gọi kind=place, limit 50, đọc tên, địa chỉ null và ghi chú', () async {
      final (repo, adapter) = _repo((_) => _page([_placeItem('p1', note: 'Đi buổi sáng')], total: 1));

      final page = (await repo.fetchPlaces(limit: 50, offset: 0) as Ok<CommunityPage>).value;

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.path, '/api/app/v1/community/me/saved');
      expect(request.queryParameters, {'kind': 'place', 'limit': 50, 'offset': 0});
      expect(page.total, 1);
      final place = page.items.single;
      expect(place.id, 'p1');
      expect(place.name, 'Nơi p1');
      expect(place.address, isNull);
      expect(place.note, 'Đi buổi sáng');
      expect(place.type, 'attraction');
      expect(place.category, 'beach');
      expect(place.savedAt, DateTime.utc(2026, 12, 20, 3));
    });

    test('gửi offset theo trang', () async {
      final (repo, adapter) = _repo((_) => _page(const [], total: 60, offset: 50));

      await repo.fetchPlaces(limit: 50, offset: 50);

      expect(adapter.requests.single.queryParameters, {'kind': 'place', 'limit': 50, 'offset': 50});
    });

    test('TC-T148-3 · bỏ mục kind lạ và mục place null, không ném lỗi', () async {
      final (repo, _) = _repo((_) => _page([
            {'kind': 'check_in', 'savedAt': '2026-12-20T03:00:00Z'},
            {'kind': 'place', 'savedAt': '2026-12-20T03:00:00Z', 'place': null},
            _placeItem('p2'),
          ], total: 3));

      final page = (await repo.fetchPlaces(limit: 50, offset: 0) as Ok<CommunityPage>).value;

      expect([for (final p in page.items) p.id], ['p2']);
      expect(page.total, 3);
    });

    test('sai hình dạng contract thì trả ServerFailure', () async {
      final (repo, _) = _repo((_) => _json({'success': true, 'data': 'x'}));

      final result = await repo.fetchPlaces(limit: 50, offset: 0);

      expect((result as Err).failure, isA<ServerFailure>());
    });

    test('lỗi máy chủ trả ApiFailure theo code', () async {
      final (repo, _) = _repo((_) => _error(422, 'COMMON_VALIDATION_FAILED', 'Dữ liệu chưa hợp lệ.'));

      final result = await repo.fetchPlaces(limit: 50, offset: 0);

      expect(((result as Err).failure as ApiFailure).code, 'COMMON_VALIDATION_FAILED');
    });
  });

  group('fetchTrips', () {
    test('gọi kind=shared_trip, limit 20, đọc điểm đến và người đăng', () async {
      final (repo, adapter) = _repo((_) => _page([_tripItem('t1')], total: 25));

      final page = (await repo.fetchTrips(limit: 20, offset: 0) as Ok<CommunityPage>).value;

      expect(adapter.requests.single.queryParameters, {'kind': 'shared_trip', 'limit': 20, 'offset': 0});
      expect(page.total, 25);
      final trip = page.items.single.post as SharedTripPost;
      expect(trip.id, 't1');
      expect(trip.trip.destinationNames, ['Hội An', 'Đà Nẵng']);
      expect(trip.author.displayName, 'Thu Hà');
      expect(trip.isSaved, isTrue);
    });

    test('bỏ mục sharedTrip null', () async {
      final (repo, _) = _repo((_) => _page([
            {'kind': 'shared_trip', 'savedAt': '2026-12-21T03:00:00Z', 'sharedTrip': null},
          ], total: 1));

      final page = (await repo.fetchTrips(limit: 20, offset: 0) as Ok<CommunityPage>).value;

      expect(page.items, isEmpty);
    });
  });

  group('savePlace', () {
    test('TC-T148-4 · PUT nơi, ghi chú đã cắt khoảng trắng hai đầu, không gửi Idempotency-Key', () async {
      final (repo, adapter) = _repo((_) => _json({'success': true, 'data': _placeItem('p1', note: 'Món nên thử')}));

      final result = await repo.savePlace('p1', '  Món nên thử  ');

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.uri.toString(), '$_base/me/saved/places/p1');
      expect(request.data, {'note': 'Món nên thử'});
      expect(request.headers.containsKey('Idempotency-Key'), isFalse);
      final saved = (result as Ok).value;
      expect(saved.id, 'p1');
      expect(saved.note, 'Món nên thử');
    });

    test('TC-T148-5 · ghi chú chỉ có khoảng trắng thì body không có note', () async {
      final (repo, adapter) = _repo((_) => _json({'success': true, 'data': _placeItem('p1')}));

      await repo.savePlace('p1', '   ');

      expect((adapter.requests.single.data as Map).containsKey('note'), isFalse);
    });

    test('không có ghi chú thì body không có note', () async {
      final (repo, adapter) = _repo((_) => _json({'success': true, 'data': _placeItem('p1')}));

      await repo.savePlace('p1', null);

      expect((adapter.requests.single.data as Map).containsKey('note'), isFalse);
    });

    test('mã nơi được mã hoá trong đường dẫn', () async {
      final (repo, adapter) = _repo((_) => _json({'success': true, 'data': _placeItem('p 1')}));

      await repo.savePlace('p 1', null);

      expect(adapter.requests.single.uri.toString(), '$_base/me/saved/places/p%201');
    });

    test('404 COMMUNITY_PLACE_NOT_FOUND trả ApiFailure kèm câu của máy chủ', () async {
      final (repo, _) = _repo((_) => _error(404, 'COMMUNITY_PLACE_NOT_FOUND', 'Không tìm thấy địa điểm.'));

      final failure = (await repo.savePlace('p1', null) as Err).failure as ApiFailure;

      expect(failure.code, 'COMMUNITY_PLACE_NOT_FOUND');
      expect(failure.displayMessage, 'Không tìm thấy địa điểm.');
    });
  });

  group('unsavePlace', () {
    test('DELETE nơi, không đọc body', () async {
      final (repo, adapter) = _repo((_) => _json({'success': true, 'data': {'isSaved': false}}));

      final result = await repo.unsavePlace('p1');

      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.uri.toString(), '$_base/me/saved/places/p1');
      expect(result, isA<Ok<void>>());
    });

    test('DELETE trả data null vẫn là xong', () async {
      final (repo, _) = _repo((_) => _json({'success': true, 'data': null}));

      expect(await repo.unsavePlace('p1'), isA<Ok<void>>());
    });
  });
}
