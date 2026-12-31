// TASK-121 · TC-T121-6 → 10, 21 → 27: `AssistantChatController` với repository giả và đồng hồ giả (đẩy giờ bằng tay).
// TASK-208 · TC-T208-4 → 11, 23: lịch sử cuộc theo chuyến.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/change_proposal.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/planned_trip.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';

const _replyId = 'r1';

typedef _Sent = ({String? conversationId, String? tripId, String text, String key});

AssistantReply _reply(AssistantReplyStatus status, {String? text, List<AssistantPlaceSuggestion> places = const []}) =>
    AssistantReply(id: _replyId, conversationId: 'c1', status: status, text: text, placeSuggestions: places);

Result<AssistantSendReceipt> _accepted({String conversationId = 'c1', String replyId = _replyId}) =>
    Ok(AssistantSendReceipt(conversationId: conversationId, userMessageId: 'u1', replyId: replyId));

ApiFailure _api(String code, [String? messageVi]) => ApiFailure(code: code, messageVi: messageVi);

class _FakeRepo implements AssistantRepository {
  final sendReplies = <Result<AssistantSendReceipt>>[];
  final fetchReplies = <Result<AssistantReply>>[];
  final sent = <_Sent>[];
  final fetched = <String>[];
  Completer<Result<AssistantReply>>? hold;
  Completer<Result<AssistantSendReceipt>>? sendGate;

  /// Lịch sử trả lần lượt; hết thì trả cuộc chưa có tin nào.
  final histories = <FutureOr<Result<AssistantHistory>>>[];
  final historyCalls = <({String tripId, String? before})>[];

  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async {
    historyCalls.add((tripId: tripId, before: before));
    return histories.isEmpty ? const Ok(AssistantHistory()) : await histories.removeAt(0);
  }

  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) async {
    sent.add((conversationId: conversationId, tripId: tripId, text: text, key: idempotencyKey));
    final gate = sendGate;
    if (gate != null) return gate.future;
    return sendReplies.isEmpty ? _accepted() : sendReplies.removeAt(0);
  }

  @override
  Future<Result<AssistantReply>> fetchReply(String messageId) async {
    fetched.add(messageId);
    final waiting = hold;
    if (waiting != null) return waiting.future;
    return fetchReplies.isEmpty ? Ok(_reply(AssistantReplyStatus.pending)) : fetchReplies.removeAt(0);
  }
}

class _Clock {
  _Clock(this.start);
  final DateTime start;
  Duration elapsed = Duration.zero;
  final _timers = <_FakeTimer>[];

  DateTime now() => start.add(elapsed);

  Timer create(Duration d, void Function() cb) {
    final t = _FakeTimer(elapsed + d, cb);
    _timers.add(t);
    return t;
  }

  int get active => _timers.where((t) => t.isActive).length;

  Future<void> advance(Duration d) async {
    final target = elapsed + d;
    while (true) {
      final due = _timers.where((t) => t.isActive && t.at <= target).toList()..sort((a, b) => a.at.compareTo(b.at));
      if (due.isEmpty) break;
      elapsed = due.first.at;
      due.first.fire();
      await pumpEventQueue();
    }
    elapsed = target;
    await pumpEventQueue();
  }
}

class _FakeTimer implements Timer {
  _FakeTimer(this.at, this._cb);
  final Duration at;
  final void Function() _cb;
  bool _active = true;

  void fire() {
    _active = false;
    _cb();
  }

  @override
  void cancel() => _active = false;
  @override
  bool get isActive => _active;
  @override
  int get tick => 0;
}

class _Harness {
  /// Cuộc của chuyến `t1`, lịch sử trả [pages] lần lượt.
  factory _Harness.withPages(List<FutureOr<Result<AssistantHistory>>> pages) => _Harness(tripId: 't1', pages: pages);

  _Harness({this.tripId, DateTime? start, List<FutureOr<Result<AssistantHistory>>> pages = const []}) : clock = _Clock(start ?? DateTime.utc(2026, 12, 27, 3)) {
    repo.histories.addAll(pages);
    container = ProviderContainer(
      overrides: [
        assistantRepositoryProvider.overrideWithValue(repo),
        assistantClockProvider.overrideWithValue(AssistantClock(now: clock.now, createTimer: clock.create)),
      ],
    );
    subscription = container.listen(assistantChatControllerProvider(tripId), (_, _) {});
  }

  final String? tripId;
  final repo = _FakeRepo();
  final _Clock clock;
  late final ProviderContainer container;
  late final ProviderSubscription<AssistantChatState> subscription;

  AssistantChatController get controller => container.read(assistantChatControllerProvider(tripId).notifier);
  AssistantChatState get state => container.read(assistantChatControllerProvider(tripId));

  void dispose() => container.dispose();
}

AssistantQuestion _q(String id, [String? text]) => AssistantQuestion(id: id, text: text ?? 'Câu $id');

AssistantReply _a(
  String id, {
  AssistantReplyStatus status = AssistantReplyStatus.completed,
  String? text,
  List<AssistantPlaceSuggestion> places = const [],
  ChangeProposal? proposal,
}) => AssistantReply(
  id: id,
  conversationId: 'c1',
  status: status,
  text: status == AssistantReplyStatus.completed ? text ?? 'Trả lời $id' : text,
  placeSuggestions: places,
  proposal: proposal,
);

