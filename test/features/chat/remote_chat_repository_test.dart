// TASK-196 · TC-T196-1 đến 6: danh sách, tìm, người để nhắn, mở nhắn riêng qua chat-api v0.1 §2.1, §2.2, §2.3, §2.10.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/chat/data/chat_api.dart';
import 'package:travel_connect/features/chat/data/dto/chat_dto.dart';
import 'package:travel_connect/features/chat/data/remote_chat_repository.dart';
import 'package:travel_connect/features/chat/domain/chat_models.dart';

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

ResponseBody _page(List<Object?> rows, {int total = 45}) => _json({
      'success': true,
      'data': rows,
      'pagination': {'total': total, 'limit': 30, 'offset': 0},
      'error': null,
    });

(RemoteChatRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteChatRepository(ChatApi(client)), adapter);
}

const _minhAnh = {
  'accountId': 'a1',
  'displayName': 'Minh Anh',
  'username': 'minhanh',
  'avatar': {'url': 'https://img/a.jpg', 'thumbUrl': 'https://img/a-thumb.jpg'},
  'isFollowing': true,
};

const _last = {
  'id': 'm9',
  'seq': 9,
  'kind': 'text',
  'preview': 'Hẹn gặp ở bến xe',
  'senderId': 'me',
  'isMine': true,
  'createdAt': '2026-12-30T02:15:00Z',
  'recalled': false,
};

Map<String, Object?> _conversation(
  String id, {
  String kind = 'direct',
  String title = 'Minh Anh',
  List<Object?> participants = const [_minhAnh],
  Object? last = _last,
  bool canSend = true,
}) =>
    {
      'id': id,
      'kind': kind,
      'title': title,
      'participants': participants,
      'lastMessage': last,
      'unreadCount': 3,
      'isMuted': true,
      'canSend': canSend,
      'latestSyncSeq': 9,
      'createdAt': '2026-12-01T00:00:00Z',
    };

Map<String, Object?> _hit(String conversationId, String title, {bool isMine = false}) => {
      'conversationId': conversationId,
      'conversationTitle': title,
      'messageId': 'm-$conversationId',
      'seq': 4,
      'preview': 'Bí mật ở $conversationId',
      'isMine': isMine,
      'createdAt': '2026-12-29T02:15:00Z',
    };

T _ok<T>(Result<T> result) => (result as Ok<T>).value;
Failure _err(Result<Object?> result) => (result as Err).failure;

