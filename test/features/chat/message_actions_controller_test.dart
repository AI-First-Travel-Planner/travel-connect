// TASK-197 · TC-T197-6 đến 16: tim hiện ngay, thu hồi, dòng trích theo tin gốc, trả lời, kết quả về muộn.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/chat/domain/chat_thread.dart';
import 'package:travel_connect/features/chat/state/chat_thread_controller.dart';

import 'chat_thread_harness.dart';

const ThreadTarget _target = (accountId: peerId, thread: null, tripId: null);

class _Chat {
  _Chat(this.repo) {
    container = ProviderContainer(overrides: threadOverrides(repo, timers: timers), retry: (_, _) => null);
    subscription = container.listen(chatThreadControllerProvider(_target), (_, _) {});
    addTearDown(container.dispose);
  }

  final FakeThreadRepository repo;
  final timers = ManualTimers();
  late final ProviderContainer container;
  late final ProviderSubscription<ChatThreadState> subscription;

  ChatThreadController get controller => container.read(chatThreadControllerProvider(_target).notifier);
  ChatThreadState get state => container.read(chatThreadControllerProvider(_target));

  ThreadMessage operator [](String id) => state.messages.firstWhere((m) => m.id == id);

  /// Số tim và tim của mình đang hiện trên màn.
  (int, bool) heart(String id) {
    final heart = state.heartOf(this[id]);
    return (heart.count, heart.mine);
  }

  bool? quoteRecalled(String id) => this[id].replyTo?.recalled;
}

Future<_Chat> _open(FakeThreadRepository repo) async {
  final chat = _Chat(repo);
  await pumpEventQueue();
  return chat;
}

