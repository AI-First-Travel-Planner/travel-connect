// TASK-136 · TC-T136-6 đến 16, 29, 30: mốc bù tin, ghép tin, hàng gửi, nhịp hỏi, đã đọc, chặn, hết phiên.

import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/chat/domain/chat_thread.dart';
import 'package:travel_connect/features/chat/state/chat_thread_controller.dart';

import 'chat_thread_harness.dart';

const _s = Duration(seconds: 1);

class _Chat {
  _Chat(this.repo, {MockCommunityRepository? community, this.target = (accountId: peerId, thread: null, tripId: null)}) {
    container = ProviderContainer(
      overrides: threadOverrides(repo, timers: timers, community: community),
      retry: (_, _) => null,
    );
    _subscription = container.listen(chatThreadControllerProvider(target), (_, _) {});
    addTearDown(container.dispose);
  }

  final FakeThreadRepository repo;
  final ThreadTarget target;
  final timers = ManualTimers();
  late final ProviderContainer container;
  late final ProviderSubscription<ChatThreadState> _subscription;

  ChatThreadController get controller => container.read(chatThreadControllerProvider(target).notifier);
  ChatThreadState get state => container.read(chatThreadControllerProvider(target));
  CommunityInteractionsController get interactions => container.read(communityInteractionsProvider.notifier);
  List<int> get seqs => [for (final m in state.messages) m.seq];

  /// Rời màn.
  Future<void> leave() async {
    _subscription.close();
    await pumpEventQueue();
  }
}

Future<_Chat> _open(FakeThreadRepository repo, {MockCommunityRepository? community}) async {
  final chat = _Chat(repo, community: community);
  await pumpEventQueue();
  return chat;
}

Future<Result<T>> _fail<T>(Failure failure) => Future.value(Err(failure));

