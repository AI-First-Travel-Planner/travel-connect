import 'dart:async';
import 'dart:collection';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/jobs/job_poller.dart' show PollTimerFactory;
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/chat_thread.dart';
import '../domain/chat_thread_repository.dart';
import 'chat_list_controller.dart' show chatClockProvider;

/// `null` là bản này chưa có trò chuyện: `openChat` mở màn chờ (bản prod, AC-T136-1).
final chatThreadRepositoryProvider = Provider<ChatThreadRepository?>((ref) => null);

/// Bộ hẹn giờ của lượt hỏi tin mới; test thay bằng bản bấm tay.
final chatPollTimerProvider = Provider<PollTimerFactory>((ref) => Timer.new);

/// Nhịp hỏi tin mới, dùng tạm tới khi có WebSocket (TASK-199). Lỗi thì giãn dần theo [_retryDelays].
const _pollDelay = Duration(seconds: 2);
const _retryDelays = [Duration(seconds: 4), Duration(seconds: 8), Duration(seconds: 16), Duration(seconds: 30)];

const _conversationGone = 'CHAT_CONVERSATION_NOT_FOUND';
const _unavailableCodes = {_conversationGone, 'COMMUNITY_PROFILE_NOT_FOUND', 'CHAT_SELF_TARGET', 'TRIP_NOT_FOUND'};

enum ThreadPhase {
  loading,
  ready,

  /// Lỗi có thể thử lại.
  failed,

  /// Đã chặn nhau, tài khoản không còn, hoặc không còn trong chuyến; không nói là bên nào.
  unavailable,

  /// Chính mình đang chặn người này.
  blocked,
}

/// Tin đang gửi hoặc chưa gửi được, chỉ có trên máy.
class PendingMessage {
  const PendingMessage({
    required this.clientMessageId,
    required this.idempotencyKey,
    required this.text,
    required this.createdAt,
    this.failure,
  });

  final String clientMessageId;
  final String idempotencyKey;
  final String text;
  final DateTime createdAt;

  /// `null` là đang gửi hoặc chờ tới lượt.
  final Failure? failure;

  bool get isSending => failure == null;

  /// Máy chủ giữ kết quả 4xx theo khoá, nên lỗi do nội dung hoặc người nhận thì gửi lại vẫn ra lỗi đó (§7).
  bool get canResend => switch (failure) {
        null => false,
        ApiFailure(:final code) => code.startsWith('AUTH_') ||
            const {'COMMON_RATE_LIMITED', 'COMMON_IDEMPOTENCY_IN_PROGRESS', 'ACCOUNT_NOT_REGISTERED'}.contains(code),
        _ => true,
      };

  PendingMessage _withFailure(Failure? failure) => PendingMessage(
        clientMessageId: clientMessageId,
        idempotencyKey: idempotencyKey,
        text: text,
        createdAt: createdAt,
        failure: failure,
      );
}

class ChatThreadState {
  const ChatThreadState({
    this.phase = ThreadPhase.loading,
    this.thread,
    this.messages = const [],
    this.pending = const [],
    this.hasMore = false,
    this.loadingOlder = false,
    this.olderFailure,
    this.failure,
    this.recipientGone = false,
    this.openedAt = 0,
  });

  final ThreadPhase phase;

  /// Còn giữ khi đã chặn để có tên.
  final ChatThread? thread;

  /// Đoạn liền mạch tới tin mới nhất, `seq` tăng dần.
  final List<ThreadMessage> messages;

  /// Luôn nằm dưới [messages], theo thứ tự bấm Gửi.
  final List<PendingMessage> pending;
  final bool hasMore;
  final bool loadingOlder;
  final Failure? olderFailure;

  /// Lý do của [ThreadPhase.failed], [ThreadPhase.unavailable].
  final Failure? failure;

  /// Vừa biết người kia đã xoá tài khoản.
  final bool recipientGone;

  /// `seq` mới nhất lúc mở cuộc; tin có `seq` lớn hơn là tin đến trong lúc đang xem.
  final int openedAt;

