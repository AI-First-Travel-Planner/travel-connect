// TASK-191 · TC-T191-1 → 4, 22: gợi ý nơi check-in qua community-api v0.3 §2.12.
// TASK-192 · TC-T192-1, 2: đăng bài.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/checkin/data/checkin_api.dart';
import 'package:travel_connect/features/checkin/data/remote_checkin_repository.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';

class _Server implements HttpClientAdapter {
  _Server(this.data);

  final Map<String, Object?> data;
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

Map<String, Object?> _place(String id, {String type = 'dining', String? address = '1 Bạch Đằng', int? distance = 180}) => {
  'placeId': id,
  'name': 'Nơi $id',
  'type': type,
  'address': address,
  'destinationId': 'd1',
  'destinationName': 'Đà Nẵng',
  'distanceMeters': distance,
  'tripId': null,
  'activityId': null,
};

(CheckinRepository, _Server) _repo({
  List<Object?> today = const [],
  List<Object?> nearby = const [],
  List<Object?> found = const [],
}) => _repoWith({'todayPlaces': today, 'nearbyPlaces': nearby, 'searchResults': found});

(CheckinRepository, _Server) _repoWith(Map<String, Object?> data) {
  final server = _Server(data);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: const StaticAccessTokenSource('t'), adapter: server);
  addTearDown(client.close);
  return (RemoteCheckinRepository(CheckinApi(client)), server);
}

void main() {
  test('TC-T191-1: gợi ý gửi vị trí làm tròn 4 chữ số, limit 6, không q, không Idempotency-Key', () async {
    final (repo, server) = _repo(today: [_place('a')], nearby: [_place('b', type: 'lodging')]);
    final result = await repo.suggestPlaces(near: const GeoPoint(16.054407, 108.202167));
    final request = server.requests.single;
    expect((request.method, request.path), ('POST', '/api/app/v1/community/checkin/place-suggestions'));
    expect(request.data, {
      'location': {'lat': 16.0544, 'lng': 108.2022},
      'limit': 6,
    });
    expect(request.headers.keys.map((k) => k.toLowerCase()), isNot(contains('idempotency-key')));

    final value = (result as Ok<CheckinSuggestions>).value;
    final place = value.today.single;
    expect((place.id, place.name, place.type), ('a', 'Nơi a', CheckinPlaceType.dining));
    expect((place.address, place.destinationName, place.distanceMeters), ('1 Bạch Đằng', 'Đà Nẵng', 180));
    expect(value.nearby.single.type, CheckinPlaceType.lodging);
  });

  test('TC-T191-2: tìm khi không có vị trí', () async {
    final (repo, server) = _repo(found: [_place('a', type: 'attraction')]);
    final result = await repo.searchPlaces(' mì quảng ');
    expect(server.requests.single.data, {'q': 'mì quảng', 'limit': 8});
    expect((result as Ok<List<CheckinPlace>>).value.single.type, CheckinPlaceType.attraction);
  });

  test('tìm khi có vị trí thì gửi kèm để có khoảng cách', () async {
    final (repo, server) = _repo();
    await repo.searchPlaces('mì', near: const GeoPoint(16.05441, 108.20217));
    expect(server.requests.single.data, {
      'location': {'lat': 16.0544, 'lng': 108.2022},
      'q': 'mì',
      'limit': 8,
    });
  });

  test('TC-T191-3: thiếu địa chỉ, khoảng cách thì giữ null; loại lạ không làm hỏng danh sách', () async {
    final (repo, _) = _repo(nearby: [_place('a', type: 'spa', address: null, distance: null)]);
    final place = ((await repo.suggestPlaces()) as Ok<CheckinSuggestions>).value.nearby.single;
    expect((place.address, place.distanceMeters, place.type), (null, null, CheckinPlaceType.other));
  });

  test('TC-T191-4: thiếu nearbyPlaces thì là lỗi máy chủ', () async {
    final (repo, _) = _repoWith({'todayPlaces': <Object?>[], 'searchResults': <Object?>[]});
    expect((await repo.suggestPlaces() as Err).failure, isA<ServerFailure>());
  });

  test('TC-T191-22: khoảng cách', () {
    expect(
      [for (final meters in [0, 180, 990, 1000, 1240, 1250, 12340]) formatCheckinDistance(meters)],
      ['0 m', '180 m', '990 m', '1,0 km', '1,2 km', '1,3 km', '12,3 km'],
    );
  });

  test('TC-T192-1: đăng đủ field; phản hồi có field lạ vẫn đọc được mã bài', () async {
    final (repo, server) = _repoWith({'id': 'bai-1', 'photos': 'kiểu lạ'});
    final result = await repo.createPost(
      CheckinDraft(
        placeId: 'p1',
        mediaIds: const ['m2', 'm1'],
        story: '**Ngon**',
        ratings: const {CheckinAspect.food: 5, CheckinAspect.price: 4},
        costVnd: 60000,
        visibility: PostVisibility.followers,
        visitedOn: DateTime.utc(2026, 12, 3),
        location: const GeoPoint(16.054407, 108.202167),
      ),
      idempotencyKey: 'khoa-1',
    );
    final request = server.requests.single;
    expect((request.method, request.path), ('POST', '/api/app/v1/community/posts'));
    expect(request.data, {
      'placeId': 'p1',
      'mediaIds': ['m2', 'm1'],
      'story': '**Ngon**',
      'ratings': {'food': 5, 'price': 4, 'space': null, 'service': null},
      'costVnd': 60000,
      'visibility': 'followers',
      'visitedOn': '2026-12-03',
      'location': {'lat': 16.0544, 'lng': 108.2022},
    });
    expect(request.headers['Idempotency-Key'], 'khoa-1');
    expect((result as Ok<String>).value, 'bai-1');
  });

  test('TC-T192-2: chỉ có ảnh, nơi, ngày', () async {
    final (repo, server) = _repoWith({'id': 'bai-1'});
    await repo.createPost(
      CheckinDraft(
        placeId: 'p1',
        mediaIds: const ['m1'],
        visibility: PostVisibility.private,
        visitedOn: DateTime.utc(2026, 12, 30),
      ),
      idempotencyKey: 'khoa-1',
    );
    expect(server.requests.single.data, {
      'placeId': 'p1',
      'mediaIds': ['m1'],
      'visibility': 'private',
      'visitedOn': '2026-12-30',
    });
  });

  test('phản hồi thiếu mã bài là lỗi máy chủ', () async {
    final (repo, _) = _repoWith({});
    final result = await repo.createPost(
      CheckinDraft(
        placeId: 'p1',
        mediaIds: const ['m1'],
        visibility: PostVisibility.private,
        visitedOn: DateTime.utc(2026, 12, 30),
      ),
      idempotencyKey: 'khoa-1',
    );
    expect((result as Err).failure, isA<ServerFailure>());
  });
}
