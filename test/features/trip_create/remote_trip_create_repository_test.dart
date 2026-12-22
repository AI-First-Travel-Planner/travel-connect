// TASK-025 · TC-05 → TC-07: tạo chuyến qua `POST /trip/trips` (trip-api v0.2 §2.2, §3.2, §3.4).

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/trip_create/data/dto/trip_input_dto.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_create_api.dart';
import 'package:travel_connect/features/trip_create/domain/trip_input.dart';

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

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _key = '01900000-0000-7000-8000-0000000d0001';

const _input = TripInput(
  destinationIds: ['01900000-0000-7000-8000-000000000002', '01900000-0000-7000-8000-000000000003'],
  startDate: '2026-12-01',
  endDate: '2026-12-03',
  budgetVnd: 10000000,
);

/// Ví dụ `Trip` ở contract §3.4, thêm một field lạ app phải bỏ qua.
Map<String, dynamic> _created() => {
  'success': true,
  'data': {
    'id': _tripId,
    'version': 1,
    'destinations': [
      {'destinationId': '01900000-0000-7000-8000-000000000002', 'name': 'Đà Nẵng', 'order': 1},
      {'destinationId': '01900000-0000-7000-8000-000000000003', 'name': 'Hội An', 'order': 2},
    ],
    'startDate': '2026-12-01',
    'endDate': '2026-12-03',
    'calendarDays': 3,
    'timezone': 'Asia/Ho_Chi_Minh',
    'budgetVnd': 10000000,
    'departureTime': null,
    'returnTime': null,
    'travelerCount': null,
    'interests': null,
    'preferredTransport': null,
    'intercityTransport': null,
    'hasItinerary': false,
    'itineraryMismatch': false,
    'itineraryMismatchReasons': <String>[],
    'planning': null,
    'createdAt': '2026-12-22T07:00:00Z',
    'updatedAt': '2026-12-22T07:00:00Z',
    'campaign': 'trường lạ',
  },
};

Map<String, dynamic> _error(String code, {List<Map<String, String>>? fields}) => {
  'success': false,
  'error': {
    'code': code,
    'messageVi': 'Lỗi.',
    'details': {'correlationId': 'c-1', 'fieldErrors': ?fields},
  },
};

void main() {
  late _Adapter adapter;
  late RemoteTripCreateRepository repo;

  void build(ResponseBody Function(RequestOptions) handler) {
    adapter = _Adapter(handler);
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
    addTearDown(client.close);
    repo = RemoteTripCreateRepository(api: TripCreateApi(client));
  }

  test('TC-05 · toJson khi tuỳ chọn null: đủ khoá, giá trị null, không có mảng rỗng', () {
    final json = TripInputDto.fromDomain(_input).toJson();

    expect(json.keys.toSet(), {
      'destinationIds',
      'startDate',
      'endDate',
      'budgetVnd',
      'departureTime',
      'returnTime',
      'travelerCount',
      'interests',
      'preferredTransport',
      'intercityTransport',
    });
    for (final k in ['departureTime', 'returnTime', 'travelerCount', 'interests', 'preferredTransport', 'intercityTransport']) {
      expect(json[k], isNull, reason: k);
    }
    expect(json.values.whereType<List>().where((l) => l.isEmpty), isEmpty);
  });

  test('TC-05 · toJson khi có tuỳ chọn: đúng giá trị', () {
    const full = TripInput(
      destinationIds: ['a', 'b'],
      startDate: '2026-12-01',
      endDate: '2026-12-03',
      budgetVnd: 5,
      travelerCount: 2,
      interests: ['food'],
      preferredTransport: 'walking',
      intercityTransport: 'train',
    );
    final json = TripInputDto.fromDomain(full).toJson();

    expect(json['destinationIds'], ['a', 'b']);
    expect(json['travelerCount'], 2);
    expect(json['interests'], ['food']);
    expect(json['preferredTransport'], 'walking');
    expect(json['intercityTransport'], 'train');
  });

  test('TC-06 · 201 có field lạ: Ok(CreatedTrip); gửi POST đúng path, body và Idempotency-Key', () async {
    build((_) => _json(_created(), status: 201));

    final result = await repo.create(_input, idempotencyKey: _key);

    expect(result, isA<Ok<CreatedTrip>>());
    final trip = (result as Ok<CreatedTrip>).value;
    expect(trip.id, _tripId);
    expect(trip.version, 1);

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, TripCreateApiPaths.trips);
    expect(request.path, '/api/app/v1/trip/trips');
    expect(request.headers['Idempotency-Key'], _key);
    expect((request.data as Map)['budgetVnd'], 10000000);
  });

  test('TC-06 · 201 thiếu id: ServerFailure, không lộ body', () async {
    build((_) => _json({'success': true, 'data': {'version': 1}}, status: 201));

    expect((await repo.create(_input, idempotencyKey: _key) as Err).failure, isA<ServerFailure>());
  });

  test('TC-07 · 422 với 2 fieldError: ApiFailure giữ đủ fieldErrors', () async {
    build(
      (_) => _json(
        _error(
          'TRIP_VALIDATION_FAILED',
          fields: [
            {'field': 'startDate', 'code': 'TRIP_START_DATE_IN_PAST', 'messageVi': 'Ngày đi không được trước hôm nay.'},
            {'field': 'budgetVnd', 'code': 'TRIP_FIELD_REQUIRED', 'messageVi': 'Thiếu ngân sách.'},
          ],
        ),
        status: 422,
      ),
    );

    final failure = (await repo.create(_input, idempotencyKey: _key) as Err).failure as ApiFailure;

    expect(failure.code, 'TRIP_VALIDATION_FAILED');
    expect(failure.fieldErrors.map((e) => (e.field, e.code)), [
      ('startDate', 'TRIP_START_DATE_IN_PAST'),
      ('budgetVnd', 'TRIP_FIELD_REQUIRED'),
    ]);
    expect(failure.fieldErrors.first.messageVi, 'Ngày đi không được trước hôm nay.');
  });

  test('TC-07 · 409 COMMON_IDEMPOTENCY_IN_PROGRESS: ApiFailure đúng mã', () async {
    build((_) => _json(_error('COMMON_IDEMPOTENCY_IN_PROGRESS'), status: 409));

    final failure = (await repo.create(_input, idempotencyKey: _key) as Err).failure;
    expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', 'COMMON_IDEMPOTENCY_IN_PROGRESS'));
  });

  test('TC-07 · mất mạng: OfflineFailure', () async {
    build((o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError));

    expect((await repo.create(_input, idempotencyKey: _key) as Err).failure, isA<OfflineFailure>());
  });

  test('TC-07 · 500: ServerFailure', () async {
    build((_) => _json(_error('COMMON_INTERNAL_ERROR'), status: 500));

    expect((await repo.create(_input, idempotencyKey: _key) as Err).failure, isA<ServerFailure>());
  });

  test('TC-07 · 401 AUTH_TOKEN_EXPIRED: UnauthenticatedFailure', () async {
    build((_) => _json(_error('AUTH_TOKEN_EXPIRED'), status: 401));

    expect((await repo.create(_input, idempotencyKey: _key) as Err).failure, isA<UnauthenticatedFailure>());
  });
}