void main() {
  group('Tim', () {
    test('TC-T197-6: hiện ngay, máy chủ nhận xong và lượt bù sau đó vẫn đúng số', () async {
      final repo = FakeThreadRepository(messages: [message(1, hearts: 1)]);
      final chat = await _open(repo);
      final reply = Completer<Result<void>>();
      repo.onHeart = (_, _) => reply.future;

      final done = chat.controller.setHeart('m1', true);
      expect(chat.heart('m1'), (2, true));
      expect(repo.logOf('heart'), ['heart m1']);

      reply.complete(const Ok(null));
      expect(await done, isNull);
      expect(chat.heart('m1'), (2, true));
      expect(chat['m1'].syncSeq, 1, reason: 'bản của máy chủ ở lượt bù vẫn mới hơn');

      repo.put(message(1, sync: 2, hearts: 2, hearted: true));
      await chat.timers.fire();
      expect(chat.heart('m1'), (2, true));
    });

    test('TC-T197-7: lượt bù đã có tim của mình về trước response thì không cộng hai lần', () async {
      final repo = FakeThreadRepository(messages: [message(1, hearts: 1)]);
      final chat = await _open(repo);
      final reply = Completer<Result<void>>();
      repo.onHeart = (_, _) => reply.future;

      final done = chat.controller.setHeart('m1', true);
      repo.put(message(1, sync: 2, hearts: 2, hearted: true));
      await chat.timers.fire();
      expect(chat.heart('m1'), (2, true));
      reply.complete(const Ok(null));
      await done;
      expect(chat.heart('m1'), (2, true));
    });

    test('TC-T197-8: mất mạng thì trả tim về như cũ và báo lỗi', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2))
        ..onHeart = (_, _) async => const Err(OfflineFailure());
      final chat = await _open(repo);
      final before = chat['m1'];
      expect(await chat.controller.setHeart('m1', true), isA<OfflineFailure>());
      expect(chat.heart('m1'), (0, false));
      expect(chat['m1'], same(before));
    });

    for (final first in <Result<void>>[const Ok(null), const Err(OfflineFailure())]) {
      test('TC-T197-9a: đổi ý khi lượt đầu chưa về thì chờ rồi gửi ý mới; lượt đầu ${first is Ok ? 'được' : 'hỏng'}',
          () async {
        final repo = FakeThreadRepository(messages: messages(1, 2));
        final chat = await _open(repo);
        final reply = Completer<Result<void>>();
        repo.onHeart = (_, on) => on ? reply.future : Future.value(const Ok(null));

        final done = chat.controller.setHeart('m1', true);
        final undone = chat.controller.setHeart('m1', false);
        await pumpEventQueue();
        expect(chat.heart('m1'), (0, false));
        expect(repo.log.where((l) => l.endsWith('heart m1')), ['heart m1']);

        reply.complete(first);
        expect(await done, isNull);
        expect(await undone, isNull);
        expect(repo.log.where((l) => l.endsWith('heart m1')), ['heart m1', 'unheart m1']);
        expect(chat.heart('m1'), (0, false));
      });
    }

    for (final late in <Result<void>>[const Ok(null), const Err(OfflineFailure())]) {
      test('TC-T197-9b: thu hồi tin đang chờ tim; lượt tim về ${late is Ok ? 'được' : 'hỏng'} thì bỏ qua', () async {
        final repo = FakeThreadRepository(messages: [message(1, mine: true)]);
        final chat = await _open(repo);
        final reply = Completer<Result<void>>();
        repo.onHeart = (_, _) => reply.future;

        final hearting = chat.controller.setHeart('m1', true);
        expect(await chat.controller.recall('m1'), isA<Ok<void>>());
        reply.complete(late);
        expect(await hearting, isNull);
        expect(chat['m1'].recalled, isTrue);
        expect(chat.heart('m1'), (0, false));
      });
    }

    test('TC-T197-9c: người kia thu hồi tin đang chờ tim', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2));
      final chat = await _open(repo);
      final reply = Completer<Result<void>>();
      repo.onHeart = (_, _) => reply.future;

      final hearting = chat.controller.setHeart('m1', true);
      repo.acceptRecall('m1');
      await chat.timers.fire();
      expect(chat.heart('m1'), (0, false));
      reply.complete(const Ok(null));
      expect(await hearting, isNull);
      expect(chat.heart('m1'), (0, false));
    });

    test('Thu hồi hỏng rồi thả tim lại khi lượt tim đầu chưa về: không gọi chồng', () async {
      final repo = FakeThreadRepository(messages: [message(1, mine: true)])
        ..onRecall = (_) async => const Err(OfflineFailure());
      final chat = await _open(repo);
      final reply = Completer<Result<void>>();
      repo.onHeart = (_, _) => reply.future;

      final first = chat.controller.setHeart('m1', true);
      await chat.controller.recall('m1');
      expect(chat.heart('m1'), (0, false));
      await chat.controller.setHeart('m1', true);
      expect(repo.logOf('heart'), ['heart m1']);
      reply.complete(const Ok(null));
      expect(await first, isNull);
      expect(chat.heart('m1'), (1, true));
    });
  });

  group('Thu hồi', () {
    test('TC-T197-10: chờ máy chủ rồi mới đổi tin; dòng trích và thanh trả lời đổi theo, mốc bù giữ nguyên', () async {
      final mine = message(2, mine: true, text: 'Đi không?');
      final repo = FakeThreadRepository(messages: [message(1), mine, message(3, reply: quoteOf(mine))]);
      final chat = await _open(repo);
      chat.controller.startReply('m2');
      final reply = Completer<Result<ThreadMessage>>();
      repo.onRecall = (_) => reply.future;

      final done = chat.controller.recall('m2');
      expect(chat.state.recalling, {'m2'});
      expect(chat['m2'].recalled, isFalse);
      expect(await chat.controller.recall('m2'), isNull, reason: 'đang thu hồi rồi');
      expect(repo.logOf('recall'), ['recall m2']);

      reply.complete(Ok(message(2, sync: 4, mine: true, recalled: true)));
      expect(await done, isA<Ok<void>>());
      expect(chat.state.recalling, isEmpty);
      expect((chat['m2'].recalled, chat['m2'].text), (true, null));
      expect(chat.quoteRecalled('m3'), isTrue);
      expect(chat.state.replyingTo?.recalled, isTrue);

      await chat.timers.fire();
      expect(repo.logOf('since'), ['since 3']);
    });

    test('TC-T197-11: mất mạng thì tin như cũ và báo lỗi', () async {
      final repo = FakeThreadRepository(messages: [message(1, mine: true, text: 'Đi')])
        ..onRecall = (_) async => const Err(OfflineFailure());
      final chat = await _open(repo);
      expect((await chat.controller.recall('m1') as Err).failure, isA<OfflineFailure>());
      expect((chat['m1'].recalled, chat['m1'].text), (false, 'Đi'));
      expect(chat.state.recalling, isEmpty);
    });

    test('TC-T197-11: không còn cuộc thì chuyển sang không mở được, không báo thêm', () async {
      final repo = FakeThreadRepository(messages: [message(1, mine: true)])
        ..onRecall = (_) async => const Err(notFound);
      final chat = await _open(repo);
      expect(await chat.controller.recall('m1'), isNull);
      expect(chat.state.phase, ThreadPhase.unavailable);
    });

    test('AC-T197-16: thả tim khi không còn cuộc cũng vậy', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2))..onHeart = (_, _) async => const Err(notFound);
      final chat = await _open(repo);
      expect(await chat.controller.setHeart('m1', true), isNull);
      expect(chat.state.phase, ThreadPhase.unavailable);
    });

    test('Lượt bù đã báo thu hồi xong mà response mất mạng: tính là đã thu hồi', () async {
      final repo = FakeThreadRepository(messages: [message(1, mine: true)]);
      final chat = await _open(repo);
      final reply = Completer<Result<ThreadMessage>>();
      repo.onRecall = (_) => reply.future;
      final done = chat.controller.recall('m1');
      repo.acceptRecall('m1');
      await chat.timers.fire();
      reply.complete(const Err(OfflineFailure()));
      expect(await done, isA<Ok<void>>());
      expect(chat['m1'].recalled, isTrue);
    });

    test('Tải lại cả trang bằng bản chụp trước lúc thu hồi thì tin không hiện lại chữ', () async {
      final repo = FakeThreadRepository(messages: [message(1), message(2, mine: true, text: 'Đi')]);
      final chat = await _open(repo);
      final snapshot = repo.page();
      final reload = Completer<Result<ThreadPage>>();
      repo.onMessages = (_, since) => since != null ? Future.value(const Err(syncTooOld)) : reload.future;
      await chat.timers.fire();
      expect(await chat.controller.recall('m2'), isA<Ok<void>>());
      reload.complete(Ok(snapshot));
      await pumpEventQueue();
      expect((chat['m2'].recalled, chat['m2'].text), (true, null));
    });

    test('Không thu hồi được tin của người khác', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2));
      final chat = await _open(repo);
      expect(await chat.controller.recall('m1'), isNull);
      expect(repo.logOf('recall'), isEmpty);
    });

    test('TC-T197-12: tin gốc chưa tải tới vẫn đổi dòng trích, cả ở trang cũ tải sau', () async {
      final old = message(45, text: 'Đi không?');
      final repo = FakeThreadRepository(messages: [
        ...messages(1, 44),
        old,
        ...messages(46, 119),
        message(120, reply: quoteOf(old)),
        ...messages(121, 130),
      ]);
      final chat = await _open(repo);
      expect(chat.state.messages.first.seq, 101);
      expect(chat.quoteRecalled('m120'), isFalse);

      repo.acceptRecall('m45');
      await chat.timers.fire();
      expect(chat.state.messages.any((m) => m.id == 'm45'), isFalse);
      expect(chat.quoteRecalled('m120'), isTrue);

      // Bản chụp trước lúc thu hồi.
      repo.onMessages = (_, _) async => Ok(ThreadPage(
            messages: [
              for (var i = 71; i <= 100; i++) i == 80 ? message(80, reply: quoteOf(old)) : message(i),
            ],
            latestSyncSeq: 130,
            hasMore: true,
          ));
      await chat.controller.loadOlder();
      expect(chat.quoteRecalled('m80'), isTrue);
    });
  });

  group('Trả lời', () {
    test('TC-T197-13: gửi lại giữ nguyên tin gốc và khoá; tin sau không kèm', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2))
        ..onSend = (_, _) async => const Err(OfflineFailure());
      final chat = await _open(repo);
      chat.controller.startReply('m2');
      expect(chat.state.replyingTo?.id, 'm2');

      final sending = chat.controller.send('Ừ');
      expect(chat.state.replyingTo, isNull, reason: 'thanh trả lời đóng ngay');
      expect(chat.state.pending.single.replyTo?.id, 'm2');
      await sending;
      repo.onSend = null;
      await chat.controller.resend(chat.state.pending.single.clientMessageId);
      await chat.controller.send('Nữa');

      expect(repo.logOf('send'), ['send Ừ', 'send Ừ', 'send Nữa']);
      expect(repo.replies, ['m2', 'm2', null]);
      expect(repo.sendKeys[0], repo.sendKeys[1]);
      expect([for (final m in chat.state.messages.skip(2)) m.replyTo?.messageId], ['m2', null]);
    });

    test('Chọn tin khác thì thay, Thôi trả lời thì bỏ', () async {
      final chat = await _open(FakeThreadRepository(messages: messages(1, 2)));
      chat.controller
        ..startReply('m1')
        ..startReply('m2');
      expect(chat.state.replyingTo?.id, 'm2');
      chat.controller.stopReply();
      expect(chat.state.replyingTo, isNull);
    });

    test('Tin gốc của tin chưa gửi được bị thu hồi thì dòng trích của nó cũng đổi', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2))
        ..onSend = (_, _) async => const Err(OfflineFailure());
      final chat = await _open(repo);
      chat.controller.startReply('m2');
      await chat.controller.send('Ừ');
      repo.acceptRecall('m2');
      await chat.timers.fire();
      expect(chat.state.pending.single.replyTo?.recalled, isTrue);
    });

    test('TC-T197-14: tin gốc không còn thì không gửi lại được', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2))..onSend = (_, _) async => const Err(replyGone);
      final chat = await _open(repo);
      chat.controller.startReply('m2');
      await chat.controller.send('Ừ');
      final pending = chat.state.pending.single;
      expect((pending.failure?.displayMessage, pending.canResend), (replyGone.messageVi, false));
    });

    test('Người kia đã xoá tài khoản thì không trả lời được, bỏ thanh trả lời', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2));
      final chat = await _open(repo);
      final reply = Completer<Result<ThreadMessage>>();
      repo.onSend = (_, _) => reply.future;
      final sending = chat.controller.send('Ừ');
      chat.controller.startReply('m2');
      reply.complete(const Err(recipientGone));
      await sending;
      expect(chat.state.replyingTo, isNull);
      chat.controller.startReply('m2');
      expect(chat.state.replyingTo, isNull);
    });

    test('TC-T197-16: phải tải lại cả trang thì vẫn đang trả lời', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = await _open(repo);
      chat.controller.startReply('m2');
      repo.onMessages = (_, since) async => since != null ? const Err(syncTooOld) : Ok(repo.page());
      await chat.timers.fire();
      expect(repo.logOf('load'), hasLength(2));
      expect(chat.state.replyingTo?.id, 'm2');
    });
  });

  group('TC-T197-15: kết quả về muộn bị bỏ', () {
    Future<void> check(
      Future<void> Function(_Chat chat) leave, {
      Result<void> lateHeart = const Err(OfflineFailure()),
      Result<ThreadMessage> lateRecall = const Err(OfflineFailure()),
    }) async {
      final repo = FakeThreadRepository(messages: [message(1), message(2, mine: true)]);
      final chat = await _open(repo);
      final (heart, recall) = (Completer<Result<void>>(), Completer<Result<ThreadMessage>>());
      repo
        ..onHeart = ((_, _) => heart.future)
        ..onRecall = (_) => recall.future;
      chat.controller.startReply('m1');
      final hearting = chat.controller.setHeart('m1', true);
      final recalling = chat.controller.recall('m2');

      await leave(chat);
      expect(chat.state.replyingTo, isNull);
      expect(chat.state.recalling, isEmpty);
      final before = chat.state.messages;
      heart.complete(lateHeart);
      recall.complete(lateRecall);
      expect(await hearting, isNull);
      expect(await recalling, isNull);
      expect(chat.state.messages, same(before));
    }

    Future<void> block(_Chat chat) async {
      await chat.container.read(communityInteractionsProvider.notifier).setBlocked(peerId, true);
      expect(chat.state.phase, ThreadPhase.blocked);
    }

    test('mình chặn người kia', () => check(block));

    test('mình chặn người kia, máy chủ vẫn nhận', () => check(
          block,
          lateHeart: const Ok(null),
          lateRecall: Ok(message(2, sync: 3, mine: true, recalled: true)),
        ));

    test('rời màn khi đang chờ', () async {
      final repo = FakeThreadRepository(messages: [message(1), message(2, mine: true)]);
      final chat = await _open(repo);
      final (heart, recall) = (Completer<Result<void>>(), Completer<Result<ThreadMessage>>());
      repo
        ..onHeart = ((_, _) => heart.future)
        ..onRecall = (_) => recall.future;
      final hearting = chat.controller.setHeart('m1', true);
      final recalling = chat.controller.recall('m2');
      chat.subscription.close();
      await pumpEventQueue();
      heart.complete(const Err(OfflineFailure()));
      recall.complete(const Err(OfflineFailure()));
      expect(await hearting, isNull);
      expect(await recalling, isNull);
    });

    test('đổi tài khoản', () => check((chat) async {
          chat.container.invalidate(communitySessionProvider);
          await pumpEventQueue();
          expect(chat.heart('m1'), (0, false));
        }));
  });
}
