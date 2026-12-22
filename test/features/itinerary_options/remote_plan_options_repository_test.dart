// TASK-022 · TC-01 → TC-04: `RemotePlanOptionsRepository` trên `ApiClient` với adapter giả
// (itinerary-api v0.11 §2.4, §2.5, §2.6, §3.2, §3.8).

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary_options/data/planner_api.dart';
import 'package:travel_connect/features/itinerary_options/data/remote_plan_options_repository.dart';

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
const _jobId = '01900000-0000-7000-8000-0000000c0001';
const _key = '01900000-0000-7000-8000-0000000d0001';

String _optionId(int rank) => '01900000-0000-7000-8000-0000000f000$rank';

/// Một `PlanOption` theo ví dụ §2.4, rút gọn còn 1 ngày.
Map<String, dynamic> option(int rank, {Map<String, dynamic> extra = const {}}) => {
  'id': _optionId(rank),
  'jobId': _jobId,
  'rank': rank,
  'kind': 'valid',
  'violations': <Object?>[],
  'calendarDays': 3,
  'timezone': 'Asia/Ho_Chi_Minh',
  'days': [
    {
      'date': '2026-12-01',
      'dayIndex': 1,
      'destinationId': '01900000-0000-7000-8000-000000000002',
      'isIntercityTravelDay': false,
      'activities': [
        {
          'id': '01900000-0000-7000-8000-0000000a100$rank',
          'date': '2026-12-01',
          'startTime': '08:30',
          'endTime': '10:30',
          'place': {
            'id': '01900000-0000-7000-8000-0000000e0201',
            'destinationId': '01900000-0000-7000-8000-000000000002',
            'type': 'attraction',
            'name': 'Bán đảo Sơn Trà',
            'price': {'amountVnd': null, 'status': 'unknown', 'unit': 'per_person', 'isEstimate': true},
          },
          'isPinned': false,
          'isManuallyEdited': false,
          'warnings': <Object?>[],
        },
      ],
      'legs': <Object?>[],
      'diningOptions': <Object?>[],
    },
  ],
  'unscheduledSuggestions': <Object?>[],
  'lodgingOptions': <Object?>[],
  'costEstimate': {
    'isEstimate': true,
    'totalVnd': 6237000,
    'budgetVnd': 10000000,
    'isOverBudget': false,
    'overBudgetVnd': 0,
    'isIncomplete': true,
    'excludesIntercityTransport': false,
    'notIncluded': ['attraction_tickets'],
    'travelerCountUsed': 3,
    'isTravelerCountAssumed': false,
    'categories': <Object?>[],
    'calculatedAt': '2026-10-26T07:05:30Z',
  },
  'createdAt': '2026-10-26T07:05:30Z',
  ...extra,
};

Map<String, dynamic> _page(List<Map<String, dynamic>> items) => {
  'success': true,
  'data': items,
  'pagination': {'limit': 3, 'offset': 0, 'total': items.length},
};

Map<String, dynamic> _error(String code, {String messageVi = 'Lỗi.'}) => {
  'success': false,
  'error': {
    'code': code,
    'messageVi': messageVi,
    'details': {'correlationId': 'c-1'},
  },
};

(RemotePlanOptionsRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  return (RemotePlanOptionsRepository(api: PlannerApi(client)), adapter);
}

