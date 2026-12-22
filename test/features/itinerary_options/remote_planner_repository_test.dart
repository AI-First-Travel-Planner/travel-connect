// TASK-021 · TC-05 → TC-07: `RemotePlannerRepository` trên `ApiClient` với adapter giả (itinerary-api v0.11 §2.1, §2.2, §3.1).

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary_options/data/planner_api.dart';
import 'package:travel_connect/features/itinerary_options/data/remote_planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';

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

Map<String, dynamic> _job({
  String status = 'queued',
  String? stage,
  int? optionCount,
  Map<String, dynamic>? failure,
  String kind = 'initial',
  Map<String, dynamic> extra = const {},
}) => {
  'success': true,
  'data': {
    'id': _jobId,
    'tripId': _tripId,
    'kind': kind,
    'status': status,
    'stage': stage,
    'optionCount': optionCount,
    'failure': failure,
    'cancelReason': null,
    'createdAt': '2026-10-26T07:05:00Z',
    'startedAt': null,
    'finishedAt': null,
    ...extra,
  },
};

Map<String, dynamic> _error(String code, {String messageVi = 'Lỗi.'}) => {
  'success': false,
  'error': {
    'code': code,
    'messageVi': messageVi,
    'details': {'correlationId': 'c-1'},
  },
};

(RemotePlannerRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  return (RemotePlannerRepository(api: PlannerApi(client)), adapter);
}

