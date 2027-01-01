import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/jobs/job_poller.dart' show PollTimerFactory;
import '../../../core/network/uuid_v7.dart';
import '../../../core/realtime/realtime_session_controller.dart';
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

/// Nhịp hỏi tin mới khi kết nối tức thì chưa dùng được (TASK-199). Lỗi thì giãn dần theo [_retryDelays].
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
    this.replyTo,
    this.failure,
  });

  final String clientMessageId;
  final String idempotencyKey;
  final String text;
  final DateTime createdAt;

  /// Tin được trả lời.
  final ThreadMessage? replyTo;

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

  PendingMessage _withFailure(Failure? failure) => _copy(replyTo: replyTo, failure: failure);

  PendingMessage _withReplyTo(ThreadMessage? replyTo) => _copy(replyTo: replyTo, failure: failure);

  PendingMessage _copy({required ThreadMessage? replyTo, required Failure? failure}) => PendingMessage(
        clientMessageId: clientMessageId,
        idempotencyKey: idempotencyKey,
        text: text,
        createdAt: createdAt,
        replyTo: replyTo,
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
    this.hearts = const {},
    this.recalling = const {},
    this.replyingTo,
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

  /// Ý muốn mới nhất về tim đang chờ máy chủ, theo id tin.
  final Map<String, bool> hearts;

  /// Id các tin đang chờ máy chủ thu hồi.
  final Set<String> recalling;

  /// Tin đang được trả lời ở ô nhập.
  final ThreadMessage? replyingTo;

  /// Tim hiện trên màn: số của máy chủ, cộng hoặc trừ phần của mình đang chờ.
  ({int count, bool mine}) heartOf(ThreadMessage message) {
    final shown = message.isGone ? message : message.withHeart(hearts[message.id] ?? message.isHeartedByMe);
    return (count: shown.heartCount, mine: shown.isHeartedByMe);
  }

  bool get canSend => !recipientGone && (thread?.canSend ?? false);

  ChatThreadState _copy({
    ChatThread? thread,
    List<ThreadMessage>? messages,
    List<PendingMessage>? pending,
    bool? hasMore,
    bool? loadingOlder,
    Failure? Function()? olderFailure,
    bool? recipientGone,
    Map<String, bool>? hearts,
    Set<String>? recalling,
    ThreadMessage? Function()? replyingTo,
  }) =>
      ChatThreadState(
        phase: phase,
        thread: thread ?? this.thread,
        messages: messages ?? this.messages,
        pending: pending ?? this.pending,
        hasMore: hasMore ?? this.hasMore,
        loadingOlder: loadingOlder ?? this.loadingOlder,
        olderFailure: olderFailure == null ? this.olderFailure : olderFailure(),
        failure: failure,
        recipientGone: recipientGone ?? this.recipientGone,
        openedAt: openedAt,
        hearts: hearts ?? this.hearts,
        recalling: recalling ?? this.recalling,
        replyingTo: replyingTo == null ? this.replyingTo : replyingTo(),
      );
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final chatThreadControllerProvider =
    NotifierProvider.autoDispose.family<ChatThreadController, ChatThreadState, ThreadTarget>(
  ChatThreadController.new,
  retry: (_, _) => null,
);

/// Cuộc trò chuyện riêng với một người (TASK-136 §6), và thao tác trên từng tin (TASK-197 §6).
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

  /// `syncSeq` liền mạch cao nhất đã nhận, tính cả khung tức thì; chỉ để biết có lỡ khung hay không.
  int _seenSyncSeq = 0;

  /// Tin cũ vừa đổi mà chưa tải tới trang của nó (quy tắc 3).
  final _held = <String, ThreadMessage>{};

  /// Id mọi tin đã biết là thu hồi, kể cả tin chưa tải tới, để đổi dòng trích (TASK-197 quy tắc 5).
  final _recalled = <String>{};

  /// Id các tin đang có một lời gọi tim: không gọi chồng (TASK-197 quy tắc 2).
  final _hearting = <String>{};

  /// Đang có một lời gọi tắt, bật thông báo: không gọi chồng.
  bool _muting = false;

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

  /// Kết nối tức thì đang dùng được.
  bool get _live => ref.read(realtimeSessionProvider);
  bool _isCurrent(Object epoch) => ref.mounted && identical(epoch, _epoch);

  @override
  ChatThreadState build() {
    ref.watch(communitySessionProvider);
    ref.watch(chatThreadRepositoryProvider);
    ref.onDispose(() => _timer?.cancel());
    final frames = ref.watch(realtimeFramesProvider).stream.listen(_onFrame);
    ref.onDispose(frames.cancel);
    ref.listen(realtimeSessionProvider, (_, live) => live ? _syncSoon() : _resumePolling());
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
      replyTo: state.replyingTo,
    );
    state = state._copy(pending: [...state.pending, message], replyingTo: () => null);
    await _enqueue(message.clientMessageId);
  }

  /// Giữ nguyên `clientMessageId` và khoá, để máy chủ đã nhận lần trước thì trả lại đúng tin đó.
  Future<void> resend(String clientMessageId) async {
    if (!(_pendingOf(clientMessageId)?.canResend ?? false)) return;
    _setFailure(clientMessageId, null);
    await _enqueue(clientMessageId);
  }

  // --- Thao tác trên một tin (TASK-197 §6) ---

  /// Bản mới nhất của tin nếu còn thao tác được; không thì `null`.
  ThreadMessage? usable(String id) {
    if (state.phase != ThreadPhase.ready || state.recalling.contains(id)) return null;
    final message = state.messages.where((m) => m.id == id).firstOrNull;
    return message == null || message.isGone ? null : message;
  }

  /// Chọn tin khác thì thay.
  void startReply(String id) {
    final message = usable(id);
    if (message != null && state.canSend) state = state._copy(replyingTo: () => message);
  }

  void stopReply() => state = state._copy(replyingTo: () => null);

  /// Đổi trên màn ngay rồi mới gọi máy chủ. Trả lỗi cho màn báo; `null` là xong, hoặc kết quả không còn cần báo.
  Future<Failure?> setHeart(String id, bool on) async {
    if (usable(id) == null) return null;
    state = state._copy(hearts: {...state.hearts, id: on});
    // Lượt đang chạy về rồi sẽ gửi ý mới nhất.
    if (!_hearting.add(id)) return null;
    final epoch = _epoch;
    while (true) {
      final wanted = state.hearts[id]!;
      final result = await _repository.setHeart(state.thread!.id, id, wanted);
      if (!_isCurrent(epoch)) return null;
      final now = state.hearts[id];
      // Tin đã thu hồi trong lúc chờ.
      if (now == null) {
        _hearting.remove(id);
        return null;
      }
      final failure = switch (result) { Err(:final failure) => failure, Ok() => null };
      if (failure != null && _isGone(failure)) {
        _becomeUnavailable(failure);
        return null;
      }
      if (failure == null) {
        state = state._copy(messages: [for (final m in state.messages) m.id == id ? m.withHeart(wanted) : m]);
      }
      if (now != wanted) continue;
      _hearting.remove(id);
      state = state._copy(hearts: {...state.hearts}..remove(id));
      return failure;
    }
  }

  /// Chỉ gọi sau khi người dùng đã xác nhận. `null` là không làm, hoặc kết quả đã bị bỏ: không báo gì.
  Future<Result<void>?> recall(String id) async {
    if (!(usable(id)?.isMine ?? false)) return null;
    state = state._copy(hearts: {...state.hearts}..remove(id), recalling: {...state.recalling, id});
    final epoch = _epoch;
    final result = await _repository.recall(state.thread!.id, id);
    if (!_isCurrent(epoch)) return null;
    if (result case Err(:final failure) when _isGone(failure)) {
      _becomeUnavailable(failure);
      return null;
    }
    state = state._copy(recalling: {...state.recalling}..remove(id));
    switch (result) {
      case Ok(:final value):
        _merge([value]);
        return const Ok(null);
      case Err(:final failure):
        // Lượt bù đã báo thu hồi xong, chỉ mất response.
        return _recalled.contains(id) ? const Ok(null) : Err(failure);
    }
  }

  /// Tắt, bật lại thông báo của cuộc (TASK-239): đổi trên màn ngay, hỏng thì trả về giá trị máy chủ đang giữ và trả lỗi
  /// cho màn báo.
  Future<Failure?> setMuted(bool muted) async {
    var saved = state.thread?.muted;
    if (state.phase != ThreadPhase.ready || saved == null) return null;
    state = state._copy(thread: state.thread!.withMuted(muted));
    // Lượt đang chạy về rồi sẽ gửi ý mới nhất.
    if (_muting) return null;
    _muting = true;
    // Rời màn giữa chừng thì ý mới nhất vẫn được gửi.
    final link = ref.keepAlive();
    final epoch = _epoch;
    try {
      while (true) {
        final wanted = state.thread!.muted!;
        final result = await _repository.setMuted(state.thread!.id, wanted);
        if (!_isCurrent(epoch)) return null;
        final failure = switch (result) { Err(:final failure) => failure, Ok() => null };
        final gone = failure != null && _isGone(failure);
        if (failure == null) saved = wanted;
        if (!gone && state.thread!.muted != wanted) continue;
        _muting = false;
        state = state._copy(thread: state.thread!.withMuted(saved!));
        if (gone) _becomeUnavailable(failure);
        return failure;
      }
    } finally {
      link.close();
    }
  }

  /// `inactive` là kéo thanh thông báo, app vẫn ở trước mặt (quy tắc 5).
  void onLifecycle(AppLifecycleState lifecycle) {
    final foreground = lifecycle == AppLifecycleState.resumed || lifecycle == AppLifecycleState.inactive;
    _setActive(foreground: foreground, covered: _covered);
    ref.read(realtimeSessionProvider.notifier).setForeground(foreground);
  }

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
    _recalled.clear();
    _hearting.clear();
    _muting = false;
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
        // Khung tới trong lúc tải bị bỏ qua nên phải bù một lượt.
        _live ? unawaited(_sync()) : _schedule(_pollDelay);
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
    _syncSoon();
    unawaited(_markRead());
  }

  /// Bù ngay; đang có lượt chạy thì chạy thêm một lượt sau nó.
  void _syncSoon() {
    if (!_active) return;
    if (_syncing) {
      _syncAgain = true;
    } else {
      unawaited(_sync());
    }
  }

  void _resumePolling() {
    if (state.phase == ThreadPhase.ready && !_syncing) _schedule(_pollDelay);
  }

  /// Ghép thẳng tin trong khung, không dời [_syncSeq]: mốc bù chỉ lấy từ REST (realtime-api §3). Không ở trước mặt thì
  /// bỏ qua, lúc trở lại sẽ bù.
  void _onFrame(RealtimeFrame frame) {
    if (!_active || state.phase != ThreadPhase.ready) return;
    if (frame.type == 'resync') return _syncSoon();
    if (frame.data['conversationId'] != state.thread!.id) return;
    switch (frame.type) {
      case 'chat.message.created' || 'chat.message.updated':
        final message = _repository.messageFromFrame(frame.data['message']);
        if (message == null) return _syncSoon();
        _merge([message]);
        if (message.syncSeq == _seenSyncSeq + 1) {
          _seenSyncSeq = message.syncSeq;
        } else if (message.syncSeq > _seenSyncSeq) {
          _syncSoon();
        }
      case 'chat.conversation.changed' when !const {'read', 'muted'}.contains(frame.data['reason']):
        // Vào, rời nhóm.
        _syncSoon();
    }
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
          _seenSyncSeq = max(_seenSyncSeq, _syncSeq);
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
    // Kết nối tức thì đang chạy và đã bù xong: thôi hỏi định kỳ. Bù lỗi thì vẫn thử lại tới khi xong.
    if (_failures == 0 && _live) return;
    _schedule(_failures == 0 ? _pollDelay : _retryDelays[(_failures - 1).clamp(0, _retryDelays.length - 1)]);
  }

  // --- Ghép tin (quy tắc 2, 3, 6) ---

  /// [older] là trang nối liền vào đầu đoạn đang có.
  void _merge(List<ThreadMessage> incoming, {bool older = false}) {
    if (incoming.isEmpty) return;
    _noteRecalled(incoming);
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
    final messages = _sorted(byId.values);
    state = state._copy(
      messages: messages,
      pending: _unconfirmed(incoming, messages),
      hearts: _liveHearts(messages),
      replyingTo: () => _latest(state.replyingTo, messages),
    );
  }

  void _replace(ThreadPage page) {
    _page = Object();
    _held.clear();
    _syncSeq = _seenSyncSeq = page.latestSyncSeq;
    _noteRecalled(page.messages);
    final last = page.messages.lastOrNull?.seq ?? 0;
    final known = {for (final m in state.messages) m.id: m};
    final messages = _sorted([
      // Trang có thể chụp trước lúc thu hồi: giữ bản mới hơn đang có.
      for (final m in page.messages)
        if (known[m.id] case final old? when old.syncSeq > m.syncSeq) old else m,
      // Tin vừa gửi xong trong lúc chờ: bản chụp của máy chủ chưa có, lượt bù sau mới trả.
      ...state.messages.where((m) => m.seq > last && m.syncSeq > page.latestSyncSeq),
    ]);
    state = ChatThreadState(
      phase: ThreadPhase.ready,
      thread: state.thread,
      messages: messages,
      pending: _unconfirmed(page.messages, messages),
      hasMore: page.hasMore,
      recipientGone: state.recipientGone,
      openedAt: state.phase == ThreadPhase.ready ? state.openedAt : last,
      hearts: _liveHearts(messages),
      recalling: state.recalling,
      replyingTo: _latest(state.replyingTo, messages),
    );
  }

  void _noteRecalled(List<ThreadMessage> incoming) {
    for (final m in incoming) {
      if (m.recalled) _recalled.add(m.id);
      if (m.replyTo case final quote? when quote.recalled) _recalled.add(quote.messageId);
    }
  }

  /// `seq` tăng dần, dòng trích của tin đã thu hồi đổi theo.
  List<ThreadMessage> _sorted(Iterable<ThreadMessage> messages) => [
        for (final m in messages) _recalled.contains(m.replyTo?.messageId) ? m.withRecalledQuote() : m,
      ]..sort((a, b) => a.seq.compareTo(b.seq));

  /// Bản mới nhất đã biết của tin đang được trả lời.
  ThreadMessage? _latest(ThreadMessage? original, List<ThreadMessage> messages) {
    if (original == null) return null;
    final known = messages.where((m) => m.id == original.id).firstOrNull ?? original;
    return _recalled.contains(known.id) ? known.asRecalled() : known;
  }

  /// Tin vừa bị thu hồi hoặc bị ẩn thì bỏ ý tim đang chờ.
  Map<String, bool> _liveHearts(List<ThreadMessage> messages) {
    if (state.hearts.isEmpty) return state.hearts;
    final gone = {for (final m in messages) if (m.isGone) m.id};
    return {
      for (final MapEntry(:key, :value) in state.hearts.entries)
        if (!gone.contains(key)) key: value,
    };
  }

  /// Máy chủ đã trả tin nào thì tin đó không còn chờ nữa. [messages] để lấy bản mới của tin được trả lời.
  List<PendingMessage> _unconfirmed(List<ThreadMessage> incoming, List<ThreadMessage> messages) {
    if (state.pending.isEmpty) return state.pending;
    final confirmed = {for (final m in incoming) ?m.clientMessageId};
    return [
      for (final p in state.pending)
        if (!confirmed.contains(p.clientMessageId)) p._withReplyTo(_latest(p.replyTo, messages)),
    ];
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
        replyToMessageId: message.replyTo?.id,
      );
      if (!_isCurrent(epoch)) return;
      switch (result) {
        case Ok(:final value):
          _merge([value]);
        case Err(:final failure) when _isGone(failure):
          return _becomeUnavailable(failure);
        case Err(:final failure):
          _setFailure(message.clientMessageId, failure);
          if (failure case ApiFailure(code: 'CHAT_RECIPIENT_UNAVAILABLE')) {
            state = state._copy(recipientGone: true, replyingTo: () => null);
          }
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
      // Im lặng, lượt hỏi sau báo lại. Đang nhận tức thì thì không có lượt hỏi nào đang chờ nên phải hẹn.
      if (_readUpTo == last.seq) _readUpTo = before;
      if (_live && !_syncing && !_isSignedOut(failure)) _schedule(_retryDelays.first);
    }
  }
}