void main() {
  group('GET options (§2.4)', () {
    test('TC-01: 3 phương án trả lộn thứ tự → theo rank 1, 2, 3; đúng path, limit=3', () async {
      final (repo, adapter) = _repo((_) => _json(_page([option(2), option(1), option(3)])));

      final result = await repo.list(_jobId);

      final options = (result as Ok).value as List;
      expect(options.map((o) => o.rank), [1, 2, 3]);
      expect(options.map((o) => o.serverId), [_optionId(1), _optionId(2), _optionId(3)]);
      expect(options.first.jobId, _jobId);
      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/api/app/v1/planner/plan-jobs/$_jobId/options');
      expect(request.queryParameters, {'limit': 3, 'offset': 0});
    });

    test('TC-02: 1 phương án → 1 phần tử, không bù phương án giả', () async {
      final (repo, _) = _repo((_) => _json(_page([option(1)])));

      final result = await repo.list(_jobId);

      expect((result as Ok).value, hasLength(1));
    });

    test('TC-03: field lạ trong days, place, costEstimate → bỏ qua, không lỗi', () async {
      final odd = option(1);
      (odd['days'] as List).first['weather'] = 'sunny';
      ((odd['days'] as List).first['activities'] as List).first['place']['parkingSlots'] = 4;
      (odd['costEstimate'] as Map)['currency'] = 'VND';
      final (repo, _) = _repo((_) => _json(_page([{...odd, 'newField': true}])));

      final result = await repo.list(_jobId);

      expect(result, isA<Ok>());
      expect(((result as Ok).value as List).single.estimatedCost, 6237000);
    });

    test('TC-04: 409 PLANNER_JOB_NOT_COMPLETED, 410 PLANNER_OPTIONS_DISCARDED → ApiFailure đúng mã, có messageVi', () async {
      for (final (status, code) in [(409, 'PLANNER_JOB_NOT_COMPLETED'), (410, 'PLANNER_OPTIONS_DISCARDED')]) {
        final (repo, _) = _repo((_) => _json(_error(code, messageVi: 'Câu $code'), status: status));

        final failure = (await repo.list(_jobId) as Err).failure;

        expect(failure, isA<ApiFailure>());
        expect((failure as ApiFailure).code, code);
        expect(failure.displayMessage, 'Câu $code');
      }
    });

    test('TC-04: mất mạng → OfflineFailure', () async {
      final (repo, _) = _repo(
        (o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError),
      );

      final failure = (await repo.list(_jobId) as Err).failure;

      expect(failure, isA<OfflineFailure>());
    });
  });

  group('POST report (§2.5)', () {
    test('reason null → body {"reason": null}, có Idempotency-Key; 201 và 200 đều là thành công', () async {
      for (final status in [201, 200]) {
        final (repo, adapter) = _repo(
          (_) => _json({
            'success': true,
            'data': {'reportId': 'r-1', 'tripId': _tripId, 'optionId': _optionId(1), 'createdAt': '2026-12-22T00:00:00Z'},
          }, status: status),
        );

        final result = await repo.report(jobId: _jobId, optionId: _optionId(1), reason: null, idempotencyKey: _key);

        expect(result, isA<Ok>());
        final request = adapter.requests.single;
        expect(request.method, 'POST');
        expect(request.path, '/api/app/v1/planner/plan-jobs/$_jobId/options/${_optionId(1)}/report');
        expect(request.data, {'reason': null});
        expect(request.headers[ApiHeaderInterceptor.idempotencyKeyHeader], _key);
      }
    });
  });

  group('POST selection (§2.6)', () {
    test('body {jobId, optionId}, có Idempotency-Key; 201 là thành công, không parse thân Itinerary', () async {
      final (repo, adapter) = _repo(
        (_) => _json({
          'success': true,
          'data': {'tripId': _tripId, 'version': 1, 'days': <Object?>[]},
        }, status: 201),
      );

      final result = await repo.select(tripId: _tripId, jobId: _jobId, optionId: _optionId(2), idempotencyKey: _key);

      expect(result, isA<Ok>());
      final request = adapter.requests.single;
      expect(request.path, '/api/app/v1/itinerary/trips/$_tripId/itinerary/selection');
      expect(request.data, {'jobId': _jobId, 'optionId': _optionId(2)});
      expect(request.headers[ApiHeaderInterceptor.idempotencyKeyHeader], _key);
    });

    test('410 PLANNER_OPTIONS_DISCARDED → ApiFailure đúng mã', () async {
      final (repo, _) = _repo((_) => _json(_error('PLANNER_OPTIONS_DISCARDED'), status: 410));

      final failure = (await repo.select(tripId: _tripId, jobId: _jobId, optionId: _optionId(1), idempotencyKey: _key)
              as Err)
          .failure;

      expect((failure as ApiFailure).code, 'PLANNER_OPTIONS_DISCARDED');
    });
  });
}
