// TASK-110 · TC-T110-1 đến 9, 11: đọc, viết, xoá, thích bình luận qua community-api v0.1.3 §2.8.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/comment_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_comment_repository.dart';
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

(RemoteCommentRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteCommentRepository(CommentApi(client)), adapter);
}

Map<String, Object?> _comment(String id, {String? parent, List<Object?>? replies}) => {
      'id': id,
      'postId': 't1',
      'parentCommentId': parent,
      'author': {'accountId': 'a1', 'displayName': 'Minh Anh', 'username': 'minhanh', 'isFollowing': false},
      'content': 'Đẹp quá',
      'likeCount': 2,
      'isLiked': true,
      'canDelete': true,
      'replies': replies,
      'createdAt': '2026-12-20T03:00:00Z',
    };

const _comments = 'https://api.example.com/api/app/v1/community/posts/t1/comments';

void main() {
  group('đọc', () {
    test('TC-T110-1, AC-T110-1: câu gốc giữ thứ tự máy chủ, kèm câu trả lời', () async {
      final (repo, adapter) = _repo((_) => _json({
            'success': true,
            'data': [
              _comment('c1', replies: [_comment('c2', parent: 'c1')]),
              _comment('c3', replies: []),
            ],
            'pagination': {'limit': 50, 'offset': 0, 'total': 2},
          }));

      final page = (await repo.fetchComments('t1') as Ok<CommunityPage<PostComment>>).value;

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.toString(), '$_comments?limit=50&offset=0');
      expect(page.items.map((c) => c.id), ['c1', 'c3']);
      expect(page.total, 2);
      final first = page.items.first;
      expect(first.replies.single.id, 'c2');
      expect(first.replies.single.parentCommentId, 'c1');
      expect(first.postId, 't1');
      expect(first.author.displayName, 'Minh Anh');
      expect(first.content, 'Đẹp quá');
      expect(first.likeCount, 2);
      expect(first.isLiked, isTrue);
      expect(first.canDelete, isTrue);
      expect(first.createdAt, DateTime.utc(2026, 12, 20, 3));
    });

    test('TC-T110-2: replies null thành danh sách rỗng', () async {
      final (repo, _) = _repo((_) => _json({
            'success': true,
            'data': [_comment('c1')],
            'pagination': {'total': 1},
          }));

      final page = (await repo.fetchComments('t1') as Ok<CommunityPage<PostComment>>).value;

      expect(page.items.single.replies, isEmpty);
    });

    test('phản hồi thiếu pagination là lỗi máy chủ, không throw', () async {
      final (repo, _) = _repo((_) => _data([_comment('c1')]));

      expect((await repo.fetchComments('t1') as Err).failure, isA<ServerFailure>());
    });
  });

  group('viết', () {
    test('TC-T110-3: gửi nội dung kèm khoá chống gửi trùng', () async {
      final (repo, adapter) = _repo((_) => _data(_comment('c9'), status: 201));

      final result = await repo.addComment('t1', content: 'Đẹp quá', idempotencyKey: 'k1');

      expect((result as Ok<PostComment>).value.id, 'c9');
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.toString(), _comments);
      expect(request.data, {'content': 'Đẹp quá', 'replyToCommentId': null});
      expect(request.headers[ApiHeaderInterceptor.idempotencyKeyHeader], 'k1');
    });

    test('TC-T110-4, AC-T110-2: gửi lại sau lỗi mạng giữ nguyên khoá', () async {
      var calls = 0;
      final (repo, adapter) = _repo((o) {
        if (calls++ == 0) throw DioException(requestOptions: o, type: DioExceptionType.receiveTimeout);
        return _data(_comment('c9'), status: 201);
      });

      final first = await repo.addComment('t1', content: 'Đẹp quá', idempotencyKey: 'k1');
      final second = await repo.addComment('t1', content: 'Đẹp quá', idempotencyKey: 'k1');

      expect((first as Err).failure, isA<NetworkFailure>());
      expect(second, isA<Ok<PostComment>>());
      expect(adapter.requests.map((r) => r.headers[ApiHeaderInterceptor.idempotencyKeyHeader]), ['k1', 'k1']);
    });

    test('TC-T110-5, AC-T110-3: trả lời một câu trả lời thì lấy câu gốc theo máy chủ', () async {
      final (repo, adapter) = _repo((_) => _data(_comment('c9', parent: 'c1'), status: 201));

      final result = await repo.addComment('t1', content: 'Cảm ơn', replyToCommentId: 'c2', idempotencyKey: 'k1');

      expect((adapter.requests.single.data as Map)['replyToCommentId'], 'c2');
      expect((result as Ok<PostComment>).value.parentCommentId, 'c1');
    });

    test('TC-T110-8: trả lời bình luận không hợp lệ giữ câu của máy chủ', () async {
      final (repo, _) = _repo((_) => _error(422, 'COMMUNITY_COMMENT_PARENT_INVALID', 'Không trả lời được bình luận này.'));

      final result = await repo.addComment('t1', content: 'a', replyToCommentId: 'c2', idempotencyKey: 'k1');

      final failure = (result as Err).failure as ApiFailure;
      expect(failure.code, 'COMMUNITY_COMMENT_PARENT_INVALID');
      expect(failure.messageVi, 'Không trả lời được bình luận này.');
    });
  });

  group('xoá', () {
    test('TC-T110-6: bình luận không còn thì trả đúng mã lỗi', () async {
      final (repo, adapter) = _repo((_) => _error(404, 'COMMUNITY_COMMENT_NOT_FOUND', 'Không tìm thấy bình luận.'));

      final result = await repo.deleteComment('t1', 'c1');

      expect(((result as Err).failure as ApiFailure).code, 'COMMUNITY_COMMENT_NOT_FOUND');
      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.uri.toString(), '$_comments/c1');
    });

    for (final data in [
      {'mediaId': null, 'deleted': true},
      {'deletedAt': '2026-12-20T03:00:00Z'},
    ]) {
      test('TC-T110-11: xoá xong không phụ thuộc hình dạng data ($data)', () async {
        final (repo, _) = _repo((_) => _data(data));

        expect(await repo.deleteComment('t1', 'c1'), isA<Ok<void>>());
      });
    }
  });

  group('thích', () {
    test('TC-T110-7: thích gửi PUT, lấy số của máy chủ', () async {
      final (repo, adapter) = _repo((_) => _data({'isLiked': true, 'likeCount': 3}));

      final result = await repo.setCommentLiked('t1', 'c1', true);

      expect((result as Ok<({bool isLiked, int likeCount})>).value, (isLiked: true, likeCount: 3));
      expect(adapter.requests.single.method, 'PUT');
      expect(adapter.requests.single.uri.toString(), '$_comments/c1/like');
    });

    test('bỏ thích gửi DELETE', () async {
      final (repo, adapter) = _repo((_) => _data({'isLiked': false, 'likeCount': 2}));

      final result = await repo.setCommentLiked('t1', 'c1', false);

      expect((result as Ok<({bool isLiked, int likeCount})>).value, (isLiked: false, likeCount: 2));
      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.uri.toString(), '$_comments/c1/like');
    });
  });

  test('id được mã hoá trong đường dẫn', () async {
    final (repo, adapter) = _repo((_) => _data({'isLiked': true, 'likeCount': 1}));

    await repo.setCommentLiked('t 1', 'c 1', true);

    expect(adapter.requests.single.uri.path, '/api/app/v1/community/posts/t%201/comments/c%201/like');
  });

  group('gắn vào app', () {
    for (final (name, overrides) in [('bản thật', remoteOverrides), ('bản dev', devOverrides)]) {
      test('TC-T110-9, AC-T110-5: $name dùng bình luận từ backend, hết phiên thì ra bản mới', () {
        final container = ProviderContainer(overrides: overrides);
        addTearDown(container.dispose);
        final before = container.read(commentRepositoryProvider);
        expect(before, isA<RemoteCommentRepository>());

        container.invalidate(communitySessionProvider);

        final after = container.read(commentRepositoryProvider);
        expect(after, isA<RemoteCommentRepository>());
        expect(after, isNot(same(before)));
      });
    }
  });
}
