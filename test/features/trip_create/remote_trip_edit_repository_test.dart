// TASK-026 · TC-05, TC-06: `GET` và `PATCH /trip/trips/{id}` trên `ApiClient` với adapter giả, không mạng.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/trip_create/data/remote_trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/data/trip_edit_api.dart';
import 'package:travel_connect/features/trip_create/domain/trip_detail.dart';

const _id = '01900000-0000-7000-8000-0000000b0001';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];
  final bodies = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    final bytes = requestStream == null ? <int>[] : [for (final chunk in await requestStream.toList()) ...chunk];
    bodies.add(utf8.decode(bytes));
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

Map<String, dynamic> _trip({int version = 4}) => {
  'success': true,
  'data': {
    'id': _id,
    'version': version,
    'destinations': [
      {'destinationId': '01900000-0000-7000-8000-000000000002', 'name': 'Đà Nẵng', 'order': 1},
    ],
    'startDate': '2026-12-01',
    'endDate': '2026-12-03',
    'budgetVnd': 10000000,
    'travelerCount': null,
    'interests': null,
    'preferredTransport': null,
    'intercityTransport': null,
    'hasItinerary': false,
    'itineraryMismatch': false,
    'planning': null,
  },
};

(RemoteTripEditRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  return (RemoteTripEditRepository(api: TripEditApi(client)), adapter);
}

const _patch = TripPatch(version: 4, changes: {'travelerCount': 4, 'interests': null});

void main() {
  test('fetch gọi GET đúng đường dẫn và trả TripDetail', () async {
    final (repo, adapter) = _repo((_) => _json(_trip()));

    final result = await repo.fetch(_id);

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/api/app/v1/trip/trips/$_id');
    expect((result as Ok<TripDetail>).value.version, 4);
  });

  test('TC-05 · PATCH: merge-patch+json, không Idempotency-Key, body giữ khoá null, 200 → version mới', () async {
    final (repo, adapter) = _repo((_) => _json(_trip(version: 5)));

    final result = await repo.update(_id, _patch);

    final request = adapter.requests.single;
    expect(request.method, 'PATCH');
    expect(request.path, '/api/app/v1/trip/trips/$_id');
    expect(request.contentType, 'application/merge-patch+json');
    expect(request.headers.containsKey('Idempotency-Key'), isFalse);
    expect(jsonDecode(adapter.bodies.single), {'version': 4, 'travelerCount': 4, 'interests': null});
    expect((result as Ok<TripDetail>).value.version, 5);
  });

  Map<String, dynamic> error(String code, String messageVi, {List<Map<String, String>>? fields}) => {
    'success': false,
    'error': {
      'code': code,
      'messageVi': messageVi,
      'details': {'correlationId': 'c-1', 'fieldErrors': ?fields},
    },
  };

  Future<Failure> failureOf(ResponseBody Function(RequestOptions) handler) async {
    final (repo, _) = _repo(handler);
    return (await repo.update(_id, _patch) as Err<TripDetail>).failure;
  }

  test('TC-06 · 409 TRIP_VERSION_CONFLICT giữ code và messageVi', () async {
    const message = 'Chuyến đi vừa được sửa ở thiết bị khác. Vui lòng tải lại.';
    final failure = await failureOf((_) => _json(error('TRIP_VERSION_CONFLICT', message), status: 409));

    expect(failure, isA<ApiFailure>());
    expect((failure as ApiFailure).code, 'TRIP_VERSION_CONFLICT');
    expect(failure.messageVi, message);
  });

  test('TC-06 · 404 TRIP_NOT_FOUND', () async {
    final failure = await failureOf((_) => _json(error('TRIP_NOT_FOUND', 'Không tìm thấy chuyến đi.'), status: 404));

    expect((failure as ApiFailure).code, 'TRIP_NOT_FOUND');
  });

  test('TC-06 · 422 giữ fieldErrors', () async {
    final failure = await failureOf(
      (_) => _json(
        error(
          'TRIP_VALIDATION_FAILED',
          'Thông tin chuyến đi chưa hợp lệ.',
          fields: [
            {'field': 'budgetVnd', 'code': 'TRIP_BUDGET_NOT_POSITIVE', 'messageVi': 'Ngân sách phải lớn hơn 0.'},
          ],
        ),
        status: 422,
      ),
    );

    expect((failure as ApiFailure).fieldErrors.single.field, 'budgetVnd');
    expect(failure.fieldErrors.single.messageVi, 'Ngân sách phải lớn hơn 0.');
  });

  test('TC-06 · mất mạng → OfflineFailure', () async {
    final failure = await failureOf((_) => throw const SocketException('mất mạng'));

    expect(failure, isA<OfflineFailure>());
  });

  test('TC-06 · 500 → ServerFailure', () async {
    final failure = await failureOf((_) => _json(error('COMMON_INTERNAL_ERROR', 'Lỗi.'), status: 500));

    expect(failure, isA<ServerFailure>());
  });

  test('200 có ngày sai định dạng → ServerFailure, không ném', () async {
    final (repo, _) = _repo((_) {
      final body = _trip();
      (body['data'] as Map<String, dynamic>)['startDate'] = 'ngày mai';
      return _json(body);
    });

    expect((await repo.fetch(_id) as Err<TripDetail>).failure, isA<ServerFailure>());
  });
}