  bool get canSend => !recipientGone && (thread?.canSend ?? false);

  ChatThreadState _copy({
    List<ThreadMessage>? messages,
    List<PendingMessage>? pending,
    bool? hasMore,
    bool? loadingOlder,
    Failure? Function()? olderFailure,
    bool? recipientGone,
  }) =>
      ChatThreadState(
        phase: phase,
        thread: thread,
        messages: messages ?? this.messages,
        pending: pending ?? this.pending,
        hasMore: hasMore ?? this.hasMore,
        loadingOlder: loadingOlder ?? this.loadingOlder,
        olderFailure: olderFailure == null ? this.olderFailure : olderFailure(),
        failure: failure,
        recipientGone: recipientGone ?? this.recipientGone,
        openedAt: openedAt,
      );
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final chatThreadControllerProvider =
    NotifierProvider.autoDispose.family<ChatThreadController, ChatThreadState, ThreadTarget>(
  ChatThreadController.new,
  retry: (_, _) => null,
);

/// Cuộc trò chuyện riêng với một người (TASK-136 §6).
class ChatThreadController extends Notifier<ChatThreadState> {
  ChatThreadController(this.target) : accountId = target.accountId ?? target.thread?.other?.accountId;

  final ThreadTarget target;

  /// `null` là chưa biết người kia, hoặc người đó đã xoá tài khoản: không có ai để chặn.
  final String? accountId;

  /// Đổi mỗi lần mở lại cuộc, chặn, hết phiên: kết quả của lời gọi phát trước đó bị bỏ.
  Object _epoch = Object();

  /// Đổi mỗi lần thay toàn bộ tin: trang tin cũ gọi trước đó không còn khớp (quy tắc 6).
  Object _page = Object();

  /// Mốc bù tin, chỉ lấy từ lần tải đầu và các lần bù (quy tắc 1).
  int _syncSeq = 0;

  /// Tin cũ vừa đổi mà chưa tải tới trang của nó (quy tắc 3).
  final _held = <String, ThreadMessage>{};

  final _queue = Queue<String>();
  Future<void>? _sending;

  Timer? _timer;
  bool _syncing = false;
  bool _syncAgain = false;
  bool _mustReload = false;
  int _failures = 0;

  bool _foreground = true;
  bool _covered = false;

  int? _visibleSeq;
  int _readUpTo = 0;

  /// Vừa bỏ chặn, máy chủ có thể chưa ghi xong (quy tắc 9).
  bool _awaitingUnblock = false;
  bool _unblocking = false;

  ChatThreadRepository get _repository => ref.read(chatThreadRepositoryProvider)!;
  bool get _active => _foreground && !_covered;
  bool _isCurrent(Object epoch) => ref.mounted && identical(epoch, _epoch);

  @override
  ChatThreadState build() {
    ref.watch(communitySessionProvider);
    ref.watch(chatThreadRepositoryProvider);
    ref.onDispose(() => _timer?.cancel());
    ref.listen(
      communityInteractionsProvider.select((s) => (blocked: _isBlocked(s), revision: s.hideRevision)),
      (before, now) => _onInteractions(before!, now),
    );
    _reset();
    _awaitingUnblock = false;
    if (_isBlocked(ref.read(communityInteractionsProvider))) {
      return ChatThreadState(phase: ThreadPhase.blocked, thread: target.thread);
    }
    unawaited(_open());
    return ChatThreadState(thread: target.thread);
  }

  bool _isBlocked(CommunityInteractions s) => accountId != null && s.isBlocked(accountId!);

  void retry() => _reopen();

