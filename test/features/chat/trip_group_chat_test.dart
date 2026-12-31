// TASK-037 · nhóm trò chuyện của chuyến: chat-api v0.3 §1.5, §2.12, §3.2, mở từ Quản lý chuyến đi (RD-11d).

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/chat/data/chat_api.dart';
import 'package:travel_connect/features/chat/data/remote_chat_thread_repository.dart';
import 'package:travel_connect/features/chat/domain/chat_thread.dart';
import 'package:travel_connect/features/chat/presentation/chat_thread_screen.dart';

import 'chat_thread_harness.dart';

const _group = ChatThread(id: 'g1', title: 'Đà Nẵng · Hội An', isGroup: true);
const _minh = AuthorRef(accountId: 'a1', displayName: 'Minh Anh', username: 'minhanh');
const _ha = AuthorRef(accountId: 'a2', displayName: 'Hà Trần', username: 'ha_tran');
const _screen = ChatThreadScreen.trip('t1');

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final Object Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({'success': true, 'data': handler(options)}),
      201,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(RemoteChatThreadRepository, _Adapter) _remote(Object Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteChatThreadRepository(ChatApi(client)), adapter);
}

Map<String, Object?> _profile(String id, String name) => {
      'accountId': id,
      'displayName': name,
      'username': null,
      'avatar': null,
      'isFollowing': false,
    };

void main() {
  group('máy chủ', () {
    test('mở nhóm: POST không thân, không khoá; đọc tên và biết là nhóm', () async {
      final (repo, adapter) = _remote((_) => {
            'id': 'g1',
            'kind': 'trip_group',
            'tripId': 't1',
            'title': 'Đà Nẵng · Hội An',
            'participants': [_profile('a1', 'Minh Anh'), _profile('a2', 'Hà Trần')],
            'coverPhoto': null,
            'canSend': true,
            'lastMessage': null,
            'unreadCount': 0,
            'isMuted': false,
            'latestSyncSeq': 0,
          });
      final thread = ((await repo.openTripGroup('t1')) as Ok<ChatThread>).value;

      final request = adapter.requests.single;
      expect((request.method, request.path), ('POST', '/api/app/v1/chat/trips/t1/group'));
      expect(request.data, isNull);
      expect(request.headers.keys, isNot(contains('Idempotency-Key')));
      expect((thread.id, thread.title, thread.isGroup, thread.canSend), ('g1', 'Đà Nẵng · Hội An', true, true));
      expect(thread.other, isNull, reason: 'nhóm không có "người kia"');
    });

    test('tin trong nhóm có người gửi và cờ ẩn vì chặn; máy chủ cũ không trả cờ thì là không ẩn', () async {
      Map<String, Object?> row(int seq, {Object? sender, bool? hidden}) => {
            'id': 'm$seq',
            'conversationId': 'g1',
            'clientMessageId': null,
            'seq': seq,
            'syncSeq': seq,
            'kind': 'text',
            'sender': sender,
            'isMine': false,
            'text': hidden == true ? null : 'Tin $seq',
            'place': null,
            'recalled': false,
            'hiddenByBlock': ?hidden,
            'createdAt': '2026-12-31T02:00:00Z',
          };
      final (repo, _) = _remote((_) => {
            'messages': [row(1, sender: _profile('a1', 'Minh Anh')), row(2, sender: _profile('a2', 'Hà'), hidden: true)],
            'latestSyncSeq': 2,
            'hasMore': false,
          });
      final page = ((await repo.messages('g1')) as Ok<ThreadPage>).value;

      expect([for (final m in page.messages) (m.sender?.displayName, m.hiddenByBlock)], [
        ('Minh Anh', false),
        ('Hà', true),
      ]);
    });
  });

  group('màn', () {
    testWidgets('mở nhóm theo chuyến; tên người gửi hiện một lần đầu mỗi lượt, tin của mình thì không', (tester) async {
      final repo = FakeThreadRepository(
        thread: _group,
        messages: [
          message(1, sender: _minh, text: 'Mai đi sớm nhé'),
          message(2, sender: _minh, text: '7 giờ'),
          message(3, sender: _ha, text: 'Ok'),
          message(4, mine: true, text: 'Được'),
          message(5, sender: _minh, text: 'Chốt'),
        ],
      );
      await pumpThread(tester, repo, screen: _screen);

      expect(repo.log.take(2), ['group t1', 'load']);
      expect(find.text('Đà Nẵng · Hội An'), findsOneWidget);
      expect(find.text('Minh Anh'), findsNWidgets(2));
      expect(find.text('Hà Trần'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Hà Trần.*Ok')), findsWidgets);
    });

    testWidgets('tin của người đã chặn: câu thay thế; người đã xoá tài khoản có tên chung', (tester) async {
      final repo = FakeThreadRepository(
        thread: _group,
        messages: [
          message(1, sender: _minh, hidden: true, kind: ThreadMessageKind.text),
          message(2, text: 'Chào cả nhà'),
        ],
      );
      await pumpThread(tester, repo, screen: _screen);

      expect(find.text('Tin nhắn từ người bạn đã chặn'), findsOneWidget);
      expect(find.text('Tin 1'), findsNothing);
      expect(find.text('Người dùng đã xoá'), findsOneWidget);
    });

    testWidgets('gửi tin trong nhóm như cuộc riêng', (tester) async {
      final repo = FakeThreadRepository(thread: _group);
      await pumpThread(tester, repo, screen: _screen);
      await tester.enterText(find.byType(TextField), 'Chào cả nhà');
      await tester.pump();
      await tester.tap(find.byTooltip('Gửi'));
      await tester.pumpAndSettle();

      expect(repo.logOf('send'), ['send Chào cả nhà']);
      expect(find.text('Chào cả nhà'), findsOneWidget);
    });

    testWidgets('đã rời chuyến: câu của máy chủ, không mời Thử lại', (tester) async {
      final repo = FakeThreadRepository(thread: _group)
        ..onOpen = () async => const Err(ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi.'));
      await pumpThread(tester, repo, screen: _screen);

      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
    });

    testWidgets('chữ 130%, màn 360: tên người gửi dài không tràn', (tester) async {
      const long = AuthorRef(accountId: 'a9', displayName: 'Nguyễn Hoàng Thị Phương Thảo Anh Minh Khánh', username: 'x');
      final repo = FakeThreadRepository(thread: _group, messages: [message(1, sender: long)]);
      await pumpThread(tester, repo, screen: _screen, width: 360, textScale: 1.3);

      expect(tester.takeException(), isNull);
    });
  });
}
