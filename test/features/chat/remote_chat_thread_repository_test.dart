// TASK-136 · TC-T136-1 đến 5: cuộc trò chuyện riêng qua chat-api v0.1 §2.2, §2.4, §2.5, §2.8.
// TASK-197 · TC-T197-1 đến 5: tim, thu hồi, trả lời qua v0.3 §2.5 đến §2.7, §3.1, §3.2.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/chat/data/chat_api.dart';
import 'package:travel_connect/features/chat/data/dto/chat_dto.dart';
import 'package:travel_connect/features/chat/data/remote_chat_thread_repository.dart';
import 'package:travel_connect/features/chat/domain/chat_thread.dart';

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

(RemoteChatThreadRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteChatThreadRepository(ChatApi(client)), adapter);
}

Map<String, Object?> _conversation({bool canSend = true, List<Object?>? participants}) => {
      'id': 'c1',
      'kind': 'direct',
      'title': 'Minh Anh',
      'participants': participants ??
          [
            {
              'accountId': 'a1',
              'displayName': 'Minh Anh',
              'username': 'minhanh',
              'avatar': {'url': 'https://img/a.jpg', 'thumbUrl': 'https://img/a-thumb.jpg'},
              'isFollowing': true,
            },
          ],
      'canSend': canSend,
      'lastMessage': null,
      'unreadCount': 0,
      'isMuted': false,
      'latestSyncSeq': 0,
    };

Map<String, Object?> _message(
  int seq, {
  String kind = 'text',
  String? text = 'Chào bạn',
  Object? place,
  bool isMine = false,
  bool recalled = false,
  int? syncSeq,
}) =>
    {
      'id': 'm$seq',
      'conversationId': 'c1',
      'clientMessageId': isMine ? 'k$seq' : null,
      'seq': seq,
      'syncSeq': syncSeq ?? seq,
      'kind': kind,
      'sender': null,
      'isMine': isMine,
      'text': text,
      'image': null,
      'imageUnavailable': false,
      'place': place,
      'post': null,
      'postUnavailable': false,
      'replyTo': null,
      'heartCount': 0,
      'isHeartedByMe': false,
      'recalled': recalled,
      'createdAt': '2026-12-30T02:15:00Z',
    };

Map<String, Object?> _page(List<Object?> messages, {int latestSyncSeq = 45, bool hasMore = false}) =>
    {'messages': messages, 'latestSyncSeq': latestSyncSeq, 'hasMore': hasMore};

T _ok<T>(Result<T> result) => (result as Ok<T>).value;
Failure _err(Result<Object?> result) => (result as Err).failure;