  /// Tải trang tin cũ hơn. Lần trước hỏng thì chờ bấm Thử lại ([retry]).
  Future<void> loadOlder({bool retry = false}) async {
    final s = state;
    if (s.phase != ThreadPhase.ready || !s.hasMore || s.loadingOlder || s.messages.isEmpty) return;
    if (s.olderFailure != null && !retry) return;
    final (epoch, page) = (_epoch, _page);
    state = s._copy(loadingOlder: true, olderFailure: () => null);
    final result = await _repository.messages(s.thread!.id, before: s.messages.first.seq);
    if (!_isCurrent(epoch) || !identical(page, _page)) return;
    switch (result) {
      case Ok(:final value):
        _merge(value.messages, older: true);
        state = state._copy(hasMore: value.hasMore && value.messages.isNotEmpty, loadingOlder: false);
      case Err(:final failure) when _isGone(failure):
        _becomeUnavailable(failure);
      case Err(:final failure):
        state = state._copy(loadingOlder: false, olderFailure: () => failure);
    }
  }

  /// Xong khi hàng gửi đã chạy hết.
  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || state.phase != ThreadPhase.ready || !state.canSend) return;
    final message = PendingMessage(
      clientMessageId: generateUuidV7(),
      idempotencyKey: generateUuidV7(),
      text: text,
      createdAt: ref.read(chatClockProvider)(),
    );
    state = state._copy(pending: [...state.pending, message]);
    await _enqueue(message.clientMessageId);
  }

  /// Giữ nguyên `clientMessageId` và khoá, để máy chủ đã nhận lần trước thì trả lại đúng tin đó.
  Future<void> resend(String clientMessageId) async {
    if (!(_pendingOf(clientMessageId)?.canResend ?? false)) return;
    _setFailure(clientMessageId, null);
    await _enqueue(clientMessageId);
  }

  /// `inactive` là kéo thanh thông báo, app vẫn ở trước mặt (quy tắc 5).
  void onLifecycle(AppLifecycleState lifecycle) => _setActive(
        foreground: lifecycle == AppLifecycleState.resumed || lifecycle == AppLifecycleState.inactive,
        covered: _covered,
      );

  /// Có màn hoặc tấm khác nằm trên.
  void setCovered(bool covered) => _setActive(foreground: _foreground, covered: covered);

  /// Màn báo `seq` của tin máy chủ mới nhất nếu đang nhìn thấy nó, không thì `null`.
  void newestVisible(int? seq) {
    // Màn báo mỗi lần dựng, cuộn; lần trước hỏng thì chờ lượt hỏi sau báo lại.
    if (seq == _visibleSeq) return;
    _visibleSeq = seq;
    unawaited(_markRead());
  }

  /// Lỗi thì trả [Failure] cho màn báo.
  Future<Failure?> unblock() async {
    _unblocking = true;
    try {
      return await ref.read(communityInteractionsProvider.notifier).setBlocked(accountId!, false);
    } finally {
      _unblocking = false;
    }
  }

  void _onInteractions(({bool blocked, int revision}) before, ({bool blocked, int revision}) now) {
    if (now.blocked) {
      if (before.blocked) return;
      _awaitingUnblock = false;
      _reset();
      state = ChatThreadState(phase: ThreadPhase.blocked, thread: state.thread);
    } else if (before.blocked) {
      _awaitingUnblock = now.revision == before.revision;
      _reopen();
    } else if (_awaitingUnblock && now.revision != before.revision) {
      _awaitingUnblock = false;
      _reopen();
    }
  }

  void _reopen() {
    _reset();
    state = ChatThreadState(thread: state.thread);
    unawaited(_open());
  }

  void _reset() {
    _epoch = Object();
    _page = Object();
    _timer?.cancel();
    _syncing = _syncAgain = _mustReload = false;
    _failures = 0;
    _held.clear();
    _queue.clear();
    _sending = null;
    _visibleSeq = null;
    _readUpTo = 0;
  }

  Future<void> _open() async {
    final epoch = _epoch;
    var thread = target.thread;
    if (thread == null) {
      final opened = await switch (target.tripId) {
        final tripId? => _repository.openTripGroup(tripId),
        null => _repository.openDirect(accountId!),
      };
      if (!_isCurrent(epoch)) return;
      switch (opened) {
        case Err(:final failure):
          return _openFailed(failure);
        case Ok(:final value):
          thread = value;
          state = ChatThreadState(thread: thread);
      }
    }
    final loaded = await _repository.messages(thread.id);
    if (!_isCurrent(epoch)) return;
    switch (loaded) {
      case Err(:final failure):
        _openFailed(failure);
      case Ok(value: final page):
        _awaitingUnblock = false;
        _replace(page);
        _schedule(_pollDelay);
    }
  }

  void _openFailed(Failure failure) {
    // Lệnh bỏ chặn còn đang chạy: máy chủ ghi xong thì tải lại, chưa vội nói là không mở được.
    if (_isGone(failure) && _awaitingUnblock && _unblocking) return;
    if (_isGone(failure)) return _becomeUnavailable(failure);
    state = ChatThreadState(phase: ThreadPhase.failed, thread: state.thread, failure: failure);
  }

  void _becomeUnavailable(Failure failure) {
    _reset();
    state = ChatThreadState(phase: ThreadPhase.unavailable, thread: state.thread, failure: failure);
  }

  static bool _isGone(Failure failure) => failure is ApiFailure && _unavailableCodes.contains(failure.code);

  static bool _isSignedOut(Failure failure) =>
      failure is UnauthenticatedFailure ||
      failure is ApiFailure && (failure.code.startsWith('AUTH_') || failure.code == 'ACCOUNT_NOT_REGISTERED');

  // --- Hỏi tin mới (quy tắc 4 đến 6) ---

  void _setActive({required bool foreground, required bool covered}) {
    final before = _active;
    _foreground = foreground;
    _covered = covered;
    if (_active == before) return;
    if (!_active) {
      _timer?.cancel();
      _syncAgain = false;
      return;
    }
    if (_syncing) {
      _syncAgain = true;
    } else {
      unawaited(_sync());
    }
    unawaited(_markRead());
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    if (_active) _timer = ref.read(chatPollTimerProvider)(delay, () => unawaited(_sync()));
  }

  Future<void> _sync() async {
    if (_syncing || !_active || state.phase != ThreadPhase.ready) return;
    _timer?.cancel();
    _syncing = true;
    _syncAgain = false;
    final epoch = _epoch;
    final id = state.thread!.id;
    Failure? failure;
    if (!_mustReload) {
      final result = await _repository.messages(id, since: _syncSeq);
      if (!_isCurrent(epoch)) return;
      switch (result) {
        case Ok(:final value):
          _syncSeq = value.latestSyncSeq;
          _merge(value.messages);
        case Err(failure: ApiFailure(code: 'CHAT_SYNC_TOO_OLD')):
          _mustReload = true;
        case Err(failure: final f):
          failure = f;
      }
    }
    if (_mustReload) {
      final result = await _repository.messages(id);
      if (!_isCurrent(epoch)) return;
      switch (result) {
        case Ok(:final value):
          _mustReload = false;
          _replace(value);
        case Err(failure: final f):
          failure = f;
      }
    }
    _syncing = false;
    if (failure == null) {
      _failures = 0;
      unawaited(_markRead());
    } else if (_isGone(failure)) {
      return _becomeUnavailable(failure);
    } else {
      _failures++;
    }
    if (_syncAgain) return _sync();
    // Hết phiên: ngừng hỏi, app hoặc màn trở lại trước mặt mới hỏi tiếp (§7).
    if (failure != null && _isSignedOut(failure)) return;
    _schedule(_failures == 0 ? _pollDelay : _retryDelays[(_failures - 1).clamp(0, _retryDelays.length - 1)]);
  }

  // --- Ghép tin (quy tắc 2, 3, 6) ---

  /// [older] là trang nối liền vào đầu đoạn đang có.
  void _merge(List<ThreadMessage> incoming, {bool older = false}) {
    if (incoming.isEmpty) return;
    final byId = {for (final m in state.messages) m.id: m};
    final oldest = state.messages.firstOrNull?.seq;
    for (final m in incoming) {
      final known = byId[m.id] ?? _held.remove(m.id);
      final newest = known != null && known.syncSeq > m.syncSeq ? known : m;
      if (!older && state.hasMore && oldest != null && m.seq < oldest) {
        _held[m.id] = newest;
      } else {
        byId[m.id] = newest;
      }
    }
    state = state._copy(messages: _sorted(byId.values), pending: _unconfirmed(incoming));
  }

  void _replace(ThreadPage page) {
    _page = Object();
    _held.clear();
    _syncSeq = page.latestSyncSeq;
    final last = page.messages.lastOrNull?.seq ?? 0;
    state = ChatThreadState(
      phase: ThreadPhase.ready,
      thread: state.thread,
      messages: _sorted([
        ...page.messages,
        // Tin vừa gửi xong trong lúc chờ: bản chụp của máy chủ chưa có, lượt bù sau mới trả.
        ...state.messages.where((m) => m.seq > last && m.syncSeq > page.latestSyncSeq),
      ]),
      pending: _unconfirmed(page.messages),
      hasMore: page.hasMore,
      recipientGone: state.recipientGone,
      openedAt: state.phase == ThreadPhase.ready ? state.openedAt : last,
    );
  }

  static List<ThreadMessage> _sorted(Iterable<ThreadMessage> messages) =>
      [...messages]..sort((a, b) => a.seq.compareTo(b.seq));

  /// Máy chủ đã trả tin nào thì tin đó không còn chờ nữa.
  List<PendingMessage> _unconfirmed(List<ThreadMessage> incoming) {
    if (state.pending.isEmpty) return state.pending;
    final confirmed = {for (final m in incoming) ?m.clientMessageId};
    return [...state.pending.where((p) => !confirmed.contains(p.clientMessageId))];
  }

  // --- Hàng gửi (quy tắc 7) ---

  PendingMessage? _pendingOf(String clientMessageId) =>
      state.pending.where((p) => p.clientMessageId == clientMessageId).firstOrNull;

  void _setFailure(String clientMessageId, Failure? failure) => state = state._copy(pending: [
        for (final p in state.pending) p.clientMessageId == clientMessageId ? p._withFailure(failure) : p,
      ]);

  Future<void> _enqueue(String clientMessageId) {
    _queue.add(clientMessageId);
    return _sending ??= _drain();
  }

  Future<void> _drain() async {
    final epoch = _epoch;
    while (_queue.isNotEmpty) {
      final message = _pendingOf(_queue.removeFirst());
      // Lượt bù đã thấy tin này trên máy chủ.
      if (message == null) continue;
      final result = await _repository.send(
        state.thread!.id,
        clientMessageId: message.clientMessageId,
        text: message.text,
        idempotencyKey: message.idempotencyKey,
      );
      if (!_isCurrent(epoch)) return;
      switch (result) {
        case Ok(:final value):
          _merge([value]);
        case Err(:final failure) when _isGone(failure):
          return _becomeUnavailable(failure);
        case Err(:final failure):
          _setFailure(message.clientMessageId, failure);
          if (failure case ApiFailure(code: 'CHAT_RECIPIENT_UNAVAILABLE')) state = state._copy(recipientGone: true);
      }
    }
    _sending = null;
  }

  // --- Đã đọc (quy tắc 8) ---

  Future<void> _markRead() async {
    final last = state.messages.lastOrNull;
    if (!_active || last == null || last.isMine || last.seq != _visibleSeq || last.seq <= _readUpTo) return;
    final (epoch, before) = (_epoch, _readUpTo);
    _readUpTo = last.seq;
    final result = await _repository.markRead(state.thread!.id, last.seq);
    if (!_isCurrent(epoch)) return;
    if (result case Err(:final failure)) {
      if (_isGone(failure)) return _becomeUnavailable(failure);
      // Im lặng, lượt hỏi sau báo lại.
      if (_readUpTo == last.seq) _readUpTo = before;
    }
  }
}
