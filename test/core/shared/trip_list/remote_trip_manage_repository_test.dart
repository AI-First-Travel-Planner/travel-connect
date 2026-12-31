// TASK-019 · TC-04 → TC-07: repository đọc và xoá chuyến đi qua staging (trip-api v0.2).

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/data/remote_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/trip_manage_api.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';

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

Map<String, dynamic> _trip(String id, {bool hasItinerary = true, Map<String, dynamic>? planning}) => {
  'id': id,
  'destinations': [
    {'destinationId': '01900000-0000-7000-8000-000000000002', 'name': 'Đà Nẵng', 'order': 1},
    {'destinationId': '01900000-0000-7000-8000-000000000003', 'name': 'Hội An', 'order': 2},
  ],
  'startDate': '2026-12-01',
  'endDate': '2026-12-03',
  'calendarDays': 3,
  'budgetVnd': 10000000,
  'hasItinerary': hasItinerary,
  'itineraryMismatch': false,
  'planning': planning,
  'updatedAt': '2026-10-26T08:00:00Z',
  'campaign': 'trường lạ, phải bị bỏ qua',
};

Map<String, dynamic> _page(List<Map<String, dynamic>> rows, {int total = -1, int offset = 0}) => {
  'success': true,
  'data': rows,
  'pagination': {'limit': 50, 'offset': offset, 'total': total < 0 ? rows.length : total},
};

const _id = '01900000-0000-7000-8000-0000000b0001';
const _error404 = {
  'success': false,
  'error': {'code': 'TRIP_NOT_FOUND', 'messageVi': 'Không tìm thấy chuyến đi.', 'messageEn': 'Trip not found.'},
};