void main() {
  group('TC-05 · start', () {
    test('202 ví dụ §2.1 (có field lạ): Ok(PlanJob) queued, stage null; POST đúng path, body {}, Idempotency-Key', () async {
      final (repo, adapter) = _repo(
        (_) => _json(_job(extra: {'campaign': 'trường lạ'}), status: 202),
      );

      final result = await repo.start(_tripId, idempotencyKey: _key);

      final job = (result as Ok<PlanJob>).value;
      expect(job.id, _jobId);
      expect(job.tripId, _tripId);
      expect(job.status, PlanJobStatus.queued);
      expect(job.kind, PlanJobKind.initial);
      expect(job.stage, isNull);
      expect(job.isTerminal, isFalse);

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/app/v1/planner/trips/$_tripId/plan-jobs');
      expect(request.path, PlannerApiPaths.planJobs(_tripId));
      expect(request.data, <String, dynamic>{});
      expect(request.headers['Idempotency-Key'], _key);
      expect(request.headers['Authorization'], 'Bearer id-token');
    });
  });

  group('TC-06 · get', () {
    test('ví dụ running §2.2: stage = generatingCandidates', () async {
      final (repo, adapter) = _repo((_) => _json(_job(status: 'running', stage: 'generating_candidates')));

      final job = ((await repo.get(_jobId)) as Ok<PlanJob>).value;

      expect(job.status, PlanJobStatus.running);
      expect(job.stage, PlanJobStage.generatingCandidates);
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/api/app/v1/planner/plan-jobs/$_jobId');
    });

    test('ví dụ failed §2.2: failure.code và messageVi nguyên văn', () async {
      const messageVi = 'Chưa tạo được lịch trình do dịch vụ AI đang lỗi. Lịch trình đã lưu (nếu có) được giữ nguyên.';
      final (repo, _) = _repo(
        (_) => _json(
          _job(
            status: 'failed',
            failure: {'code': 'PLANNER_AI_UNAVAILABLE', 'messageVi': messageVi, 'messageEn': 'Could not generate itineraries.'},
          ),
        ),
      );

      final job = ((await repo.get(_jobId)) as Ok<PlanJob>).value;

      expect(job.status, PlanJobStatus.failed);
      expect(job.isTerminal, isTrue);
      expect(job.failure!.code, 'PLANNER_AI_UNAVAILABLE');
      expect(job.failure!.messageVi, messageVi);
      expect(job.failure!.displayMessage, messageVi);
    });

    test('failure.messageVi trống thì dùng messageEn; cả hai trống thì null (màn hiện câu chung)', () async {
      final (repo, _) = _repo(
        (_) => _json(_job(status: 'failed', failure: {'code': 'PLANNER_X', 'messageVi': '', 'messageEn': 'English only'})),
      );
      final job = ((await repo.get(_jobId)) as Ok<PlanJob>).value;
      expect(job.failure!.displayMessage, 'English only');

      final (repo2, _) = _repo((_) => _json(_job(status: 'failed', failure: {'code': 'PLANNER_X'})));
      final job2 = ((await repo2.get(_jobId)) as Ok<PlanJob>).value;
      expect(job2.failure!.displayMessage, isNull);
    });

    test('succeeded optionCount = 2', () async {
      final (repo, _) = _repo((_) => _json(_job(status: 'succeeded', optionCount: 2)));

      final job = ((await repo.get(_jobId)) as Ok<PlanJob>).value;

      expect(job.status, PlanJobStatus.succeeded);
      expect(job.optionCount, 2);
    });

    test('cancelled trip_changed', () async {
      final (repo, _) = _repo((_) => _json(_job(status: 'cancelled', extra: {'cancelReason': 'trip_changed'})));

      final job = ((await repo.get(_jobId)) as Ok<PlanJob>).value;

      expect(job.status, PlanJobStatus.cancelled);
      expect(job.cancelReason, PlanCancelReason.tripChanged);
      expect(job.isTerminal, isTrue);
    });

    test('status = "paused", stage = "new_stage", kind lạ: unknown cho cả ba, không lỗi, coi như chưa xong', () async {
      final (repo, _) = _repo((_) => _json(_job(status: 'paused', stage: 'new_stage', kind: 'mới')));

      final job = ((await repo.get(_jobId)) as Ok<PlanJob>).value;

      expect(job.status, PlanJobStatus.unknown);
      expect(job.stage, PlanJobStage.unknown);
      expect(job.kind, PlanJobKind.unknown);
      expect(job.isTerminal, isFalse);
    });
  });

  group('TC-07 · lỗi', () {
    Future<Failure> failureOf(ResponseBody Function(RequestOptions) handler, {bool start = true}) async {
      final (repo, _) = _repo(handler);
      final result = start ? await repo.start(_tripId, idempotencyKey: _key) : await repo.get(_jobId);
      return (result as Err<PlanJob>).failure;
    }

    for (final (status, code) in [
      (404, 'TRIP_NOT_FOUND'),
      (409, 'PLANNER_JOB_ALREADY_RUNNING'),
      (429, 'COMMON_RATE_LIMITED'),
      (409, 'COMMON_IDEMPOTENCY_IN_PROGRESS'),
    ]) {
      test('start $status $code → ApiFailure(code)', () async {
        final failure = await failureOf((_) => _json(_error(code), status: status));
        expect((failure as ApiFailure).code, code);
        expect(failure.messageVi, 'Lỗi.');
      });
    }

    test('get 404 PLANNER_JOB_NOT_FOUND → ApiFailure(code)', () async {
      final failure = await failureOf((_) => _json(_error('PLANNER_JOB_NOT_FOUND'), status: 404), start: false);
      expect((failure as ApiFailure).code, 'PLANNER_JOB_NOT_FOUND');
    });

    test('mất mạng → OfflineFailure', () async {
      final failure = await failureOf(
        (o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError),
        start: false,
      );
      expect(failure, isA<OfflineFailure>());
    });

    test('500 → ServerFailure', () async {
      final failure = await failureOf((_) => _json(_error('INTERNAL'), status: 500));
      expect(failure, isA<ServerFailure>());
    });

    test('401 → UnauthenticatedFailure', () async {
      final failure = await failureOf((_) => _json(_error('AUTH_TOKEN_EXPIRED'), status: 401), start: false);
      expect(failure, isA<UnauthenticatedFailure>());
    });

    test('200 mà body thiếu field bắt buộc → ServerFailure, không lộ chi tiết', () async {
      final failure = await failureOf(
        (_) => _json({'success': true, 'data': {'id': _jobId}}),
        start: false,
      );
      expect(failure, isA<ServerFailure>());
    });
  });
}