Result<AssistantHistory> _page(List<AssistantMessage> messages, {bool hasMore = false, String? conversationId = 'c1'}) =>
    Ok(
      AssistantHistory(
        conversationId: conversationId,
        greeting: 'Chào bạn.',
        messages: messages,
        hasMore: hasMore,
        oldestId: messages.firstOrNull?.id,
      ),
    );

/// [count] tin xen kẽ câu của mình và câu trả lời, id `m<from>` trở đi.
List<AssistantMessage> _run(int from, int count) => [
  for (var i = from; i < from + count; i++) i.isEven ? _q('m$i') : _a('m$i'),
];

ChangeProposal _proposal() => ChangeProposal(
  baseVersion: 5,
  expiresAt: DateTime.utc(2026, 12, 28),
  isExpired: false,
  changes: const [],
  days: const [],
);

class _Applier implements ProposalApplier {
  _Applier(this.result);
  final Future<ProposalApplyResult> result;

  @override
  int? get currentVersion => 5;
  @override
  Future<ProposalApplyResult> apply(ChangeProposal proposal) => result;
  @override
  Future<ProposalUndoResult> undo(AppliedProposalHandle handle) async => const ProposalUndone();
}

class _Handle extends AppliedProposalHandle {
  const _Handle();
}

void main() {
  late _Harness h;
  tearDown(() => h.dispose());

  test('TC-T121-6: pending hai lần rồi completed: hỏi ở giây 2, 4, 6 rồi ngừng; có tin La Cà', () async {
    h = _Harness();
    h.repo.fetchReplies.addAll([
      Ok(_reply(AssistantReplyStatus.pending)),
      Ok(_reply(AssistantReplyStatus.pending)),
      Ok(_reply(AssistantReplyStatus.completed, text: 'Cuối năm hợp đi ba nơi này.')),
    ]);

    expect(await h.controller.send('Gợi ý nơi đi cuối tuần'), AssistantSendOutcome.sent);
    expect(h.state.isWaiting, isTrue);
    expect(h.state.entries.last, isA<AssistantPendingEntry>());

    await h.clock.advance(const Duration(seconds: 1));
    expect(h.repo.fetched, isEmpty);
    await h.clock.advance(const Duration(seconds: 1));
    expect(h.repo.fetched, [_replyId]);
    await h.clock.advance(const Duration(seconds: 2));
    expect(h.repo.fetched, hasLength(2));
    await h.clock.advance(const Duration(seconds: 2));
    expect(h.repo.fetched, hasLength(3));
    await h.clock.advance(const Duration(seconds: 10));
    expect(h.repo.fetched, hasLength(3), reason: 'đã có trả lời thì ngừng hỏi');

    final [user, answer] = h.state.entries;
    expect((user as AssistantUserEntry).text, 'Gợi ý nơi đi cuối tuần');
    expect((answer as AssistantAnswerEntry).text, 'Cuối năm hợp đi ba nơi này.');
    expect(h.state.isWaiting, isFalse);
    expect(h.state.canSend, isTrue);
  });

  test('TC-T121-7: gửi mất mạng; Thử lại dùng cùng Idempotency-Key; chưa có bong bóng tới khi 202', () async {
    h = _Harness();
    h.repo.sendReplies.add(const Err(OfflineFailure()));

    expect(await h.controller.send('Gợi ý nơi đi cuối tuần'), AssistantSendOutcome.failed);
    expect(h.state.entries, isEmpty);
    expect(h.state.notice?.failure, isA<OfflineFailure>());
    expect(h.state.notice?.retryable, isTrue);

    expect(await h.controller.retrySend(), AssistantSendOutcome.sent);
    expect(h.repo.sent, hasLength(2));
    expect(h.repo.sent[1].key, h.repo.sent[0].key);
    expect(h.repo.sent[1].text, 'Gợi ý nơi đi cuối tuần');
    expect(h.state.entries.first, isA<AssistantUserEntry>());
  });

  test('TC-T121-7b: 5xx khi gửi cũng giữ key và cho Thử lại', () async {
    h = _Harness();
    h.repo.sendReplies.add(const Err(ServerFailure()));

    await h.controller.send('Gợi ý nơi đi cuối tuần');
    expect(h.state.notice?.retryable, isTrue);
    await h.controller.retrySend();

    expect(h.repo.sent[1].key, h.repo.sent[0].key);
  });

  test('TC-T121-8: hết phiên cuộc (404) thì tự gửi lại một lần, không conversationId, key mới, kèm tripId', () async {
    h = _Harness(tripId: 't1');
    await pumpEventQueue();
    h.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.completed, text: 'Được.')));
    await h.controller.send('Ngày 2 bắt đầu muộn hơn');
    await h.clock.advance(const Duration(seconds: 2));
    h.repo.sent.clear();

    h.repo.sendReplies.addAll([Err(_api('ASSISTANT_CONVERSATION_NOT_FOUND')), _accepted(conversationId: 'c2')]);
    expect(await h.controller.send('Thêm nữa'), AssistantSendOutcome.sent);

    expect(h.repo.sent, hasLength(2));
    expect((h.repo.sent[0].conversationId, h.repo.sent[0].tripId), ('c1', null));
    expect((h.repo.sent[1].conversationId, h.repo.sent[1].tripId), (null, 't1'));
    expect(h.repo.sent[1].key, isNot(h.repo.sent[0].key));
    expect(h.state.entries.whereType<AssistantUserEntry>().map((e) => e.text), ['Ngày 2 bắt đầu muộn hơn', 'Thêm nữa']);
  });

  test('TC-T121-9: pending mãi; qua 75 giây thì ngừng, lỗi có Thử lại; Thử lại gửi lại câu với key mới', () async {
    h = _Harness();
    await h.controller.send('Gợi ý nơi đi cuối tuần');

    await h.clock.advance(const Duration(seconds: 80));
    final count = h.repo.fetched.length;
    await h.clock.advance(const Duration(seconds: 10));
    expect(h.repo.fetched.length, count, reason: 'đã ngừng hỏi');
    final failed = h.state.entries.last as AssistantFailedEntry;
    expect(failed.question, 'Gợi ý nơi đi cuối tuần');
    expect(h.state.isWaiting, isFalse);

    expect(await h.controller.retryReply(), AssistantSendOutcome.sent);
    expect(h.repo.sent, hasLength(2));
    expect(h.repo.sent[1].text, 'Gợi ý nơi đi cuối tuần');
    expect(h.repo.sent[1].key, isNot(h.repo.sent[0].key));
    expect(h.state.entries.whereType<AssistantUserEntry>(), hasLength(1), reason: 'không nhân đôi câu hỏi');
    expect(h.state.entries.last, isA<AssistantPendingEntry>());
  });

  test('TC-T121-9b: trả lời failed hiện lỗi có Thử lại', () async {
    h = _Harness();
    h.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.failed)));
    await h.controller.send('lỗi hệ thống');
    await h.clock.advance(const Duration(seconds: 2));

    expect(h.state.entries.last, isA<AssistantFailedEntry>());
  });

  test('TC-T121-10: rời màn khi đang chờ thì dừng hỏi; trả lời đến sau không đổi gì, không lỗi', () async {
    h = _Harness();
    h.repo.hold = Completer();
    await h.controller.send('Gợi ý nơi đi cuối tuần');
    await h.clock.advance(const Duration(seconds: 2));
    expect(h.repo.fetched, hasLength(1));

    h.subscription.close();
    await pumpEventQueue();
    h.repo.hold!.complete(Ok(_reply(AssistantReplyStatus.completed, text: 'Muộn.')));
    await pumpEventQueue();
    await h.clock.advance(const Duration(seconds: 10));

    expect(h.repo.fetched, hasLength(1));
    expect(h.clock.active, 0);
  });

  test('TC-T121-21: câu chỉ có khoảng trắng thì không gửi, state không đổi', () async {
    h = _Harness();
    final before = h.state;

    expect(await h.controller.send('   '), AssistantSendOutcome.ignored);

    expect(h.repo.sent, isEmpty);
    expect(h.state, same(before));
  });

  test('TC-T121-22: mất mạng lúc hỏi trạng thái thì không báo, vẫn chờ, nhận trả lời ở lần sau', () async {
    h = _Harness();
    h.repo.fetchReplies.addAll([
      const Err(OfflineFailure()),
      Ok(_reply(AssistantReplyStatus.completed, text: 'Đây.')),
    ]);
    await h.controller.send('Gợi ý nơi đi cuối tuần');

    await h.clock.advance(const Duration(seconds: 2));
    expect(h.state.notice, isNull);
    expect(h.state.entries.last, isA<AssistantPendingEntry>());

    await h.clock.advance(const Duration(seconds: 2));
    expect((h.state.entries.last as AssistantAnswerEntry).text, 'Đây.');
  });

  test('TC-T121-23: hết phiên, tự gửi lại cũng 404 thì dừng ở 2 request, báo lỗi chung', () async {
    h = _Harness();
    h.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.completed, text: 'Được.')));
    await h.controller.send('Câu đầu');
    await h.clock.advance(const Duration(seconds: 2));
    h.repo.sent.clear();

    h.repo.sendReplies.addAll([
      Err(_api('ASSISTANT_CONVERSATION_NOT_FOUND', 'Cuộc trò chuyện này không còn.')),
      Err(_api('ASSISTANT_CONVERSATION_NOT_FOUND', 'Cuộc trò chuyện này không còn.')),
    ]);
    expect(await h.controller.send('Thêm nữa'), AssistantSendOutcome.failed);

    expect(h.repo.sent, hasLength(2));
    expect(h.state.notice?.failure, isA<ServerFailure>());
    expect(h.state.entries.whereType<AssistantUserEntry>(), hasLength(1));
  });

  test('TC-T121-24: hỏi trạng thái gặp 404 ASSISTANT_MESSAGE_NOT_FOUND thì ngừng, hiện lỗi có Thử lại', () async {
    h = _Harness();
    h.repo.fetchReplies.add(Err(_api('ASSISTANT_MESSAGE_NOT_FOUND')));
    await h.controller.send('Gợi ý nơi đi cuối tuần');

    await h.clock.advance(const Duration(seconds: 2));
    await h.clock.advance(const Duration(seconds: 10));

    expect(h.repo.fetched, hasLength(1));
    expect(h.state.entries.last, isA<AssistantFailedEntry>());
  });

  for (final (code, message) in [
    ('ASSISTANT_REPLY_PENDING', 'La Cà đang trả lời câu trước. Bạn đợi một chút nhé.'),
    ('COMMON_VALIDATION_FAILED', 'Câu hỏi quá dài.'),
    ('TRIP_NOT_FOUND', 'Không tìm thấy chuyến đi.'),
  ]) {
    test('TC-T121-25: $code thì báo đúng câu, giữ câu, không bong bóng, không tự gửi lại', () async {
      h = _Harness(tripId: 't1');
      await pumpEventQueue();
      h.repo.sendReplies.add(Err(_api(code, message)));

      expect(await h.controller.send('Ngày 2 bắt đầu muộn hơn'), AssistantSendOutcome.failed);

      expect(h.repo.sent, hasLength(1));
      expect(h.state.notice?.failure.displayMessage, message);
      expect(h.state.notice?.retryable, isFalse);
      expect(h.state.entries, isEmpty);
    });
  }

  test('TC-T121-26: completed với text rỗng, không thẻ: không bong bóng trống, hiện lỗi có Thử lại', () async {
    h = _Harness();
    h.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.completed, text: '')));
    await h.controller.send('Gợi ý nơi đi cuối tuần');
    await h.clock.advance(const Duration(seconds: 2));

    expect(h.state.entries.last, isA<AssistantFailedEntry>());
    expect(h.state.entries.whereType<AssistantAnswerEntry>(), isEmpty);
  });

  test('TC-T121-27: 429 lúc 23:59:30 giờ Việt Nam khoá gửi; qua 00:00 thì gửi được lại', () async {
    // 16:59:30 UTC = 23:59:30 giờ Việt Nam.
    h = _Harness(start: DateTime.utc(2026, 12, 27, 16, 59, 30));
    h.repo.sendReplies.add(Err(_api('ASSISTANT_QUOTA_EXCEEDED', 'Hết lượt hôm nay. Ngày mai bạn hỏi tiếp nhé.')));

    expect(await h.controller.send('Gợi ý nơi đi cuối tuần'), AssistantSendOutcome.failed);
    expect(h.state.lockedUntil, DateTime.utc(2026, 12, 27, 17));
    expect(h.state.canSend, isFalse);
    expect(await h.controller.send('Câu khác'), AssistantSendOutcome.ignored);
    expect(h.repo.sent, hasLength(1));

    await h.clock.advance(const Duration(seconds: 20));
    expect(h.state.canSend, isFalse);
    await h.clock.advance(const Duration(seconds: 11));
    expect(h.state.lockedUntil, isNull);
    expect(h.state.canSend, isTrue);

    expect(await h.controller.send('Câu khác'), AssistantSendOutcome.sent);
    expect(h.repo.sent[1].key, isNot(h.repo.sent[0].key));
  });

  test('unsupported giữ đúng text máy chủ', () async {
    h = _Harness(tripId: 't1');
    await pumpEventQueue();
    const text = 'Mình chưa làm được việc này nên lịch trình vẫn giữ nguyên. Bạn thử nhờ mình như bên dưới nhé.';
    h.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.unsupported, text: text)));
    await h.controller.send('Đặt vé máy bay giúp mình');
    await h.clock.advance(const Duration(seconds: 2));

    expect((h.state.entries.last as AssistantUnsupportedEntry).text, text);
  });

  test('đang chờ thì không gửi câu mới', () async {
    h = _Harness();
    await h.controller.send('Câu 1');

    expect(h.state.canSend, isFalse);
    expect(await h.controller.send('Câu 2'), AssistantSendOutcome.ignored);
    expect(h.repo.sent, hasLength(1));
  });

  group('lịch sử cuộc theo chuyến (TASK-208)', () {
    /// Mở cuộc của chuyến `t1` với các trang [pages] xếp sẵn.
    Future<void> open(List<FutureOr<Result<AssistantHistory>>> pages) async {
      h = _Harness.withPages(pages);
      await pumpEventQueue();
    }

    test('TC-T208-4: hỏi chung không đọc lịch sử, gửi được ngay', () async {
      h = _Harness();

      expect(h.state.canSend, isTrue);
      expect(await h.controller.send('Đi đâu'), AssistantSendOutcome.sent);
      await pumpEventQueue();
      expect(h.repo.historyCalls, isEmpty);
    });

    test('TC-T208-5: đủ loại tin, đúng thứ tự; pending không ở cuối là failed; trả lời trống là failed', () async {
      const places = [
        AssistantPlaceSuggestion(placeId: 'p1', name: 'A', type: SuggestedPlaceType.dining, reason: ''),
        AssistantPlaceSuggestion(placeId: 'p2', name: 'B', type: SuggestedPlaceType.dining, reason: ''),
      ];
      await open([
        _page([
          _q('u1'),
          _a('r1', places: places),
          _q('u2'),
          _a('r2', status: AssistantReplyStatus.unsupported, text: 'Mình chưa làm được.'),
          _q('u3'),
          _a('r3', status: AssistantReplyStatus.failed),
          _q('u4'),
          _a('r4', status: AssistantReplyStatus.pending),
          _q('u5'),
          _a('r5', text: ' '),
          _q('u6', 'Câu cuối'),
          _a('r6', status: AssistantReplyStatus.failed),
        ]),
      ]);

      final e = h.state.entries;
      expect(e, hasLength(12));
      expect((e[0] as AssistantUserEntry).text, 'Câu u1');
      expect((e[1] as AssistantAnswerEntry).places, hasLength(2));
      expect((e[3] as AssistantUnsupportedEntry).text, 'Mình chưa làm được.');
      expect((e[5] as AssistantFailedEntry).question, 'Câu u3');
      expect(e[7], isA<AssistantFailedEntry>());
      expect(e[9], isA<AssistantFailedEntry>());

      expect(await h.controller.retryReply(), AssistantSendOutcome.sent);
      expect(h.repo.sent.single.text, 'Câu cuối');
    });

    test('TC-T208-6: chưa có trang đầu thì không gửi; có rồi thì gửi conversationId của lịch sử', () async {
      final gate = Completer<Result<AssistantHistory>>();
      await open([gate.future]);

      expect(h.state.phase, AssistantHistoryPhase.loading);
      expect(await h.controller.send('Sớm quá'), AssistantSendOutcome.ignored);
      expect(h.repo.sent, isEmpty);

      gate.complete(_page([_q('u1'), _a('r1')], conversationId: 'c9'));
      await pumpEventQueue();
      expect(h.repo.historyCalls, [(tripId: 't1', before: null)]);
      expect(await h.controller.send('Thêm nữa'), AssistantSendOutcome.sent);
      expect((h.repo.sent.single.conversationId, h.repo.sent.single.tripId), ('c9', null));
    });

    test('TC-T208-6b: conversationId null thì gửi tripId', () async {
      await open([_page(const [], conversationId: null)]);

      await h.controller.send('Câu đầu');

      expect((h.repo.sent.single.conversationId, h.repo.sent.single.tripId), (null, 't1'));
    });

    test('TC-T208-7: tin cuối đang dở thì hỏi đúng id đó mỗi 2 giây tới khi có trả lời', () async {
      h = _Harness.withPages([_page([_q('u1'), _a('r1', status: AssistantReplyStatus.pending)])]);
      h.repo.fetchReplies.addAll([
        Ok(_a('r1', status: AssistantReplyStatus.pending)),
        Ok(_a('r1', text: 'Xong.', proposal: _proposal())),
      ]);
      await pumpEventQueue();

      expect(h.state.isWaiting, isTrue);
      expect(h.state.canSend, isFalse);
      await h.clock.advance(const Duration(seconds: 10));

      expect(h.repo.fetched, ['r1', 'r1']);
      final answer = h.state.entries.last as AssistantAnswerEntry;
      expect(answer.text, 'Xong.');
      expect(answer.card!.fromHistory, isFalse, reason: 'nhận trong lần mở này (§6 quy tắc 12)');
      expect(h.state.canSend, isTrue);
    });

    test('TC-T208-7b: dở mãi thì qua 75 giây là lỗi; Thử lại gửi lại câu của mình ngay trước', () async {
      await open([_page([_q('u1', 'Câu cũ'), _a('r1', status: AssistantReplyStatus.pending)])]);

      await h.clock.advance(const Duration(seconds: 80));

      expect(h.state.entries.last, isA<AssistantFailedEntry>());
      expect(await h.controller.retryReply(), AssistantSendOutcome.sent);
      expect(h.repo.sent.single.text, 'Câu cũ');
    });

    test('TC-T208-8: tải tiếp dùng id tin đầu, bỏ tin trùng, gọi hai lần liền chỉ một lời gọi', () async {
      await open([_page(_run(30, 30), hasMore: true), _page(_run(1, 30))]);
      expect(h.state.hasMore, isTrue);

      await Future.wait([h.controller.loadOlder(), h.controller.loadOlder()]);

      expect(h.repo.historyCalls, [(tripId: 't1', before: null), (tripId: 't1', before: 'm30')]);
      expect(h.state.entries.map((e) => e.id), [for (var i = 1; i < 60; i++) 'm$i']);
      expect(h.state.hasMore, isFalse);
      await h.controller.loadOlder();
      expect(h.repo.historyCalls, hasLength(2), reason: 'hết tin thì không gọi nữa');
    });

    test('TC-T208-9: tải tiếp lỗi thì giữ tin, không tự gọi lại; Thử lại ra thêm tin', () async {
      await open([_page(_run(30, 30), hasMore: true), const Err(OfflineFailure()), _page(_run(20, 10))]);

      await h.controller.loadOlder();
      expect(h.state.entries, hasLength(30));
      expect(h.state.olderFailure, isA<OfflineFailure>());
      await h.controller.loadOlder();
      expect(h.repo.historyCalls, hasLength(2));

      await h.controller.loadOlder(retry: true);
      expect(h.state.entries, hasLength(40));
      expect(h.state.olderFailure, isNull);
    });

    test('TC-T208-9b: before không còn thì đọc lại trang mới nhất một lần; gặp lại thì chờ Thử lại', () async {
      final gone = Err<AssistantHistory>(_api('ASSISTANT_MESSAGE_NOT_FOUND'));
      await open([_page(_run(30, 30), hasMore: true), gone, _page(_run(100, 30), hasMore: true), gone]);

      await h.controller.loadOlder();
      expect(h.repo.historyCalls.map((c) => c.before), [null, 'm30', null]);
      expect(h.state.entries.first.id, 'm100');
      expect((h.state.isLoadingOlder, h.state.olderFailure), (false, null));

      await h.controller.loadOlder();
      expect(h.repo.historyCalls, hasLength(4));
      expect(h.state.entries, hasLength(30));
      expect(h.state.olderFailure, isNotNull);
    });

    test('TC-T208-9c: trang tiếp rỗng, hoặc không lùi thêm được, coi như hết dù hasMore true', () async {
      await open([_page(_run(30, 30), hasMore: true), _page(const [], hasMore: true)]);
      await h.controller.loadOlder();
      expect(h.state.hasMore, isFalse);
      h.dispose();

      await open([_page(_run(30, 30), hasMore: true), _page(_run(30, 30), hasMore: true)]);
      await h.controller.loadOlder();
      expect(h.state.hasMore, isFalse);
      expect(h.state.entries, hasLength(30));
    });

    test('TC-T208-10: chưa có lịch là cuộc mới; chuyến không còn là lỗi, Thử lại đọc lại', () async {
      await open([Err(_api('ITINERARY_NOT_FOUND'))]);
      expect(h.state.phase, AssistantHistoryPhase.ready);
      expect(h.state.greeting, isNull);
      await h.controller.send('Câu đầu');
      expect((h.repo.sent.single.conversationId, h.repo.sent.single.tripId), (null, 't1'));
      h.dispose();

      await open([Err(_api('TRIP_NOT_FOUND', 'Không tìm thấy chuyến đi.')), _page([_q('u1'), _a('r1')])]);
      expect(h.state.phase, AssistantHistoryPhase.failed);
      expect(h.state.historyFailure!.displayMessage, 'Không tìm thấy chuyến đi.');
      expect(await h.controller.send('Câu đầu'), AssistantSendOutcome.ignored);

      await h.controller.retryHistory();
      expect(h.state.phase, AssistantHistoryPhase.ready);
      expect(h.state.entries, hasLength(2));
    });

    test('TC-T208-11: rời màn khi đang tải hoặc đang chờ câu dở thì không lỗi, ngừng hỏi', () async {
      final gate = Completer<Result<AssistantHistory>>();
      await open([gate.future]);
      h.subscription.close();
      await pumpEventQueue();
      gate.complete(_page([_q('u1'), _a('r1', status: AssistantReplyStatus.pending)]));
      await pumpEventQueue();
      expect(h.clock.active, 0);
      h.dispose();

      await open([_page([_q('u1'), _a('r1', status: AssistantReplyStatus.pending)])]);
      await h.clock.advance(const Duration(seconds: 2));
      h.subscription.close();
      await pumpEventQueue();
      await h.clock.advance(const Duration(seconds: 10));
      expect(h.repo.fetched, hasLength(1));
      expect(h.clock.active, 0);
    });

    group('TC-T208-23: 409 ASSISTANT_REPLY_PENDING', () {
      final pending = Err<AssistantSendReceipt>(_api('ASSISTANT_REPLY_PENDING', 'La Cà đang trả lời câu trước.'));

      test('đọc lại một lần, thấy câu đang dở rồi câu trả lời', () async {
        h = _Harness.withPages([
          _page([_q('u1'), _a('r1')]),
          _page([_q('u1'), _a('r1'), _q('u2'), _a('r2', status: AssistantReplyStatus.pending)]),
        ]);
        await pumpEventQueue();
        h.repo.sendReplies.add(pending);
        h.repo.fetchReplies.add(Ok(_a('r2', text: 'Xong.')));

        expect(await h.controller.send('Câu khác'), AssistantSendOutcome.failed);
        await pumpEventQueue();

        expect(h.repo.historyCalls, hasLength(2));
        expect(h.state.notice!.failure.displayMessage, 'La Cà đang trả lời câu trước.');
        expect(h.state.isWaiting, isTrue);
        await h.clock.advance(const Duration(seconds: 2));
        expect(h.repo.fetched, ['r2']);
        expect((h.state.entries.last as AssistantAnswerEntry).text, 'Xong.');
      });

      test('đọc lại hỏng thì giữ tin đang có', () async {
        await open([_page([_q('u1'), _a('r1')]), const Err(ServerFailure())]);
        h.repo.sendReplies.add(pending);

        await h.controller.send('Câu khác');
        await pumpEventQueue();

        expect(h.state.entries, hasLength(2));
        expect(h.state.phase, AssistantHistoryPhase.ready);
        expect(h.state.canSend, isTrue);
      });

      test('hỏi chung không đọc lại', () async {
        h = _Harness();
        h.repo.sendReplies.add(pending);

        await h.controller.send('Câu khác');
        await pumpEventQueue();

        expect(h.repo.historyCalls, isEmpty);
      });

      test('đọc lại giữ trạng thái thẻ và đúng đối tượng đề xuất; trang mới chỉ thay tin', () async {
        final old = _proposal();
        await open([
          _page([_q('u1'), _a('r1', proposal: old)]),
          _page([_q('u1'), _a('r1', proposal: _proposal()), _q('u2'), _a('r2')]),
        ]);
        final applying = Completer<ProposalApplyResult>();
        final apply = h.controller.applyProposal(old, _Applier(applying.future));
        h.repo.sendReplies.add(pending);
        await h.controller.send('Câu khác');
        await pumpEventQueue();

        AssistantProposalCard card() => (h.state.entries[1] as AssistantAnswerEntry).card!;
        expect(h.state.entries, hasLength(4));
        expect(card().proposal, same(old));
        expect(card().status, ProposalCardStatus.applying);

        applying.complete(ProposalApplied(const _Handle(), null));
        await apply;
        expect(card().status, ProposalCardStatus.applied);
      });
    });

    test('câu gửi được trong lúc đang đọc lại không bị trang cũ nuốt mất', () async {
      final gate = Completer<Result<AssistantHistory>>();
      await open([_page([_q('u0'), _a('r0')], hasMore: true), Err(_api('ASSISTANT_MESSAGE_NOT_FOUND')), gate.future]);
      final older = h.controller.loadOlder();
      await pumpEventQueue();
      await h.controller.send('Câu mới');

      gate.complete(_page([_q('u0'), _a('r0')]));
      await older;

      expect(h.state.entries.map((e) => e.id), ['u0', 'r0', 'u1', _replyId]);
      expect(h.state.isWaiting, isTrue);
      h.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.completed, text: 'Đây.')));
      await h.clock.advance(const Duration(seconds: 2));
      expect((h.state.entries.last as AssistantAnswerEntry).text, 'Đây.');
    });

    group('BUG-057: trang đọc lại về sau khi đã gửi được câu mới', () {
      final stale = _page([_q('u0'), _a('r0'), _q('ub', 'Câu máy kia'), _a('rb', status: AssistantReplyStatus.pending)]);
      late Completer<Result<AssistantHistory>> slow;

      /// Gửi bị `409`, đọc lại còn treo; máy kia có trả lời nên gửi lại được, rồi trang cũ mới về.
      Future<void> reproduce(FutureOr<Result<AssistantHistory>> again) async {
        slow = Completer();
        await open([_page([_q('u0'), _a('r0')]), slow.future, again]);
        h.repo.sendReplies.add(Err(_api('ASSISTANT_REPLY_PENDING')));
        await h.controller.send('Câu mới');
        await h.controller.send('Câu mới');
        slow.complete(stale);
        await pumpEventQueue();
      }

      test('đọc lại lần nữa: câu máy kia có trả lời, câu vừa gửi vẫn chờ rồi có trả lời', () async {
        await reproduce(
          _page([
            _q('u0'),
            _a('r0'),
            _q('ub', 'Câu máy kia'),
            _a('rb', text: 'Trả lời máy kia.'),
            _q('u1', 'Câu mới'),
            _a(_replyId, status: AssistantReplyStatus.pending),
          ]),
        );

        expect(h.repo.historyCalls, hasLength(3));
        expect(h.state.entries.map((e) => e.id), ['u0', 'r0', 'ub', 'rb', 'u1', _replyId]);
        expect(h.state.entries.whereType<AssistantPendingEntry>().map((e) => e.id), [_replyId]);
        h.repo.fetchReplies.add(Ok(_reply(AssistantReplyStatus.completed, text: 'Đây.')));
        await h.clock.advance(const Duration(seconds: 2));
        expect((h.state.entries.last as AssistantAnswerEntry).text, 'Đây.');
      });

      test('đọc lại lần nữa mà hỏng: giữ các tin đang có, không có ba chấm ở giữa, không gọi thêm', () async {
        await reproduce(const Err(ServerFailure()));

        expect(h.repo.historyCalls, hasLength(3));
        expect(h.state.entries.map((e) => e.id), ['u0', 'r0', 'u1', _replyId]);
        expect(h.state.isWaiting, isTrue);
      });

      test('lần đọc nữa vẫn ra trang cũ mà không gửi thêm câu nào thì không gọi lặp', () async {
        await reproduce(stale);

        expect(h.repo.historyCalls, hasLength(3));
      });

      test('tin cũ hơn về trong lúc đang đọc lại thì không bị ghép xuống cuối cuộc, không gọi thêm', () async {
        for (final status in [AssistantReplyStatus.completed, AssistantReplyStatus.pending]) {
          slow = Completer();
          final older = Completer<Result<AssistantHistory>>();
          await open([_page([_q('u0'), _a('r0')], hasMore: true), older.future, slow.future]);
          final loading = h.controller.loadOlder();
          h.repo.sendReplies.add(Err(_api('ASSISTANT_REPLY_PENDING')));
          await h.controller.send('Câu mới');
          older.complete(_page([_q('u-1'), _a('r-1')]));
          await loading;

          slow.complete(_page([_q('u0'), _a('r0'), _q('ub'), _a('rb', status: status)], hasMore: true));
          await pumpEventQueue();

          expect(h.state.entries.map((e) => e.id), ['u0', 'r0', 'ub', 'rb'], reason: '$status');
          expect(h.state.hasMore, isTrue, reason: 'cuộn lên thì tải lại tin cũ');
          expect(h.repo.historyCalls, hasLength(3));
        }
      });
    });

    group('các lời gọi chen nhau', () {
      final gone = Err<AssistantHistory>(_api('ASSISTANT_MESSAGE_NOT_FOUND'));
      final pending = Err<AssistantSendReceipt>(_api('ASSISTANT_REPLY_PENDING'));

      test('trang đọc lại về khi đang gửi thì bỏ, không tự gọi lại, câu vừa gửi không hiện hai lần', () async {
        await open([
          _page([_q('u0'), _a('r0')], hasMore: true),
          gone,
          _page([_q('u0'), _a('r0'), _q('u1', 'Câu mới'), _a(_replyId, status: AssistantReplyStatus.pending)]),
        ]);
        h.repo.sendGate = Completer();
        final sending = h.controller.send('Câu mới');

        await h.controller.loadOlder();
        expect(h.repo.historyCalls, hasLength(3));
        expect(h.state.olderFailure, isNotNull, reason: 'chờ "Thử lại"');
        await h.controller.loadOlder();
        expect(h.repo.historyCalls, hasLength(3), reason: 'màn gọi lại lúc còn ở gần đầu');

        h.repo.sendGate!.complete(_accepted());
        await sending;
        expect(h.state.entries.map((e) => e.id), ['u0', 'r0', 'u1', _replyId]);
      });

      test('trang cũ hơn về sau khi đã thay bằng trang mới nhất thì bỏ', () async {
        final older = Completer<Result<AssistantHistory>>();
        await open([_page(_run(30, 4), hasMore: true), older.future, _page(_run(100, 4), hasMore: true)]);
        final loading = h.controller.loadOlder();
        h.repo.sendReplies.add(pending);
        await h.controller.send('Câu khác');
        await pumpEventQueue();

        older.complete(_page(_run(20, 10)));
        await loading;

        expect(h.state.entries.map((e) => e.id), ['m100', 'm101', 'm102', 'm103']);
        expect((h.state.hasMore, h.state.isLoadingOlder), (true, false));
      });

      test('hai lần đọc lại: chỉ dùng kết quả của lần sau', () async {
        final slow = Completer<Result<AssistantHistory>>();
        await open([_page(_run(30, 4)), slow.future, _page(_run(100, 4))]);
        h.repo.sendReplies.addAll([pending, pending]);
        await h.controller.send('Câu khác');
        await h.controller.send('Câu khác');
        await pumpEventQueue();

        slow.complete(_page(_run(50, 4)));
        await pumpEventQueue();

        expect(h.state.entries.first.id, 'm100');
      });

      test('đọc lại không tính lại mốc 75 giây của câu đang hỏi', () async {
        final dangling = [_q('u1'), _a('r1', status: AssistantReplyStatus.pending)];
        await open([_page(dangling, hasMore: true), gone, _page(dangling)]);
        await h.clock.advance(const Duration(seconds: 40));

        await h.controller.loadOlder();
        expect(h.state.isWaiting, isTrue);
        await h.clock.advance(const Duration(seconds: 38));

        expect(h.state.entries.last, isA<AssistantFailedEntry>());
      });

      test('câu đang dở mà trả lời về qua lần đọc lại thì không phải đề xuất cũ (§6 quy tắc 12)', () async {
        await open([
          _page([_q('u1'), _a('r1', status: AssistantReplyStatus.pending)], hasMore: true),
          gone,
          _page([_q('u1'), _a('r1', proposal: _proposal())]),
        ]);

        await h.controller.loadOlder();

        expect((h.state.entries.last as AssistantAnswerEntry).card!.fromHistory, isFalse);
        await h.clock.advance(const Duration(seconds: 10));
        expect(h.repo.fetched, isEmpty, reason: 'đã có trả lời thì ngừng hỏi');
      });
    });

    test('lời chào toàn khoảng trắng thì không có', () async {
      await open([const Ok(AssistantHistory(greeting: '  '))]);

      expect(h.state.greeting, isNull);
    });

    test('thẻ từ lịch sử mang fromHistory; áp không xong thì vẫn là thẻ từ lịch sử', () async {
      final proposal = _proposal();
      await open([_page([_q('u1'), _a('r1', proposal: proposal)])]);
      AssistantProposalCard card() => (h.state.entries.last as AssistantAnswerEntry).card!;
      expect(card().fromHistory, isTrue);

      await h.controller.applyProposal(proposal, _Applier(Future.value(const ProposalBusy())));

      expect((card().status, card().fromHistory), (ProposalCardStatus.open, true));
    });
  });

  test('TC-T210-4: thông tin chuyến chỉ có ở cuộc hỏi chung', () async {
    final plan = PlannedTrip(
      destinations: const [(id: 'd-vt', name: 'Vũng Tàu')],
      startDate: DateTime(2027, 1, 8),
      endDate: DateTime(2027, 1, 10),
      budgetVnd: 5000000,
    );
    for (final (tripId, expected) in [(null, plan), ('t1', null)]) {
      h = _Harness(tripId: tripId);
      await pumpEventQueue();
      h.repo.fetchReplies.add(
        Ok(
          AssistantReply(
            id: _replyId,
            conversationId: 'c1',
            status: AssistantReplyStatus.completed,
            text: 'Mình gom đủ rồi.',
            plannedTrip: plan,
          ),
        ),
      );
      await h.controller.send('5 triệu');
      await h.clock.advance(const Duration(seconds: 2));

      final answer = h.state.entries.last as AssistantAnswerEntry;
      expect(answer.text, 'Mình gom đủ rồi.');
      expect(answer.plannedTrip, expected);
      if (tripId == null) h.dispose();
    }
  });
}