void main() {
  late _Adapter adapter;
  late RemoteTripManageRepository repo;

  void build(ResponseBody Function(RequestOptions) handler) {
    adapter = _Adapter(handler);
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
    addTearDown(client.close);
    repo = RemoteTripManageRepository(
      api: TripManageApi(client),
      clock: () => DateTime.utc(2026, 12, 21, 10),
    );
  }

  group('TC-04 · fetchTrips', () {
    test('đọc đúng 10 field, bỏ field lạ, điền field app tự suy', () async {
      build((_) => _json(_page([_trip(_id)])));

      final result = await repo.fetchTrips(limit: 50, offset: 0);

      final page = (result as Ok<TripListResult>).value;
      final trip = page.items.single;
      expect(adapter.requests.single.path, '/api/app/v1/trip/trips');
      expect(adapter.requests.single.queryParameters, {'limit': 50, 'offset': 0});
      expect(adapter.requests.single.headers['Authorization'], 'Bearer id-token');
      expect(trip.id, _id);
      expect(trip.title, 'Đà Nẵng, Hội An');
      expect(trip.phase, TripPhase.past);
      expect(trip.scheduleStatus, ScheduleStatus.saved);
      expect(trip.canDelete, isTrue);
      expect(trip.coverImageUrl, isNull);
      expect(trip.memberCount, isNull);
      expect(trip.nextActivityKnown, isFalse);
      expect(page.pagination, (limit: 50, offset: 0, total: 1));
    });

    test('rỗng: total 0, không lỗi', () async {
      build((_) => _json(_page(const [])));
      final page = ((await repo.fetchTrips()) as Ok<TripListResult>).value;
      expect(page.items, isEmpty);
      expect(page.pagination.total, 0);
    });

    test('body sai hình dạng contract là ServerFailure, không throw', () async {
      build((_) => _json({'success': true, 'data': [{'id': 1}], 'pagination': {}}));
      expect(((await repo.fetchTrips()) as Err).failure, isA<ServerFailure>());
    });

    test('401 chưa đăng nhập về UnauthenticatedFailure', () async {
      build(
        (_) => _json({
          'success': false,
          'error': {'code': 'AUTH_TOKEN_EXPIRED', 'messageVi': 'Phiên hết hạn.'},
        }, status: 401),
      );
      expect(((await repo.fetchTrips()) as Err).failure, isA<UnauthenticatedFailure>());
    });
  });

  group('TASK-163 TC-19 · fetchTrip', () {
    test('đọc một chuyến theo mã, bỏ field ngoài TripSummary', () async {
      build(
        (_) => _json({
          'success': true,
          'data': {
            ..._trip(_id),
            'version': 4,
            'timezone': 'Asia/Ho_Chi_Minh',
            'travelerCount': 3,
            'interests': ['food'],
            'itineraryMismatchReasons': ['dates_changed'],
            'createdAt': '2026-10-26T07:00:00Z',
          },
        }),
      );

      final trip = ((await repo.fetchTrip(_id)) as Ok<TripSummary>).value;

      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/api/app/v1/trip/trips/$_id');
      expect(trip.id, _id);
      expect(trip.title, 'Đà Nẵng, Hội An');
      expect(trip.hasItinerary, isTrue);
      expect(trip.canDelete, isTrue);
    });

    test('404 giữ mã TRIP_NOT_FOUND', () async {
      build((_) => _json(_error404, status: 404));
      expect((((await repo.fetchTrip(_id)) as Err).failure as ApiFailure).code, 'TRIP_NOT_FOUND');
    });

    test('sai hình dạng contract là ServerFailure, không throw', () async {
      build((_) => _json({'success': true, 'data': {'id': 1}}));
      expect(((await repo.fetchTrip(_id)) as Err).failure, isA<ServerFailure>());
    });
  });

  test('TASK-037 · hộp xoá báo số người khác theo memberCount; máy chủ cũ không có thì là 0', () async {
    build((_) => _json({'success': true, 'data': {..._trip(_id), 'myRole': 'owner', 'memberCount': 4}}));
    expect(((await repo.fetchDeletionPreview(_id)) as Ok<TripDeletionPreview>).value.otherMemberCount, 3);

    build((_) => _json({'success': true, 'data': _trip(_id)}));
    expect(((await repo.fetchDeletionPreview(_id)) as Ok<TripDeletionPreview>).value.otherMemberCount, 0);
  });

  test('TC-05 · phase khác null chưa hỗ trợ, không gọi mạng', () async {
    build((_) => _json(_page(const [])));

    final result = await repo.fetchTrips(phase: TripPhase.ongoing);

    expect((result as Err).failure, isA<ServerFailure>());
    expect(adapter.requests, isEmpty);
  });

  group('TC-06 · fetchDeletionPreview (không có endpoint preview, dùng GET chi tiết)', () {
    test('đang lập lịch và đã có lịch trình', () async {
      build(
        (_) => _json({
          'success': true,
          'data': _trip(_id, planning: {'jobId': 'j1', 'jobStatus': 'running', 'optionsPending': false}),
        }),
      );

      final preview = ((await repo.fetchDeletionPreview(_id)) as Ok<TripDeletionPreview>).value;

      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/api/app/v1/trip/trips/$_id');
      expect(preview.tripId, _id);
      expect(preview.planningInProgress, isTrue);
      expect(preview.willDelete.itinerary, isTrue);
      expect(preview.otherMemberCount, 0);
      expect(preview.willDelete.activityCount, 0);
    });

    test('không lập lịch thì planningInProgress là false', () async {
      build((_) => _json({'success': true, 'data': _trip(_id, hasItinerary: false)}));
      final preview = ((await repo.fetchDeletionPreview(_id)) as Ok<TripDeletionPreview>).value;
      expect(preview.planningInProgress, isFalse);
      expect(preview.willDelete.itinerary, isFalse);
    });

    test('404 là TRIP_NOT_FOUND', () async {
      build((_) => _json(_error404, status: 404));
      final failure = ((await repo.fetchDeletionPreview(_id)) as Err).failure as ApiFailure;
      expect(failure.code, 'TRIP_NOT_FOUND');
    });
  });

  group('TC-07 · deleteTrip', () {
    test('200 trả id và deletedAt, không gửi Idempotency-Key', () async {
      build((_) => _json({'success': true, 'data': {'id': _id, 'deletedAt': '2026-12-21T03:00:00Z'}}));

      final deleted = ((await repo.deleteTrip(_id)) as Ok<DeletedTrip>).value;

      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.path, '/api/app/v1/trip/trips/$_id');
      expect(adapter.requests.single.headers.containsKey('Idempotency-Key'), isFalse);
      expect(deleted.id, _id);
      expect(deleted.deletedAt, '2026-12-21T03:00:00Z');
    });

    test('404, mất mạng và 500', () async {
      build((_) => _json(_error404, status: 404));
      expect((((await repo.deleteTrip(_id)) as Err).failure as ApiFailure).code, 'TRIP_NOT_FOUND');

      build((_) => throw const SocketException('mất mạng'));
      expect(((await repo.deleteTrip(_id)) as Err).failure, isA<OfflineFailure>());

      build((_) => _json({'success': false, 'error': {'code': 'COMMON_INTERNAL_ERROR', 'messageVi': 'Lỗi.'}}, status: 500));
      expect(((await repo.deleteTrip(_id)) as Err).failure, isA<ServerFailure>());
    });
  });
}