void main() {
  test('TC-T136-1: mở cuộc gửi accountId, không có Idempotency-Key; 201 và 200 đọc như nhau', () async {
    for (final status in [201, 200]) {
      final (repo, http) = _repo((_) => _data(_conversation(), status: status));

      final thread = _ok(await repo.openDirect('a1'));

      final sent = http.requests.single;
      expect((sent.method, sent.path), ('POST', '/api/app/v1/chat/direct'));
      expect(sent.data, {'accountId': 'a1'});
      expect(sent.headers.keys, isNot(contains(ApiHeaderInterceptor.idempotencyKeyHeader)));
      expect((thread.id, thread.title, thread.other?.username, thread.canSend), ('c1', 'Minh Anh', 'minhanh', true));
      expect(thread.other?.avatar?.url, 'https://img/a-thumb.jpg');
    }
  });

  test('TC-T136-1: người kia đã xoá tài khoản thì không có người, không gửi được', () async {
    final (repo, _) = _repo((_) => _data(_conversation(canSend: false, participants: const [])));
    final thread = _ok(await repo.openDirect('a1'));
    expect((thread.other, thread.canSend), (null, false));
  });

  test('TC-T136-2: tải đầu, tin cũ, bù tin gửi đúng query và đọc đúng mốc', () async {
    final (repo, http) = _repo((_) => _data(_page([_message(1)], latestSyncSeq: 45, hasMore: true)));

    final first = _ok(await repo.messages('c1'));
    await repo.messages('c1', before: 31);
    await repo.messages('c1', since: 45);

    expect({for (final r in http.requests) (r.method, r.path)}, {('GET', '/api/app/v1/chat/conversations/c1/messages')});
    expect([for (final r in http.requests) r.queryParameters], [
      {'limit': 30},
      {'before': 31, 'limit': 30},
      {'since': 45},
    ]);
    expect((first.latestSyncSeq, first.hasMore, first.messages.single.seq), (45, true, 1));
  });

  test('TC-T136-3: đủ các loại tin, loại lạ không làm hỏng danh sách', () async {
    final (repo, _) = _repo((_) => _data(_page([
          _message(1, isMine: true),
          _message(2, kind: 'image', text: null),
          _message(3, kind: 'place', text: 'Đi không?', place: {'placeId': 'p1', 'name': 'Bà Nà', 'type': 'attraction'}),
          _message(4, kind: 'post', text: null),
          _message(5, kind: 'poll', text: null),
          _message(6, text: null, recalled: true, syncSeq: 60),
        ])));

    final messages = _ok(await repo.messages('c1')).messages;

    expect([for (final m in messages) m.kind], [
      ThreadMessageKind.text,
      ThreadMessageKind.image,
      ThreadMessageKind.place,
      ThreadMessageKind.post,
      ThreadMessageKind.unknown,
      ThreadMessageKind.text,
    ]);
    expect((messages[0].isMine, messages[0].clientMessageId, messages[0].text), (true, 'k1', 'Chào bạn'));
    expect((messages[2].placeName, messages[2].text), ('Bà Nà', 'Đi không?'));
    expect((messages[5].recalled, messages[5].text, messages[5].syncSeq), (true, null, 60));
    expect(messages[0].createdAt, DateTime.utc(2026, 12, 30, 2, 15));
  });

  test('TC-T136-4: gửi tin kèm clientMessageId, Idempotency-Key; đã đọc gửi upToSeq', () async {
    final (repo, http) = _repo((r) => r.path.endsWith('/read')
        ? _data({'unreadCount': 0})
        : _data(_message(46, isMine: true), status: 201));

    final sent = _ok(await repo.send('c1', clientMessageId: 'k46', text: 'Chào bạn', idempotencyKey: 'idem-1'));
    final read = await repo.markRead('c1', 42);

    final [post, mark] = http.requests;
    expect((post.method, post.path), ('POST', '/api/app/v1/chat/conversations/c1/messages'));
    expect(post.data, {'clientMessageId': 'k46', 'text': 'Chào bạn'});
    expect(post.headers[ApiHeaderInterceptor.idempotencyKeyHeader], 'idem-1');
    expect((sent.seq, sent.clientMessageId), (46, 'k46'));
    expect((mark.method, mark.path), ('POST', '/api/app/v1/chat/conversations/c1/read'));
    expect(mark.data, {'upToSeq': 42});
    expect(mark.headers.keys, isNot(contains(ApiHeaderInterceptor.idempotencyKeyHeader)));
    expect(read, isA<Ok<void>>());
  });

  test('TC-T136-5: lỗi nghiệp vụ giữ mã và câu của máy chủ', () async {
    for (final (status, code) in [
      (404, 'CHAT_CONVERSATION_NOT_FOUND'),
      (409, 'CHAT_SYNC_TOO_OLD'),
      (422, 'CHAT_MESSAGE_INVALID'),
      (429, 'COMMON_RATE_LIMITED'),
    ]) {
      final (repo, _) = _repo((_) => _json({
            'success': false,
            'error': {'code': code, 'messageVi': 'Câu của máy chủ'},
          }, status: status));
      for (final result in <Result<Object?>>[
        await repo.openDirect('a1'),
        await repo.messages('c1'),
        await repo.send('c1', clientMessageId: 'k', text: 'x', idempotencyKey: 'i'),
        await repo.markRead('c1', 1),
      ]) {
        expect((_err(result) as ApiFailure).code, code);
        expect(_err(result).displayMessage, 'Câu của máy chủ');
      }
    }
  });

  test('TC-T136-5: 500 và dữ liệu sai hình dạng là lỗi máy chủ, không kèm chữ của tin', () async {
    for (final reply in <ResponseBody Function()>[
      () => _json({
            'success': false,
            'error': {'code': 'COMMON_INTERNAL', 'messageVi': 'Lỗi'},
          }, status: 500),
      () => ResponseBody.fromString('<html>', 500),
      () => _data(_page([
            {'seq': 'hỏng', 'text': 'Bí mật'},
          ])),
    ]) {
      final (repo, _) = _repo((_) => reply());
      final failure = _err(await repo.messages('c1'));
      expect(failure, isA<ServerFailure>());
      expect('$failure ${failure.displayMessage}', isNot(contains('Bí mật')));
    }
  });

  group('TASK-197', () {
    Map<String, Object?> quote({Object? senderId = 'a1', bool isMine = false, bool recalled = false}) => {
          'messageId': 'm2',
          'seq': 2,
          'preview': 'Đi không?',
          'senderId': senderId,
          'isMine': isMine,
          'recalled': recalled,
        };

    test('TC-T197-1: thả tim, bỏ tim gọi đúng đường dẫn, không thân, không khoá', () async {
      final (repo, http) = _repo((r) => _data(
          r.method == 'PUT' ? {'heartCount': 1, 'isHeartedByMe': true} : {'heartCount': 0, 'isHeartedByMe': false}));

      expect(await repo.setHeart('c1', 'm5', true), isA<Ok<void>>());
      expect(await repo.setHeart('c1', 'm5', false), isA<Ok<void>>());

      const path = '/api/app/v1/chat/conversations/c1/messages/m5/heart';
      expect([for (final r in http.requests) (r.method, r.path)], [('PUT', path), ('DELETE', path)]);
      for (final r in http.requests) {
        expect(r.data, isNull);
        expect(r.headers.keys, isNot(contains(ApiHeaderInterceptor.idempotencyKeyHeader)));
      }
    });

    test('TC-T197-2: thu hồi; tin đã thu hồi hoặc bị ẩn vì chặn thì không tim, không trích', () async {
      Map<String, Object?> gone(int seq, {bool recalled = false, bool hidden = false, bool isMine = false}) => {
            ..._message(seq, text: null, recalled: recalled, isMine: isMine),
            'hiddenByBlock': hidden,
            'replyTo': quote(),
            'heartCount': 2,
            'isHeartedByMe': true,
          };
      final (repo, http) = _repo((r) => _data(r.method == 'DELETE'
          ? gone(5, recalled: true, isMine: true)
          : _page([gone(6, recalled: true), gone(7, hidden: true)])));

      final mine = _ok(await repo.recall('c1', 'm5'));
      final others = _ok(await repo.messages('c1')).messages;

      final sent = http.requests.first;
      expect((sent.method, sent.path), ('DELETE', '/api/app/v1/chat/conversations/c1/messages/m5'));
      expect(mine.recalled, isTrue);
      expect([for (final m in [mine, ...others]) (m.heartCount, m.isHeartedByMe, m.replyTo)],
          List.filled(3, (0, false, null)));
    });

    test('TC-T197-3: trả lời gửi kèm tin gốc; không trả lời thì không có khoá đó', () async {
      final (repo, http) = _repo((_) => _data(_message(46, isMine: true), status: 201));
      await repo.send('c1', clientMessageId: 'k', text: 'Ừ', idempotencyKey: 'i', replyToMessageId: 'm2');
      await repo.send('c1', clientMessageId: 'k', text: 'Ừ', idempotencyKey: 'i');
      expect(http.requests.first.data, {'clientMessageId': 'k', 'text': 'Ừ', 'replyToMessageId': 'm2'});
      expect((http.requests.last.data as Map).keys, isNot(contains('replyToMessageId')));
    });

    test('TC-T197-4: đọc tim và dòng trích; thiếu cả ba khoá thì là không có', () async {
      final bare = _message(4)
        ..remove('heartCount')
        ..remove('isHeartedByMe')
        ..remove('replyTo');
      final (repo, _) = _repo((_) => _data(_page([
            {..._message(1), 'heartCount': 3, 'isHeartedByMe': true, 'replyTo': quote(isMine: true, recalled: true)},
            {..._message(2), 'replyTo': quote(senderId: null)},
            _message(3),
            bare,
          ])));

      final [full, unknown, plain, old] = _ok(await repo.messages('c1')).messages;

      expect((full.heartCount, full.isHeartedByMe), (3, true));
      final reply = full.replyTo!;
      expect((reply.messageId, reply.preview, reply.senderId, reply.isMine, reply.recalled),
          ('m2', 'Đi không?', 'a1', true, true));
      expect((unknown.replyTo?.preview, unknown.replyTo?.senderId), ('Đi không?', null));
      for (final m in [plain, old]) {
        expect((m.heartCount, m.isHeartedByMe, m.replyTo), (0, false, null));
      }
    });

    test('TC-T197-4: mở nhóm đọc ra thành viên', () async {
      Map<String, Object?> person(String id, String name) =>
          {'accountId': id, 'displayName': name, 'username': null, 'avatar': null, 'isFollowing': false};
      final (repo, _) = _repo((_) => _data({
            ..._conversation(participants: [person('a1', 'Minh Anh'), person('a2', 'Hà Trần')]),
            'kind': 'trip_group',
          }));
      final thread = _ok(await repo.openTripGroup('t1'));
      expect([for (final p in thread.members) (p.accountId, p.displayName)], [('a1', 'Minh Anh'), ('a2', 'Hà Trần')]);
    });

    test('TC-T197-5: lỗi của tim và thu hồi giữ mã và câu của máy chủ', () async {
      for (final (status, code) in [
        (404, 'CHAT_MESSAGE_NOT_FOUND'),
        (409, 'CHAT_MESSAGE_RECALLED'),
        (403, 'CHAT_NOT_MESSAGE_AUTHOR'),
      ]) {
        final (repo, _) = _repo((_) => _json({
              'success': false,
              'error': {'code': code, 'messageVi': 'Câu của máy chủ'},
            }, status: status));
        for (final result in <Result<Object?>>[
          await repo.setHeart('c1', 'm5', true),
          await repo.setHeart('c1', 'm5', false),
          await repo.recall('c1', 'm5'),
        ]) {
          expect((_err(result) as ApiFailure).code, code);
          expect(_err(result).displayMessage, 'Câu của máy chủ');
        }
      }
    });

    test('NFR-02: in dòng trích ra chữ thì không lộ nội dung', () {
      final dto = ChatMessageDto.fromJson({..._message(1), 'replyTo': quote()});
      expect('$dto ${dto.replyTo}', isNot(contains('Đi không?')));
    });
  });

  test('NFR-02: in DTO và mô hình ra chữ thì không lộ nội dung tin', () {
    final dto = ChatMessageDto.fromJson(_message(1, text: 'Bí mật'));
    expect('$dto', isNot(contains('Bí mật')));
    expect('${ChatMessagePageDto.fromJson(_page([_message(1, text: 'Bí mật')]))}', isNot(contains('Bí mật')));
  });
}
