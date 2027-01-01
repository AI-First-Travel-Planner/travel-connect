// TASK-108 · TC-T108-8 đến 10, AC-T108-5: `GET /community/shared-trips/{id}` (community-api v0.1.3 §2.6).

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/dto/community_dto.dart';
import 'package:travel_connect/core/shared/community/data/shared_trip_api.dart';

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

(SharedTripApi, _Adapter) _api(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (SharedTripApi(client), adapter);
}

Map<String, Object?> _trip({bool withId = true}) => {
      if (withId) 'id': 't 1',
      'author': {'accountId': 'a1', 'displayName': 'Minh Anh', 'username': 'minhanh', 'isFollowing': false},
      'isMine': false,
      'destinations': [{'id': 'd1', 'name': 'Đà Nẵng'}],
      'dayCount': 1,
      'activityCount': 1,
      'stopCountsByType': [{'type': 'attraction', 'count': 1}],
      'likeCount': 0,
      'commentCount': 0,
      'isLiked': false,
      'isSaved': false,
      'publishedAt': '2026-12-18T01:00:00Z',
      'updatedAt': '2026-12-18T01:00:00Z',
      'itinerary': {
        'days': [
          {
            'date': null,
            'activities': [{'place': {'id': 'p1'}, 'startTime': '08:00'}],
          },
        ],
      },
    };

void main() {
  test('TC-T108-8: mã chuyến được mã hoá trong đường dẫn, không gửi Idempotency-Key', () async {
    final (api, adapter) = _api((_) => _json({'success': true, 'data': _trip()}));

    final result = await api.getSharedTrip('t 1');

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.uri.toString(), 'https://api.example.com/api/app/v1/community/shared-trips/t%201');
    expect(request.headers.containsKey('Idempotency-Key'), isFalse);
    final dto = (result as Ok<SharedTripDto>).value;
    expect(dto.summary.id, 't 1');
    expect(dto.itinerary!.days.single.activities.single.place.id, 'p1');
  });

  // Hình dạng của `SharedTripResponse` ở travel-backend, khớp contract §3.4. `/v3/api-docs` ghi `placeId` vì springdoc lấy
  // nhầm `Activity` của lệnh sửa lịch.
  test('BUG-045: hoạt động mang `place` như máy chủ trả thật thì mở được chuyến, nơi lấy ở place', () async {
    final (api, _) = _api((_) => _json({
          'success': true,
          'data': {
            ..._trip(),
            'itinerary': {
              'timezone': 'Asia/Ho_Chi_Minh',
              'days': [
                {
                  'dayIndex': 1,
                  'date': '2027-01-10',
                  'destinationId': 'd1',
                  'isIntercityTravelDay': false,
                  'activities': [
                    {
                      'date': '2027-01-10',
                      'startTime': '09:00',
                      'endTime': '10:30',
                      'place': {
                        'id': 'p7',
                        'destinationId': 'd1',
                        'type': 'attraction',
                        'name': 'Cầu Rồng',
                        'price': null,
                        'category': 'landmark',
                        'coverPhoto': null,
                        'origin': 'catalog',
                      },
                    },
                  ],
                },
              ],
            },
          },
        }));

    final result = await api.getSharedTrip('t1');

    final activity = (result as Ok<SharedTripDto>).value.itinerary!.days.single.activities.single;
    expect((activity.startTime, activity.endTime), ('09:00', '10:30'));
    final place = activity.place;
    expect((place.id, place.name, place.type, place.category), ('p7', 'Cầu Rồng', 'attraction', 'landmark'));
  });

  test('TC-T108-9, AC-T108-5: 404 COMMUNITY_SHARED_TRIP_NOT_FOUND giữ mã và câu tiếng Việt', () async {
    final (api, _) = _api((_) => _json({
          'success': false,
          'error': {'code': 'COMMUNITY_SHARED_TRIP_NOT_FOUND', 'messageVi': 'Không tìm thấy chuyến đi được chia sẻ.'},
        }, status: 404));

    final failure = ((await api.getSharedTrip('t1')) as Err).failure as ApiFailure;

    expect(failure.code, 'COMMUNITY_SHARED_TRIP_NOT_FOUND');
    expect(failure.messageVi, 'Không tìm thấy chuyến đi được chia sẻ.');
  });

  test('TC-T108-10: data thiếu id là lỗi máy chủ', () async {
    final (api, _) = _api((_) => _json({'success': true, 'data': _trip(withId: false)}));

    expect((await api.getSharedTrip('t1') as Err).failure, isA<ServerFailure>());
  });
}