void main() {
  test('TC-T196-1: danh sách gửi limit, offset và đọc đúng từng trường', () async {
    final (repo, http) = _repo((_) => _page([_conversation('c1')]));

    final page = _ok(await repo.listConversations(offset: 30));

    final sent = http.requests.single;
    expect((sent.method, sent.path), ('GET', '/api/app/v1/chat/conversations'));
    expect(sent.queryParameters, {'limit': 30, 'offset': 30});
    expect((page.total, page.received), (45, 1));
    final c = page.items.single;
    expect((c.id, c.kind, c.title, c.unreadCount, c.muted, c.canSend),
        ('c1', ConversationKind.direct, 'Minh Anh', 3, true, true));
    expect((c.other?.accountId, c.other?.username, c.other?.avatar?.url), ('a1', 'minhanh', 'https://img/a-thumb.jpg'));
    expect((c.lastMessage?.preview, c.lastMessage?.isMine), ('Hẹn gặp ở bến xe', true));
    expect(c.lastMessage?.createdAt, DateTime.utc(2026, 12, 30, 2, 15));
  });

  test('TC-T196-2: loại lạ bị bỏ nhưng vẫn tính vào số dòng; chưa có tin, đã xoá tài khoản đọc được', () async {
    final (repo, _) = _repo((_) => _page([
          _conversation('g1', kind: 'trip_group'),
          _conversation('c2', last: null),
          _conversation('c3', title: 'Người dùng đã xoá', participants: const [], canSend: false),
        ], total: 3));

    final page = _ok(await repo.listConversations());

    expect((page.received, page.total), (3, 3));
    expect([for (final c in page.items) c.id], ['c2', 'c3']);
    expect(page.items.first.lastMessage, isNull);
    final gone = page.items.last;
    expect((gone.other, gone.canSend, gone.title), (null, false, 'Người dùng đã xoá'));
    expect((gone.thread.id, gone.thread.other, gone.thread.canSend), ('c3', null, false));
  });

  test('TC-T196-3: danh sách nhóm rỗng, không gọi mạng', () async {
    final (repo, http) = _repo((_) => fail('không được gọi mạng'));
    final page = _ok(await repo.listConversations(kind: ConversationKind.tripGroup));
    expect((page.items.length, page.total), (0, 0));
    expect(http.requests, isEmpty);
  });

  test('TC-T196-4: tìm; tin thuộc cuộc trong kết quả có đủ người kia, không thì chỉ có mã và tên', () async {
    final (repo, http) = _repo((_) => _json({
          'success': true,
          'data': {
            'conversations': [_conversation('c1'), _conversation('g1', kind: 'trip_group')],
            'messages': [_hit('c1', 'Minh Anh', isMine: true), _hit('c7', 'Thu Hà')],
          },
        }));

    final result = _ok(await repo.search('minh'));

    final sent = http.requests.single;
    expect((sent.method, sent.path), ('GET', '/api/app/v1/chat/search'));
    expect(sent.queryParameters, {'q': 'minh', 'limit': 50});
    expect([for (final c in result.conversations) c.id], ['c1']);
    final [mine, theirs] = result.messages;
    expect((mine.conversation.id, mine.conversation.other?.accountId, mine.isMine), ('c1', 'a1', true));
    expect((mine.messageId, mine.text, mine.createdAt), ('m-c1', 'Bí mật ở c1', DateTime.utc(2026, 12, 29, 2, 15)));
    expect((theirs.conversation.id, theirs.conversation.title, theirs.conversation.other), ('c7', 'Thu Hà', null));
    expect((theirs.isMine, theirs.senderName, theirs.conversation.canSend), (false, 'Thu Hà', true));
  });

  test('TC-T196-5: người để nhắn theo trang; mở nhắn riêng không có Idempotency-Key', () async {
    final (repo, http) = _repo((r) => r.method == 'POST'
        ? _json({'success': true, 'data': _conversation('c1', last: null)}, status: 201)
        : _page([_minhAnh], total: 51));

    final people = _ok(await repo.contacts(offset: 50));
    final opened = _ok(await repo.openDirect('a1'));

    final [get, post] = http.requests;
    expect((get.method, get.path), ('GET', '/api/app/v1/chat/contacts'));
    expect(get.queryParameters, {'limit': 50, 'offset': 50});
    expect((people.total, people.items.single.accountId, people.items.single.displayName), (51, 'a1', 'Minh Anh'));
    expect(post.path, '/api/app/v1/chat/direct');
    expect(post.data, {'accountId': 'a1'});
    expect(post.headers.keys, isNot(contains(ApiHeaderInterceptor.idempotencyKeyHeader)));
    expect((opened.id, opened.other?.accountId, opened.lastMessage), ('c1', 'a1', null));
  });

  group('TC-T196-6', () {
    List<Future<Result<Object?>>> calls(RemoteChatRepository repo) =>
        [repo.listConversations(), repo.contacts(), repo.search('minh'), repo.openDirect('a1')];

    test('404 giữ mã và câu của máy chủ', () async {
      final (repo, _) = _repo((_) => _json({
            'success': false,
            'error': {'code': 'COMMUNITY_PROFILE_NOT_FOUND', 'messageVi': 'Không tìm thấy người dùng.'},
          }, status: 404));
      for (final result in await Future.wait(calls(repo))) {
        expect((_err(result) as ApiFailure).code, 'COMMUNITY_PROFILE_NOT_FOUND');
        expect(_err(result).displayMessage, 'Không tìm thấy người dùng.');
      }
    });

    test('500 là lỗi máy chủ, mất mạng là lỗi mạng', () async {
      final (down, _) = _repo((_) => ResponseBody.fromString('<html>', 500));
      for (final result in await Future.wait(calls(down))) {
        expect(_err(result), isA<ServerFailure>());
      }
      final (offline, _) =
          _repo((r) => throw DioException(requestOptions: r, type: DioExceptionType.connectionError));
      for (final result in await Future.wait(calls(offline))) {
        expect(_err(result), isA<OfflineFailure>());
      }
    });

    test('thiếu pagination hoặc dữ liệu sai hình dạng là lỗi máy chủ, không kèm chữ của tin', () async {
      final (noTotal, _) = _repo((_) => _json({
            'success': true,
            'data': [_conversation('c1')],
          }));
      expect(_err(await noTotal.listConversations()), isA<ServerFailure>());
      expect(_err(await noTotal.contacts()), isA<ServerFailure>());

      final (broken, _) = _repo((_) => _page([
            {'id': 5, 'title': 'Bí mật'},
          ]));
      for (final result in await Future.wait(calls(broken))) {
        expect(_err(result), isA<ServerFailure>());
        expect('${_err(result)} ${_err(result).displayMessage}', isNot(contains('Bí mật')));
      }
    });
  });

  test('NFR-02: in DTO ra chữ thì không lộ tin cuối, tin tìm được', () {
    expect('${ConversationDto.fromJson(_conversation('c1'))}', isNot(contains('Hẹn gặp')));
    expect(
      '${ChatSearchDto.fromJson({
            'conversations': [_conversation('c1')],
            'messages': [_hit('c1', 'Minh Anh')],
          })}',
      isNot(anyOf(contains('Hẹn gặp'), contains('Bí mật'))),
    );
  });
}
