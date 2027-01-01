// TASK-199 · Cuộc trò chuyện nhận tin qua kết nối tức thì: thôi hỏi định kỳ, ghép khung, bù khi lỡ, rớt thì hỏi lại.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/realtime/realtime_session_controller.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/chat/state/chat_thread_controller.dart';

import '../../core/realtime/fake_realtime.dart';
import 'chat_thread_harness.dart';

const _target = (accountId: peerId, thread: null, tripId: null);

void main() {
  late FakeThreadRepository repo;
  late FakeRealtime server;
  late ManualTimers polls;
  late ProviderContainer container;

  List<int> seqs() => [for (final m in container.read(chatThreadControllerProvider(_target)).messages) m.seq];

  /// Tin [seq] đã lưu ở máy chủ và được phát qua khung.
  void push(int seq) {
    repo.put(message(seq));
    server.last.emit('chat.message.created', {'conversationId': 'c1', 'message': {'seq': seq}});
  }

  setUp(() async {
    repo = FakeThreadRepository(messages: messages(1, 3));
    server = FakeRealtime();
    polls = ManualTimers();
    container = ProviderContainer(
      overrides: [
        ...threadOverrides(repo, timers: polls),
        ...server.overrides,
        realtimeTimerProvider.overrideWithValue(ManualTimers().create),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    container.listen(chatThreadControllerProvider(_target), (_, _) {});
    await pumpEventQueue();
    expect(polls.isPending, isTrue, reason: 'chưa hello thì vẫn hỏi định kỳ');
    server.last.hello();
    await pumpEventQueue();
    repo.log.clear();
  });

  test('AC-1: sau hello và bù xong thì thôi hỏi định kỳ; khung tới là hiện, khung trùng không lặp', () async {
    expect(polls.isPending, isFalse);
    push(4);
    push(4);
    await pumpEventQueue();
    expect(seqs(), [1, 2, 3, 4]);
    expect(repo.logOf('since'), isEmpty);
  });

  test('AC-2: khung nhảy cóc thì bù từ mốc REST; rớt kết nối thì hỏi lại định kỳ và đủ tin', () async {
    repo.put(message(4));
    push(5);
    await pumpEventQueue();
    expect(seqs(), [1, 2, 3, 4, 5]);
    expect(repo.logOf('since'), ['since 3']);

    server.last.drop(null);
    await pumpEventQueue();
    repo.put(message(6));
    await polls.fire();
    expect(seqs(), [1, 2, 3, 4, 5, 6]);
  });

  test('AC-4: resync mà REST lỗi thì thử lại tới khi bù xong rồi mới thôi hỏi', () async {
    repo
      ..put(message(4))
      ..onMessages = (_, _) async => const Err(OfflineFailure());
    server.last.emit('resync', {'scope': 'all'});
    await pumpEventQueue();
    expect(seqs(), [1, 2, 3]);
    expect(polls.isPending, isTrue);
    repo.onMessages = null;
    await polls.fire();
    expect(seqs(), [1, 2, 3, 4]);
    expect(polls.isPending, isFalse);
  });

  test('báo đã đọc hỏng lúc đang nhận tức thì thì vẫn báo lại', () async {
    push(4);
    repo.onRead = (_) async => const Err(OfflineFailure());
    container.read(chatThreadControllerProvider(_target).notifier).newestVisible(4);
    await pumpEventQueue();
    repo.onRead = null;
    await polls.fire();
    expect(repo.logOf('read'), ['read 4', 'read 4']);
    expect(polls.isPending, isFalse);
  });
}
