// TASK-112 · TC-T112-1 đến 10: ẩn bài, ẩn người, chặn, báo cáo qua community-api v0.1.3 §2.3, §2.4.

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/remote_safety_repository.dart';
import 'package:travel_connect/core/shared/community/data/safety_api.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';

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

ResponseBody _data(Object? data, {int status = 200}) => _json({'success': true, 'data': data}, status: status);

ResponseBody _error(int status, String code, String messageVi) => _json({
      'success': false,
      'error': {'code': code, 'messageVi': messageVi},
    }, status: status);

(RemoteSafetyRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteSafetyRepository(SafetyApi(client)), adapter);
}

List<String> _calls(_Adapter a) => [for (final r in a.requests) '${r.method} ${r.path}'];

const _base = '/api/app/v1/community';

void main() {
  test('TC-T112-1, AC-T112-1: ẩn bài rồi Hoàn tác là PUT rồi DELETE, không Idempotency-Key', () async {
    final (repo, adapter) = _repo((o) => _data({'isHidden': o.method == 'PUT'}));

    expect(await repo.setPostHidden('t1', true), isA<Ok<void>>());
    expect(await repo.setPostHidden('t1', false), isA<Ok<void>>());

    expect(_calls(adapter), ['PUT $_base/hidden-posts/t1', 'DELETE $_base/hidden-posts/t1']);
    expect(adapter.requests.first.headers.containsKey('Idempotency-Key'), isFalse);
  });

  test('TC-T112-2, AC-T112-2: ẩn mọi bài của một người', () async {
    final (repo, adapter) = _repo((_) => _data({'isHidden': true}));

    expect(await repo.setAuthorHidden('a1', true), isA<Ok<void>>());

    expect(_calls(adapter), ['PUT $_base/hidden-authors/a1']);
  });

  test('TC-T112-3, AC-T112-3: chặn là PUT blocks', () async {
    final (repo, adapter) = _repo((_) => _data({'isBlocked': true}));

    expect(await repo.setBlocked('a1', true), isA<Ok<void>>());

    expect(_calls(adapter), ['PUT $_base/blocks/a1']);
  });

  test('TC-T112-4: bỏ chặn là DELETE blocks', () async {
    final (repo, adapter) = _repo((_) => _data({'isBlocked': false}));

    expect(await repo.setBlocked('a1', false), isA<Ok<void>>());

    expect(_calls(adapter), ['DELETE $_base/blocks/a1']);
  });

  test('id ghép vào đường dẫn được mã hoá', () async {
    final (repo, adapter) = _repo((_) => _data({'isHidden': true}));

    await repo.setPostHidden('a/b c', true);

    expect(adapter.requests.single.path, '$_base/hidden-posts/a%2Fb%20c');
  });

  for (final status in [201, 200]) {
    test('TC-T112-5, 5b, AC-T112-4: báo cáo gửi body và khoá, $status là xong', () async {
      final (repo, adapter) = _repo((_) => _data({'reportId': 'r1', 'createdAt': '2026-12-29T00:00:00Z'}, status: status));

      final result = await repo.report(
          target: ReportTarget.post, targetId: 't1', reason: ReportReason.spam, idempotencyKey: 'k1');

      expect(result, isA<Ok<void>>());
      expect(_calls(adapter), ['POST $_base/reports']);
      expect(adapter.requests.single.data, {'targetType': 'post', 'targetId': 't1', 'reason': 'spam'});
      expect(adapter.requests.single.headers['Idempotency-Key'], 'k1');
    });
  }

  test('TC-T112-6: báo cáo bình luận', () async {
    final (repo, adapter) = _repo((_) => _data({'reportId': 'r1'}, status: 201));

    await repo.report(
        target: ReportTarget.comment, targetId: 'c1', reason: ReportReason.offensive, idempotencyKey: 'k2');

    expect(adapter.requests.single.data, {'targetType': 'comment', 'targetId': 'c1', 'reason': 'offensive'});
  });

  test('TC-T112-7: nội dung báo cáo không còn', () async {
    final (repo, _) = _repo((_) => _error(404, 'COMMUNITY_REPORT_TARGET_NOT_FOUND', 'Không tìm thấy nội dung cần báo cáo.'));

    final result = await repo.report(
        target: ReportTarget.post, targetId: 't1', reason: ReportReason.spam, idempotencyKey: 'k');

    final failure = (result as Err).failure as ApiFailure;
    expect(failure.code, 'COMMUNITY_REPORT_TARGET_NOT_FOUND');
    expect(failure.messageVi, 'Không tìm thấy nội dung cần báo cáo.');
  });

  test('TC-T112-8: chặn chính mình', () async {
    final (repo, _) = _repo((_) => _error(422, 'COMMUNITY_BLOCK_SELF', 'Bạn không thể tự chặn mình.'));

    final result = await repo.setBlocked('a1', true);

    expect(((result as Err).failure as ApiFailure).code, 'COMMUNITY_BLOCK_SELF');
  });

  test('TC-T112-9: mất mạng là OfflineFailure', () async {
    final (repo, _) = _repo((o) => throw DioException(
          requestOptions: o,
          type: DioExceptionType.connectionError,
          error: const SocketException('x'),
        ));

    final result = await repo.setPostHidden('t1', true);

    expect((result as Err).failure, isA<OfflineFailure>());
  });

  test('TC-T112-10: app dùng repository thật, hết phiên thì ra bản mới', () {
    final container = ProviderContainer(overrides: remoteOverrides);
    addTearDown(container.dispose);
    final before = container.read(safetyRepositoryProvider);
    expect(before, isA<RemoteSafetyRepository>());

    container.invalidate(communitySessionProvider);

    expect(container.read(safetyRepositoryProvider), isNot(same(before)));
  });
}