void main() {
  group('TC-T196-19: mở bằng cuộc có sẵn', () {
    const target = (accountId: null, thread: peerThread, tripId: null);

    test('tải tin luôn; tải lỗi rồi Thử lại cũng không mở lại cuộc', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3))
        ..onMessages = (_, _) => _fail(const ServerFailure());
      final chat = _Chat(repo, target: target);
      expect(chat.state.thread?.title, 'Minh Anh');
      await pumpEventQueue();
      expect(chat.state.phase, ThreadPhase.failed);
      repo.onMessages = null;
      chat.controller.retry();
      await pumpEventQueue();
      expect(chat.seqs, [1, 2, 3]);
      expect(repo.log, ['load', 'load']);
    });

    test('mình chặn thì bỏ tin, giữ tên; bỏ chặn thì hiện lại tin', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = _Chat(repo, target: target);
      await pumpEventQueue();
      await chat.interactions.setBlocked(peerId, true);
      expect((chat.state.phase, chat.state.thread?.title), (ThreadPhase.blocked, 'Minh Anh'));
      expect(chat.seqs, isEmpty);
      expect(await chat.controller.unblock(), isNull);
      await pumpEventQueue();
      expect(chat.state.phase, ThreadPhase.ready);
      expect(chat.seqs, [1, 2, 3]);
      expect(repo.logOf('open'), isEmpty);
    });

    test('không rõ người kia: vẫn đọc và gửi được', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = _Chat(repo, target: (accountId: null, thread: const ChatThread(id: 'c1', title: 'Minh Anh'), tripId: null));
      await pumpEventQueue();
      await chat.controller.send('Chào');
      expect(chat.seqs, [1, 2, 3, 4]);
    });
  });

  test('TC-T136-6: mốc bù lấy từ lần tải đầu rồi từ lần bù, không lấy từ trang cũ hay kết quả gửi', () async {
    final repo = FakeThreadRepository(messages: messages(1, 40))..latestSyncSeq = 45;
    final chat = await _open(repo);
    expect(repo.log, ['open a1', 'load']);

    repo.latestSyncSeq = 50;
    await chat.controller.loadOlder();
    repo.onSend = (id, text) => Future.value(Ok(message(41, sync: 46, mine: true, text: text, clientId: id)));
    await chat.controller.send('A');
    repo.latestSyncSeq = 47;
    await chat.timers.fire();
    await chat.timers.fire();

    expect(repo.logOf('since'), ['since 45', 'since 47']);
    expect(chat.timers.delays, everyElement(_s * 2));
  });

  group('TC-T136-7: gửi và bù về theo thứ tự nào cũng còn đúng một tin', () {
    test('bù về trước', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2));
      final chat = await _open(repo);
      final reply = Completer<Result<ThreadMessage>>();
      late ThreadMessage saved;
      repo.onSend = (id, text) {
        saved = repo.accept(id, text);
        return reply.future;
      };

      final sending = chat.controller.send('Chào');
      expect(chat.state.pending.single.text, 'Chào');
      await chat.timers.fire();
      expect(chat.seqs, [1, 2, 3]);
      expect(chat.state.pending, isEmpty);
      reply.complete(Ok(saved));
      await sending;

      expect(chat.seqs, [1, 2, 3]);
      expect(chat.state.pending, isEmpty);
    });

    test('kết quả gửi về trước', () async {
      final repo = FakeThreadRepository(messages: messages(1, 2));
      final chat = await _open(repo);
      await chat.controller.send('Chào');
      expect(chat.seqs, [1, 2, 3]);
      expect(chat.state.pending, isEmpty);
      await chat.timers.fire();
      expect(chat.seqs, [1, 2, 3]);
      expect(chat.state.pending, isEmpty);
    });
  });

  test('TC-T136-8: bản cũ của một tin không đè bản mới', () async {
    final repo = FakeThreadRepository(messages: messages(5, 34));
    repo.onMessages = (before, since) => Future.value(Ok(before == null
        ? repo.page(since: since)
        : ThreadPage(messages: [...messages(1, 4), message(5, sync: 40)], latestSyncSeq: 60, hasMore: false)));
    // Lần tải đầu báo còn tin cũ.
    final first = repo.onMessages!;
    repo.onMessages = (before, since) => before == null && since == null
        ? Future.value(Ok(ThreadPage(messages: messages(5, 34), latestSyncSeq: 34, hasMore: true)))
        : first(before, since);
    final chat = await _open(repo);

    repo.put(message(5, recalled: true, sync: 60));
    await chat.timers.fire();
    await chat.controller.loadOlder();

    expect(chat.seqs, [for (var i = 1; i <= 34; i++) i]);
    expect(chat.state.messages.singleWhere((m) => m.seq == 5).recalled, isTrue);
  });

  test('TC-T136-9: gửi lần lượt; một tin lỗi không cản tin sau', () async {
    final repo = FakeThreadRepository();
    final chat = await _open(repo);
    final first = Completer<Result<ThreadMessage>>();
    repo.onSend = (id, text) => text == 'A' ? first.future : Future.value(Ok(repo.accept(id, text)));

    unawaited(chat.controller.send('A'));
    unawaited(chat.controller.send('B'));
    await pumpEventQueue();
    expect(repo.logOf('send'), ['send A']);
    expect([for (final p in chat.state.pending) p.isSending], [true, true]);

    first.complete(const Err(OfflineFailure()));
    await pumpEventQueue();

    expect(repo.logOf('send'), ['send A', 'send B']);
    expect([for (final m in chat.state.messages) m.text], ['B']);
    final [failed] = chat.state.pending;
    expect(failed.text, 'A');
    expect(failed.isSending, false);
    expect(failed.canResend, true);
  });

  group('TC-T136-10: gửi lại', () {
    test('giữ clientMessageId và khoá, còn đúng một tin', () async {
      final repo = FakeThreadRepository();
      final chat = await _open(repo);
      // Máy chủ đã nhận nhưng câu trả lời bị mất.
      repo.onSend = (id, text) {
        repo.accept(id, text);
        return _fail(const NetworkFailure());
      };
      await chat.controller.send('Chào');
      expect(chat.state.pending.single.isSending, isFalse);

      repo.onSend = null;
      await chat.controller.resend(chat.state.pending.single.clientMessageId);

      expect(repo.sendKeys, hasLength(2));
      expect(repo.sendKeys.first, repo.sendKeys.last);
      expect(chat.seqs, [1]);
      expect(chat.state.pending, isEmpty);
    });

    test('chưa bấm gì mà bù thấy tin đó thì tự thành đã gửi', () async {
      final repo = FakeThreadRepository();
      final chat = await _open(repo);
      repo.onSend = (id, text) {
        repo.accept(id, text);
        return _fail(const NetworkFailure());
      };
      await chat.controller.send('Chào');
      await chat.timers.fire();

      expect(chat.seqs, [1]);
      expect(chat.state.pending, isEmpty);
    });

    test('mỗi tin một clientMessageId và một khoá riêng', () async {
      final repo = FakeThreadRepository();
      final chat = await _open(repo);
      await chat.controller.send('A');
      await chat.controller.send('A');
      final [(id1, key1), (id2, key2)] = repo.sendKeys;
      expect({id1, key1, id2, key2}, hasLength(4));
    });

    for (final (failure, canResend) in <(Failure, bool)>[
      (const OfflineFailure(), true),
      (const NetworkFailure(), true),
      (const ServerFailure(), true),
      (signedOut, true),
      (rateLimited, true),
      (const ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS'), true),
      (const ApiFailure(code: 'ACCOUNT_NOT_REGISTERED'), true),
      (messageInvalid, false),
      (recipientGone, false),
      (const ApiFailure(code: 'COMMON_VALIDATION_FAILED'), false),
    ]) {
      test('${failure is ApiFailure ? failure.code : failure.runtimeType}: gửi lại được là $canResend (§7)', () async {
        final repo = FakeThreadRepository()..onSend = (_, _) => _fail(failure);
        final chat = await _open(repo);
        await chat.controller.send('A');
        expect(chat.state.pending.single.isSending, false);
        expect(chat.state.pending.single.canResend, canResend);
        expect(chat.state.recipientGone, failure == recipientGone);
      });
    }
  });

  test('TC-T136-11: lỗi thì giãn 4, 8, 16, 30 giây, được lại thì về 2 giây; không hỏi chồng', () async {
    final repo = FakeThreadRepository(messages: messages(1, 3));
    final chat = await _open(repo);
    final ok = repo.page();
    repo.onMessages = (_, _) => _fail(const OfflineFailure());
    for (var i = 0; i < 5; i++) {
      await chat.timers.fire();
      expect(chat.seqs, [1, 2, 3]);
    }
    final reply = Completer<Result<ThreadPage>>();
    repo.onMessages = (_, _) => reply.future;
    await chat.timers.fire();
    // Đang chờ câu trả lời thì chưa hẹn lần sau, và không gọi thêm khi app trở lại.
    expect(chat.timers.isPending, isFalse);
    final asked = repo.logOf('since').length;
    chat.controller
      ..onLifecycle(AppLifecycleState.paused)
      ..onLifecycle(AppLifecycleState.resumed);
    expect(repo.logOf('since'), hasLength(asked));
    repo.onMessages = null;
    reply.complete(Ok(ThreadPage(messages: const [], latestSyncSeq: ok.latestSyncSeq, hasMore: false)));
    await pumpEventQueue();

    expect([for (final d in chat.timers.delays) d.inSeconds], [2, 4, 8, 16, 30, 30, 2]);
    expect(chat.state.phase, ThreadPhase.ready);
  });

  group('TC-T136-12: khi nào hỏi', () {
    test('inactive vẫn hỏi; paused ngừng, trở lại hỏi ngay', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = await _open(repo);
      chat.controller.onLifecycle(AppLifecycleState.inactive);
      await chat.timers.fire();
      expect(repo.logOf('since'), hasLength(1));

      chat.controller.onLifecycle(AppLifecycleState.hidden);
      chat.controller.onLifecycle(AppLifecycleState.paused);
      expect(chat.timers.isPending, isFalse);

      chat.controller.onLifecycle(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(repo.logOf('since'), hasLength(2));
      expect(chat.timers.isPending, isTrue);
    });

    test('màn khác phủ lên thì ngừng, đóng ra thì hỏi ngay', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = await _open(repo);
      chat.controller.setCovered(true);
      expect(chat.timers.isPending, isFalse);
      // Ra nền rồi trở lại khi vẫn bị phủ: chưa hỏi.
      chat.controller
        ..onLifecycle(AppLifecycleState.paused)
        ..onLifecycle(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(repo.logOf('since'), isEmpty);

      chat.controller.setCovered(false);
      await pumpEventQueue();
      expect(repo.logOf('since'), hasLength(1));
    });

    test('rời màn thì không gọi nữa', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = await _open(repo);
      await chat.leave();
      expect(chat.timers.isPending, isFalse);
      expect(repo.log, ['open a1', 'load']);
    });

    test('ra nền khi còn hai tin chờ thì vẫn gửi hết', () async {
      final repo = FakeThreadRepository();
      final chat = await _open(repo);
      final first = Completer<void>();
      repo.onSend = (id, text) async {
        if (text == 'A') await first.future;
        return Ok(repo.accept(id, text));
      };
      unawaited(chat.controller.send('A'));
      unawaited(chat.controller.send('B'));
      chat.controller.onLifecycle(AppLifecycleState.paused);
      first.complete();
      await pumpEventQueue();
      expect(repo.logOf('send'), ['send A', 'send B']);
      expect(chat.state.pending, isEmpty);
    });
  });

  test('TC-T136-13: mốc quá cũ thì tải lại từ đầu, giữ tin đang hiện và tin chưa gửi được', () async {
    final repo = FakeThreadRepository(messages: messages(100, 140));
    final chat = await _open(repo);
    repo.onSend = (_, _) => _fail(const OfflineFailure());
    await chat.controller.send('Chưa gửi');
    final before = chat.seqs;

    // Trang tin cũ gọi trước, về sau khi đã thay toàn bộ.
    final oldPage = Completer<Result<ThreadPage>>();
    var reloads = 0;
    repo.onMessages = (b, since) {
      if (b != null) return oldPage.future;
      if (since != null) return _fail(syncTooOld);
      return ++reloads == 1 ? _fail(const OfflineFailure()) : Future.value(Ok(repo.page()));
    };
    final older = chat.controller.loadOlder();
    for (var i = 300; i <= 340; i++) {
      repo.put(message(i));
    }
    await chat.timers.fire();
    expect(chat.seqs, before);
    expect(repo.log.last, 'load');
    await chat.timers.fire();
    expect(repo.logOf('since'), hasLength(1), reason: 'lượt sau tải như lần đầu');
    expect(chat.seqs, [for (var i = 311; i <= 340; i++) i]);
    expect(chat.state.pending.single.text, 'Chưa gửi');

    oldPage.complete(Ok(ThreadPage(messages: messages(81, 110), latestSyncSeq: 340, hasMore: true)));
    await older;
    expect(chat.seqs.first, 311);
    expect(chat.state.loadingOlder, isFalse);
    repo.onMessages = null;
    await chat.controller.loadOlder();
    expect(repo.log.last, 'before 311');
  });

  group('TC-T136-14: đã đọc', () {
    test('tin cuối của người kia đang nhìn thấy thì báo đúng một lần, kể cả khi có tin chưa gửi được', () async {
      final repo = FakeThreadRepository(messages: messages(40, 42));
      final chat = await _open(repo);
      repo.onSend = (_, _) => _fail(const OfflineFailure());
      await chat.controller.send('A');
      chat.controller
        ..newestVisible(42)
        ..newestVisible(42);
      await chat.timers.fire();
      expect(repo.logOf('read'), ['read 42']);
    });

    test('tin cuối của mình, hoặc đang đọc tin cũ thì không báo', () async {
      final mine = FakeThreadRepository(messages: [message(41), message(42, mine: true)]);
      (await _open(mine)).controller.newestVisible(42);
      final reading = FakeThreadRepository(messages: messages(40, 42));
      (await _open(reading)).controller.newestVisible(null);
      await pumpEventQueue();
      expect([...mine.logOf('read'), ...reading.logOf('read')], isEmpty);
    });

    test('lỗi thì im lặng, báo lại ở lượt hỏi sau; ở nền thì chưa báo', () async {
      final repo = FakeThreadRepository(messages: messages(40, 42))..onRead = (_) => _fail(const OfflineFailure());
      final chat = await _open(repo);
      chat.controller.onLifecycle(AppLifecycleState.paused);
      chat.controller.newestVisible(42);
      await pumpEventQueue();
      expect(repo.logOf('read'), isEmpty);
      chat.controller.onLifecycle(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(repo.logOf('read'), isNotEmpty);
      final tried = repo.logOf('read').length;
      // Màn báo lại mỗi lần dựng, cuộn, mở bàn phím.
      chat.controller.newestVisible(42);
      await pumpEventQueue();
      expect(repo.logOf('read'), hasLength(tried), reason: 'chưa tới lượt hỏi sau');
      repo.onRead = null;
      await chat.timers.fire();
      expect(repo.logOf('read'), hasLength(tried + 1));
      await chat.timers.fire();
      expect(repo.logOf('read'), hasLength(tried + 1));
      expect(chat.state.phase, ThreadPhase.ready);
    });
  });

  group('TC-T136-15: chặn', () {
    test('mình chặn khi đang bù: bỏ tin, bỏ kết quả về muộn, không gọi nữa', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = await _open(repo);
      final reply = Completer<Result<ThreadPage>>();
      repo.onMessages = (_, _) => reply.future;
      await chat.timers.fire();
      await chat.interactions.setBlocked(peerId, true);
      reply.complete(const Err(notFound));
      await pumpEventQueue();

      expect(chat.state.phase, ThreadPhase.blocked);
      expect(chat.state.messages, isEmpty);
      expect(chat.state.thread?.title, 'Minh Anh');
      expect(chat.timers.isPending, isFalse);
    });

    test('bỏ chặn: lần đầu còn 404, máy chủ ghi xong thì tải lại ra tin', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final community = _SlowBlock();
      final chat = await _open(repo, community: community);
      await chat.interactions.setBlocked(peerId, true);

      community.hold = Completer<void>();
      repo.onOpen = () => _fail(notFound);
      final done = chat.controller.unblock();
      await pumpEventQueue();
      expect(repo.logOf('open'), hasLength(2));
      expect(chat.state.phase, ThreadPhase.loading, reason: 'đang bỏ chặn thì chưa nói không mở được');
      repo.onOpen = null;
      community.hold!.complete();
      expect(await done, isNull);
      await pumpEventQueue();

      expect(repo.logOf('open'), hasLength(3));
      expect(chat.state.phase, ThreadPhase.ready);
      expect(chat.seqs, [1, 2, 3]);
    });

    test('bỏ chặn hỏng thì vẫn là đã chặn và trả lỗi cho màn', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final community = _SlowBlock();
      final chat = await _open(repo, community: community);
      await chat.interactions.setBlocked(peerId, true);
      community.fail = const OfflineFailure();
      expect(await chat.controller.unblock(), isA<OfflineFailure>());
      await pumpEventQueue();
      expect(chat.state.phase, ThreadPhase.blocked);
      expect(chat.state.messages, isEmpty);
    });

    test('chặn hỏng thì tải lại bình thường', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = await _open(repo, community: _SlowBlock()..fail = const OfflineFailure());
      await chat.interactions.setBlocked(peerId, true);
      await pumpEventQueue();
      expect(chat.state.phase, ThreadPhase.ready);
      expect(chat.seqs, [1, 2, 3]);
    });

    test('người kia chặn: bỏ tin và hàng gửi, không mở được, ngừng hỏi', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = await _open(repo);
      repo.onSend = (_, _) => _fail(const OfflineFailure());
      await chat.controller.send('A');
      repo.onMessages = (_, _) => _fail(notFound);
      await chat.timers.fire();
      expect(chat.state.phase, ThreadPhase.unavailable);
      expect((chat.state.failure as ApiFailure).code, 'CHAT_CONVERSATION_NOT_FOUND');
      expect(chat.state.messages, isEmpty);
      expect(chat.state.pending, isEmpty);
      expect(chat.timers.isPending, isFalse);
    });

    test('người kia chặn lúc mình gửi: tin sau không gửi nữa', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3))..onSend = (_, _) => _fail(notFound);
      final chat = await _open(repo);
      unawaited(chat.controller.send('A'));
      unawaited(chat.controller.send('B'));
      await pumpEventQueue();
      expect(repo.logOf('send'), ['send A']);
      expect(chat.state.phase, ThreadPhase.unavailable);
    });

    test('ẩn bài, chặn người khác thì không tải lại', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = await _open(repo);
      await chat.interactions.setPostHidden('p1', true);
      await chat.interactions.setBlocked('a2', true);
      await pumpEventQueue();
      expect(repo.log, ['open a1', 'load']);
    });
  });

  group('TC-T136-16: hết phiên', () {
    test('khi đang tải', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final reply = Completer<Result<ThreadPage>>();
      repo.onMessages = (_, _) => reply.future;
      final chat = await _open(repo);
      repo.onOpen = () => _fail(signedOut);
      chat.container.invalidate(communitySessionProvider);
      await pumpEventQueue();
      reply.complete(Ok(repo.page()));
      await pumpEventQueue();
      expect(chat.state.phase, ThreadPhase.failed);
      expect(chat.state.messages, isEmpty);
    });

    test('khi đang gửi và đang bù', () async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      final chat = await _open(repo);
      final sent = Completer<Result<ThreadMessage>>();
      final synced = Completer<Result<ThreadPage>>();
      repo
        ..onSend = ((_, _) => sent.future)
        ..onMessages = (_, _) => synced.future;
      unawaited(chat.controller.send('A'));
      unawaited(chat.controller.send('B'));
      await chat.timers.fire();
      repo.onOpen = () => _fail(signedOut);
      chat.container.invalidate(communitySessionProvider);
      await pumpEventQueue();
      sent.complete(Ok(message(4, mine: true)));
      synced.complete(Ok(ThreadPage(messages: messages(1, 5), latestSyncSeq: 5, hasMore: false)));
      await pumpEventQueue();
      expect(chat.state.messages, isEmpty);
      expect(chat.state.pending, isEmpty);
      expect(repo.logOf('send'), ['send A']);
      expect(chat.timers.isPending, isFalse);
    });
  });

  test('TC-T136-29: tin cũ chưa tải tới thì giữ riêng, không làm thủng danh sách', () async {
    final repo = FakeThreadRepository(messages: messages(1, 130));
    final chat = await _open(repo);
    expect(chat.seqs, [for (var i = 101; i <= 130; i++) i]);

    // Trang chứa tin 45 trả bản cũ hơn bản đã bù.
    final stale = {for (var i = 41; i <= 70; i++) i: message(i)};
    repo.put(message(45, recalled: true, sync: 131));
    await chat.timers.fire();
    expect(chat.seqs.first, 101);

    repo.onMessages = (before, since) => Future.value(Ok(before == 71
        ? ThreadPage(messages: [...stale.values], latestSyncSeq: 131, hasMore: true)
        : repo.page(before: before, since: since)));
    await chat.controller.loadOlder();
    await chat.controller.loadOlder();

    expect(repo.logOf('before'), ['before 101', 'before 71']);
    expect(chat.seqs, [for (var i = 41; i <= 130; i++) i]);
    expect(chat.state.messages.singleWhere((m) => m.seq == 45).recalled, isTrue);
  });

  test('TC-T136-30: hết phiên lúc bù thì ngừng hỏi, giữ tin; trở lại thì hỏi lại', () async {
    final repo = FakeThreadRepository(messages: messages(1, 3));
    final chat = await _open(repo);
    repo.onMessages = (_, _) => _fail(signedOut);
    await chat.timers.fire();
    expect(chat.seqs, [1, 2, 3]);
    expect(chat.timers.isPending, false);

    repo.onMessages = null;
    chat.controller
      ..onLifecycle(AppLifecycleState.paused)
      ..onLifecycle(AppLifecycleState.resumed);
    await pumpEventQueue();
    expect(repo.logOf('since'), hasLength(2));
    expect(chat.timers.isPending, isTrue);
  });

  test('AC-T136-2: tải tin cũ hỏng thì giữ tin đang có, chờ bấm Thử lại', () async {
    final repo = FakeThreadRepository(messages: messages(1, 40));
    final chat = await _open(repo);
    repo.onMessages = (_, _) => _fail(const OfflineFailure());
    await chat.controller.loadOlder();
    expect(chat.seqs.first, 11);
    expect(chat.state.olderFailure, isA<OfflineFailure>());
    await chat.controller.loadOlder();
    expect(repo.logOf('before'), hasLength(1), reason: 'cuộn thêm không tự thử lại');
    repo.onMessages = null;
    await chat.controller.loadOlder(retry: true);
    expect(chat.seqs.first, 1);
    expect(chat.state.hasMore, false);
    expect(chat.state.olderFailure, null);
  });

  test('Mở cuộc lỗi rồi Thử lại; 404 thì không mở được', () async {
    final repo = FakeThreadRepository(messages: messages(1, 3))..onOpen = () => _fail(const ServerFailure());
    final chat = await _open(repo);
    expect(chat.state.phase, ThreadPhase.failed);
    repo.onOpen = null;
    chat.controller.retry();
    expect(chat.state.phase, ThreadPhase.loading);
    await pumpEventQueue();
    expect(chat.state.phase, ThreadPhase.ready);

    for (final code in ['COMMUNITY_PROFILE_NOT_FOUND', 'CHAT_SELF_TARGET', 'CHAT_CONVERSATION_NOT_FOUND']) {
      final gone = await _open(FakeThreadRepository()..onOpen = () => _fail(ApiFailure(code: code)));
      expect(gone.state.phase, ThreadPhase.unavailable, reason: code);
    }
  });

  test('Chữ gửi đi được cắt khoảng trắng; toàn khoảng trắng thì không gửi', () async {
    final repo = FakeThreadRepository();
    final chat = await _open(repo);
    await chat.controller.send('  Chào\nbạn  ');
    await chat.controller.send('   ');
    expect(repo.logOf('send'), ['send Chào\nbạn']);
  });
}

class _SlowBlock extends MockCommunityRepository {
  _SlowBlock() : super(latency: Duration.zero);

  Completer<void>? hold;
  Failure? fail;

  @override
  Future<Result<void>> setBlocked(String accountId, bool blocked) async {
    await hold?.future;
    if (fail case final f?) return Err(f);
    return super.setBlocked(accountId, blocked);
  }
}
