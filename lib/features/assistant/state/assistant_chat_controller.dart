import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/jobs/job_poller.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/assistant_proposal/domain/change_proposal.dart';
import '../../../core/shared/assistant_proposal/domain/partial_trip.dart';
import '../../../core/shared/assistant_proposal/domain/planned_trip.dart';
import '../domain/assistant.dart';

/// Provider nền: mặc định ném lỗi để quên override là biết ngay. Gắn ở `data_overrides.dart`.
final assistantRepositoryProvider = Provider<AssistantRepository>(
  (ref) => throw UnimplementedError('assistantRepositoryProvider chưa được override'),
);

/// Đồng hồ và hẹn giờ của màn La Cà; test thay bằng bản giả (TASK-121 §11 A3).
class AssistantClock {
  const AssistantClock({this.now = DateTime.now, this.createTimer = Timer.new});

  final DateTime Function() now;
  final PollTimerFactory createTimer;
}

final assistantClockProvider = Provider<AssistantClock>((ref) => const AssistantClock());

/// Hỏi trạng thái 2 giây một lần (ADR-E03 Decision 5).
const assistantPollInterval = Duration(seconds: 2);

/// Máy chủ chuyển `failed` sau 60 giây; app chờ thêm 15 giây cho mạng chậm rồi thôi (§11 A2).
const assistantReplyDeadline = Duration(seconds: 75);

/// Độ dài tối đa một câu (contract §2.1).
const assistantMaxLength = 1000;

const _conversationNotFound = 'ASSISTANT_CONVERSATION_NOT_FOUND';
const _messageNotFound = 'ASSISTANT_MESSAGE_NOT_FOUND';
const _quotaExceeded = 'ASSISTANT_QUOTA_EXCEEDED';
const _replyPending = 'ASSISTANT_REPLY_PENDING';
const _sendInProgress = 'COMMON_IDEMPOTENCY_IN_PROGRESS';
const _itineraryNotFound = 'ITINERARY_NOT_FOUND';

/// 0:00 giờ Việt Nam (UTC+7, không đổi giờ) kế tiếp, theo giờ UTC: mốc `resetsAt` của contract §3.5.
DateTime nextVietnamMidnight(DateTime now) {
  const offset = Duration(hours: 7);
  final vn = now.toUtc().add(offset);
  return DateTime.utc(vn.year, vn.month, vn.day + 1).subtract(offset);
}

/// Một dòng trong vùng tin.
sealed class AssistantChatEntry {
  const AssistantChatEntry({this.id});

  /// Id tin ở máy chủ.
  final String? id;
}

/// Câu của người dùng, bên phải.
final class AssistantUserEntry extends AssistantChatEntry {
  const AssistantUserEntry(this.text, {super.id});

  final String text;
}

/// La Cà đang nghĩ (ba chấm).
final class AssistantPendingEntry extends AssistantChatEntry {
  const AssistantPendingEntry({super.id});
}

/// Trả lời `completed`. [text] `null` khi chỉ có thẻ nơi đi, thẻ đề xuất hoặc thông tin chuyến.
final class AssistantAnswerEntry extends AssistantChatEntry {
  const AssistantAnswerEntry({
    super.id,
    this.text,
    this.places = const [],
    this.card,
    this.isPlanningTrip = false,
    this.plannedTrip,
    this.partialTrip,
  });

  final String? text;
  final List<AssistantPlaceSuggestion> places;

  /// Thẻ đề xuất sửa lịch (TASK-122), chỉ ở cuộc theo chuyến.
  final AssistantProposalCard? card;

  /// Câu nói chuyện lên lịch, và thông tin chuyến khi đã đủ (TASK-210), chỉ ở cuộc hỏi chung.
  final bool isPlanningTrip;
  final PlannedTrip? plannedTrip;

  /// Phần La Cà đã gom, có thể chưa đủ (TASK-211), chỉ ở cuộc hỏi chung.
  final PartialTrip? partialTrip;
}

/// Trạng thái thẻ đề xuất (TASK-122 §4). Chỉ ở bộ nhớ: rời màn là mất (§5b).
enum ProposalCardStatus {
  /// Còn hai nút.
  open,

  /// Đang gửi `PUT`: hai nút mờ.
  applying,

  /// "Đã đổi lịch trình".
  applied,

  /// "Lịch trình giữ nguyên": người dùng giữ nguyên, hoặc đề xuất quá giờ, lịch đã khác.
  kept,
}

class AssistantProposalCard {
  const AssistantProposalCard(
    this.proposal, {
    this.status = ProposalCardStatus.open,
    this.firstChangedDate,
    this.fromHistory = false,
  });

  final ChangeProposal proposal;

  /// Đọc từ lịch sử chứ không nhận trong lần mở này: còn nút hay không tuỳ `version` của lịch (TASK-208 §6
  /// quy tắc 11, 12).
  final bool fromHistory;
  final ProposalCardStatus status;

  /// Ngày "Xem lịch trình" mở ở RD-63, khi [status] là [ProposalCardStatus.applied].
  final DateTime? firstChangedDate;

  AssistantProposalCard withStatus(ProposalCardStatus status, {DateTime? firstChangedDate}) => AssistantProposalCard(
    proposal,
    status: status,
    firstChangedDate: firstChangedDate,
    fromHistory: fromHistory,
  );
}

/// Trả lời `unsupported`: câu máy chủ gửi, lịch giữ nguyên (contract §3.3). Màn hiện kèm gợi ý của cuộc mới.
final class AssistantUnsupportedEntry extends AssistantChatEntry {
  const AssistantUnsupportedEntry(this.text, {super.id});

  final String text;
}

/// La Cà chưa trả lời được ([question] để "Thử lại" gửi lại đúng câu đó; rỗng khi câu đó nằm ở trang tin chưa tải).
final class AssistantFailedEntry extends AssistantChatEntry {
  const AssistantFailedEntry(this.question, {super.id});

  final String question;
}

/// Thanh báo sau một lần gửi không được. [retryable]: "Thử lại" gửi lại cùng `Idempotency-Key`.
class AssistantNotice {
  const AssistantNotice(this.failure, {required this.retryable});

  final Failure failure;
  final bool retryable;
}

/// Trang tin đầu của cuộc theo chuyến (TASK-208 §4). Hỏi chung luôn [ready].
enum AssistantHistoryPhase { loading, failed, ready }

class AssistantChatState {
  const AssistantChatState({
    this.phase = AssistantHistoryPhase.ready,
    this.historyFailure,
    this.entries = const [],
    this.greeting,
    this.hasMore = false,
    this.isLoadingOlder = false,
    this.olderFailure,
    this.isSending = false,
    this.notice,
    this.lockedUntil,
  });

  final AssistantHistoryPhase phase;

  /// Lý do khi [phase] là [AssistantHistoryPhase.failed].
  final Failure? historyFailure;
  final List<AssistantChatEntry> entries;

  /// Lời chào của máy chủ; `null` khi không có.
  final String? greeting;

  /// Máy chủ còn tin cũ hơn.
  final bool hasMore;
  final bool isLoadingOlder;
  final Failure? olderFailure;

  /// Đang gửi `POST`, chưa có `202`.
  final bool isSending;
  final AssistantNotice? notice;

  /// Hết lượt (`429`): khoá ô nhập tới mốc này (FR-T121-5).
  final DateTime? lockedUntil;

  bool get isWaiting => entries.isNotEmpty && entries.last is AssistantPendingEntry;

  /// Vị trí câu lên lịch mới nhất, -1 khi chưa có. La Cà đang gom lại thì thông tin đủ ở câu cũ không còn đúng
  /// (TASK-210 §4).
  int get lastPlanningIndex => entries.lastIndexWhere((e) => e is AssistantAnswerEntry && e.isPlanningTrip);

  /// Thông tin chuyến đã đủ, đang có nút "Xem lại thông tin chuyến".
  PlannedTrip? get readyTrip => switch (lastPlanningIndex) {
    < 0 => null,
    final i => (entries[i] as AssistantAnswerEntry).plannedTrip,
  };

  /// Thông tin cho thanh Tạo chuyến: phần La Cà gom gần nhất; chưa có thì đọc câu người dùng, [unsent] là câu còn
  /// trong ô nhập khi hết lượt (TASK-211 §6 luật 1, 2).
  PartialTrip tripSoFar({String unsent = ''}) =>
      entries.whereType<AssistantAnswerEntry>().map((e) => e.partialTrip).nonNulls.lastOrNull ??
      PartialTrip.fromWords([...entries.whereType<AssistantUserEntry>().map((e) => e.text), unsent]);
  bool get canSend => phase == AssistantHistoryPhase.ready && !isSending && !isWaiting && lockedUntil == null;

  AssistantChatState copyWith({
    List<AssistantChatEntry>? entries,
    String? Function()? greeting,
    bool? hasMore,
    bool? isLoadingOlder,
    Failure? Function()? olderFailure,
    bool? isSending,
    AssistantNotice? Function()? notice,
    DateTime? Function()? lockedUntil,
  }) => AssistantChatState(
    phase: phase,
    historyFailure: historyFailure,
    entries: entries ?? this.entries,
    greeting: greeting == null ? this.greeting : greeting(),
    hasMore: hasMore ?? this.hasMore,
    isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
    olderFailure: olderFailure == null ? this.olderFailure : olderFailure(),
    isSending: isSending ?? this.isSending,
    notice: notice == null ? this.notice : notice(),
    lockedUntil: lockedUntil == null ? this.lockedUntil : lockedUntil(),
  );
}

enum AssistantSendOutcome { sent, failed, ignored }

/// Một cuộc trò chuyện theo [AssistantChatController.tripId] (`null` là hỏi chung). `autoDispose`: rời màn là bỏ cả
/// cuộc; mở lại thì cuộc theo chuyến đọc từ máy chủ (contract §2.5), hỏi chung bắt đầu lại (§3.2).
final assistantChatControllerProvider =
    NotifierProvider.autoDispose.family<AssistantChatController, AssistantChatState, String?>(
      AssistantChatController.new,
    );

/// Gửi câu, hỏi trạng thái trả lời, xử lý lỗi theo TASK-121 §6, §7. Không log câu hỏi, câu trả lời, id (NFR-02).
class AssistantChatController extends Notifier<AssistantChatState> {
  AssistantChatController(this.tripId);

  final String? tripId;

  String? _conversationId;

  /// Lần gửi chưa thành công còn cho "Thử lại" cùng key. [fromInput]: câu lấy từ ô nhập (màn xoá ô khi gửi được).
  ({String text, String key, bool fromInput})? _attempt;
  JobPoller<AssistantReply>? _poller;

  /// Id câu trả lời [_poller] đang hỏi.
  String? _polling;
  Timer? _unlock;

  /// Id tin cũ nhất máy chủ đã trả: `before` của lần tải tiếp.
  String? _oldestId;

  /// Tăng khi các tin bị thay bằng trang mới nhất: trang cũ hơn đang tải dở thì bỏ.
  var _epoch = 0;

  /// Chỉ kết quả của lần đọc lại gần nhất được dùng.
  var _rereads = 0;

  /// Đã đọc lại vì `before` không còn: một lần cho mỗi lần mở màn (TASK-208 §6 quy tắc 8).
  var _restarted = false;

  /// Các câu trả lời đã có, theo id. Đọc lại thì dùng đúng dòng này, để thẻ giữ trạng thái và đúng đối tượng đề
  /// xuất, và để trang về muộn không đưa câu đã trả lời về ba chấm.
  final _answered = <String, AssistantChatEntry>{};

  /// Câu của lần "Thử lại" đang treo, nếu có: màn xoá ô nhập khi câu đó gửi được.
  String? get retryText => _attempt?.fromInput == true ? _attempt!.text : null;

  @override
  AssistantChatState build() {
    ref.onDispose(() {
      _poller?.stop();
      _unlock?.cancel();
    });
    if (tripId == null) return const AssistantChatState();
    unawaited(_loadFirst());
    return const AssistantChatState(phase: AssistantHistoryPhase.loading);
  }

  Future<Result<AssistantHistory>> _fetchHistory({String? before}) =>
      ref.read(assistantRepositoryProvider).fetchHistory(tripId!, before: before);

  Future<void> _loadFirst() async {
    final result = await _fetchHistory();
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value):
        _showNewest(value);
      // Chuyến chưa có lịch trên máy chủ: cuộc mới, gửi bằng `tripId` (TASK-208 §6 quy tắc 3).
      case Err(failure: ApiFailure(code: _itineraryNotFound)):
        state = const AssistantChatState();
      case Err(:final failure):
        state = AssistantChatState(phase: AssistantHistoryPhase.failed, historyFailure: failure);
    }
  }

  /// "Thử lại" khi chưa đọc được tin cũ.
  Future<void> retryHistory() async {
    if (state.phase != AssistantHistoryPhase.failed) return;
    state = const AssistantChatState(phase: AssistantHistoryPhase.loading);
    await _loadFirst();
  }

  /// Thay các tin đang có bằng trang mới nhất [page], rồi [sentSince] là tin gửi sau lúc bắt đầu đọc.
  void _showNewest(AssistantHistory page, {List<AssistantChatEntry> sentSince = const []}) {
    _epoch++;
    _conversationId = page.conversationId ?? _conversationId;
    _oldestId = page.oldestId;
    final base = state.phase == AssistantHistoryPhase.ready ? state : const AssistantChatState();
    state = base.copyWith(
      entries: [..._entriesOf(page.messages, newest: true), ...sentSince],
      greeting: () => _greetingOf(page),
      hasMore: page.hasMore && page.oldestId != null,
      isLoadingOlder: false,
      olderFailure: () => null,
    );
    final last = state.entries.lastOrNull;
    if (last is! AssistantPendingEntry) {
      _poller?.stop();
    } else if (_polling != last.id || !(_poller?.isRunning ?? false)) {
      _poll(last.id!, state.entries.whereType<AssistantUserEntry>().lastOrNull?.text ?? '');
    }
  }

  static String? _greetingOf(AssistantHistory page) => page.greeting.trim().isEmpty ? null : page.greeting;

  /// Đổi tin máy chủ thành dòng trên màn (TASK-208 §6 quy tắc 4, 5). Chỉ tin cuối của trang [newest] còn chờ được.
  List<AssistantChatEntry> _entriesOf(List<AssistantMessage> messages, {required bool newest}) {
    final entries = <AssistantChatEntry>[];
    var question = '';
    for (final message in messages) {
      switch (message) {
        case AssistantQuestion(:final id, :final text):
          question = text;
          entries.add(AssistantUserEntry(text, id: id));
        case AssistantReply(:final id):
          final known = _answered[id];
          if (known != null) {
            entries.add(known);
          } else if (message.status == AssistantReplyStatus.pending && newest && identical(message, messages.last)) {
            entries.add(AssistantPendingEntry(id: id));
          } else {
            // Câu màn đang chờ mà về qua đây thì là tin mới (TASK-208 §6 quy tắc 12).
            entries.add(_entryOf(message, question, fromHistory: message.id != _polling));
          }
      }
    }
    return entries;
  }

  /// Tải trang tin cũ hơn. Lần trước hỏng thì chỉ [retry] ("Thử lại") mới gọi lại.
  Future<void> loadOlder({bool retry = false}) async {
    if (!state.hasMore || state.isLoadingOlder || (state.olderFailure != null && !retry)) return;
    state = state.copyWith(isLoadingOlder: true, olderFailure: () => null);
    final epoch = _epoch;
    final before = _oldestId;
    final result = await _fetchHistory(before: before);
    if (!ref.mounted || epoch != _epoch) return;
    switch (result) {
      case Ok(value: final page):
        final shown = {for (final e in state.entries) ?e.id};
        _oldestId = page.oldestId ?? before;
        state = state.copyWith(
          entries: [
            for (final e in _entriesOf(page.messages, newest: false))
              if (!shown.contains(e.id)) e,
            ...state.entries,
          ],
          greeting: () => _greetingOf(page),
          // Trang rỗng, hoặc không lùi thêm được, là hết.
          hasMore: page.hasMore && page.oldestId != null && page.oldestId != before,
          isLoadingOlder: false,
        );
      case Err(failure: ApiFailure(code: _messageNotFound) && final failure) when !_restarted:
        await _reread();
        if (!ref.mounted) return;
        if (epoch != _epoch) {
          _restarted = true;
        } else {
          // Chưa thay được trang: luôn để lại lỗi, không thì màn còn ở gần đầu sẽ tự gọi lại mãi.
          state = state.copyWith(isLoadingOlder: false, olderFailure: () => failure);
        }
      case Err(:final failure):
        state = state.copyWith(isLoadingOlder: false, olderFailure: () => failure);
    }
  }

  /// Đọc lại trang mới nhất. Lỗi thì giữ nguyên màn. Đang gửi dở thì bỏ trang này: trang có thể đã gồm
  /// câu đang gửi, ghép vào sẽ thành hai lần.
  Future<void> _reread() async {
    final turn = ++_rereads;
    final before = {for (final e in state.entries) ?e.id};
    final result = await _fetchHistory();
    if (!ref.mounted || turn != _rereads || state.isSending) return;
    if (result case Ok(value: final page)) {
      final inPage = {for (final m in page.messages) m.id};
      // Dòng mới đứng trước dòng đã có là tin cũ hơn vừa tải, không phải tin vừa gửi.
      final sentSince = [
        for (final e in before.isEmpty ? state.entries : state.entries.skipWhile((e) => !before.contains(e.id)))
          if (e.id != null && !before.contains(e.id) && !inPage.contains(e.id)) e,
      ];
      // Mỗi cuộc chỉ một câu được chờ (contract §2.1): đã gửi được câu mới thì câu còn chờ ở trang này đã xong, trang
      // đã cũ. Ghép vào là ba chấm kẹt giữa cuộc (BUG-057).
      if (sentSince.isNotEmpty && _endsPending(page)) return _reread();
      _showNewest(page, sentSince: sentSince);
    }
  }

  bool _endsPending(AssistantHistory page) => switch (page.messages.lastOrNull) {
    AssistantReply(:final id, status: AssistantReplyStatus.pending) => !_answered.containsKey(id),
    _ => false,
  };

  /// Gửi một câu gõ tay hoặc gợi ý. Câu rỗng, đang chờ, đang hết lượt thì bỏ qua. [key] khi câu này có thể đã gửi từ
  /// lần mở màn trước (BUG-049).
  Future<AssistantSendOutcome> send(String text, {String? key}) async {
    final question = text.trim();
    if (question.isEmpty || !state.canSend) return AssistantSendOutcome.ignored;
    return _post(question, key ?? generateUuidV7(), fromInput: true);
  }

  /// "Thử lại" trên thanh báo sau lỗi mạng hoặc 5xx: **cùng key** (NFR-13).
  Future<AssistantSendOutcome> retrySend() async {
    final attempt = _attempt;
    if (attempt == null || !state.canSend) return AssistantSendOutcome.ignored;
    return _post(attempt.text, attempt.key, fromInput: attempt.fromInput);
  }

  /// "Thử lại" trên bong bóng lỗi: gửi lại đúng câu đó, **key mới** vì máy chủ đã nhận câu cũ và hoàn lượt.
  Future<AssistantSendOutcome> retryReply() async {
    final last = state.entries.isEmpty ? null : state.entries.last;
    if (last is! AssistantFailedEntry || last.question.isEmpty || !state.canSend) return AssistantSendOutcome.ignored;
    return _post(last.question, generateUuidV7(), fromInput: false);
  }

  Future<AssistantSendOutcome> _post(String text, String key, {required bool fromInput, bool renewed = false}) async {
    _attempt = (text: text, key: key, fromInput: fromInput);
    state = state.copyWith(isSending: true, notice: () => null);
    final conversationId = _conversationId;
    final result = await ref
        .read(assistantRepositoryProvider)
        .send(
          conversationId: conversationId,
          tripId: conversationId == null ? tripId : null,
          text: text,
          idempotencyKey: key,
        );
    if (!ref.mounted) return AssistantSendOutcome.ignored;

    switch (result) {
      case Ok(:final value):
        _attempt = null;
        _conversationId = value.conversationId;
        final entries = [...state.entries];
        if (fromInput) {
          entries.add(AssistantUserEntry(text, id: value.userMessageId));
        } else if (entries.isNotEmpty && entries.last is AssistantFailedEntry) {
          // "Thử lại" trên bong bóng lỗi: thay bong bóng đó, không nhân đôi câu hỏi.
          entries.removeLast();
        }
        entries.add(AssistantPendingEntry(id: value.replyId));
        state = state.copyWith(entries: entries, isSending: false);
        _poll(value.replyId, text);
        return AssistantSendOutcome.sent;
      case Err(failure: ApiFailure(code: _conversationNotFound)) when conversationId != null && !renewed:
        // Cuộc hết phiên sau 2 giờ: mở cuộc mới một lần, key mới, giữ tin cũ trên màn (§6.3).
        _conversationId = null;
        return _post(text, generateUuidV7(), fromInput: fromInput, renewed: true);
      case Err(failure: ApiFailure(code: _conversationNotFound)):
        _fail(const ServerFailure(), retryable: false);
        return AssistantSendOutcome.failed;
      case Err(failure: final ApiFailure failure) when failure.code == _quotaExceeded:
        _attempt = null;
        _lock(failure);
        return AssistantSendOutcome.failed;
      case Err(:final failure):
        final retryable = switch (failure) {
          OfflineFailure() || NetworkFailure() || ServerFailure() || UnauthenticatedFailure() => true,
          // Lần gửi trước cùng key còn đang chạy, chưa phải bị từ chối.
          ApiFailure(:final code) => code == _sendInProgress,
        };
        _fail(failure, retryable: retryable);
        // Máy khác vừa hỏi, hoặc lần gửi trước đã vào mà chưa nhận `202`: đọc lại để thấy câu đang dở (TASK-208 §6
        // quy tắc 7).
        if (tripId != null && failure is ApiFailure && failure.code == _replyPending) unawaited(_reread());
        return AssistantSendOutcome.failed;
    }
  }

  void _fail(Failure failure, {required bool retryable}) {
    if (!retryable) _attempt = null;
    state = state.copyWith(isSending: false, notice: () => AssistantNotice(failure, retryable: retryable));
  }

  /// Khoá tới 0:00 giờ Việt Nam kế tiếp (§11 A3); qua mốc thì ô nhập hiện lại. [failure] giữ câu của máy chủ.
  void _lock(Failure failure) {
    final clock = ref.read(assistantClockProvider);
    final until = nextVietnamMidnight(clock.now());
    _unlock?.cancel();
    _unlock = clock.createTimer(until.difference(clock.now()), () {
      if (ref.mounted) state = state.copyWith(lockedUntil: () => null, notice: () => null);
    });
    state = state.copyWith(
      isSending: false,
      lockedUntil: () => until,
      notice: () => AssistantNotice(failure, retryable: false),
    );
  }

  void _poll(String replyId, String question) {
    _poller?.stop();
    _polling = replyId;
    final clock = ref.read(assistantClockProvider);
    final repository = ref.read(assistantRepositoryProvider);
    _poller = JobPoller<AssistantReply>(
      poll: () => repository.fetchReply(replyId),
      isTerminal: (reply) => reply.status != AssistantReplyStatus.pending,
      stopOn: (failure) => failure is ApiFailure && failure.code == _messageNotFound,
      onResult: (result) => _onReply(result, replyId, question),
      onTimeout: () => _settle(AssistantFailedEntry(question, id: replyId)),
      interval: assistantPollInterval,
      deadline: assistantReplyDeadline,
      createTimer: clock.createTimer,
      now: clock.now,
    )..start();
  }

  void _onReply(Result<AssistantReply> result, String replyId, String question) {
    switch (result) {
      case Ok(value: AssistantReply(status: AssistantReplyStatus.pending)):
        return;
      case Ok(:final value):
        _settle(_entryOf(value, question));
      case Err(failure: ApiFailure(code: _messageNotFound)):
        _settle(AssistantFailedEntry(question, id: replyId));
      // Mất mạng, 5xx khi hỏi: vẫn ba chấm, hỏi tiếp tới hết giờ (§4).
      case Err():
        return;
    }
  }

  /// Dòng trên màn của một câu trả lời đã xong, ghi vào [_answered] nếu có gì để hiện.
  AssistantChatEntry _entryOf(AssistantReply reply, String question, {bool fromHistory = false}) {
    final text = reply.text?.trim() ?? '';
    final proposal = _proposalOf(reply);
    final plannedTrip = _plannedTripOf(reply);
    final AssistantChatEntry entry;
    switch (reply.status) {
      case AssistantReplyStatus.completed
          when text.isNotEmpty || reply.placeSuggestions.isNotEmpty || proposal != null || plannedTrip != null:
        entry = AssistantAnswerEntry(
          id: reply.id,
          text: text.isEmpty ? null : reply.text,
          places: reply.placeSuggestions,
          card: proposal == null ? null : AssistantProposalCard(proposal, fromHistory: fromHistory),
          isPlanningTrip: tripId == null && reply.isPlanningTrip,
          plannedTrip: plannedTrip,
          partialTrip: tripId == null ? reply.partialTrip : null,
        );
      case AssistantReplyStatus.unsupported when text.isNotEmpty:
        entry = AssistantUnsupportedEntry(reply.text!, id: reply.id);
      // `failed`, hoặc trả lời rỗng: không hiện bong bóng trống (§6.8).
      case _:
        return AssistantFailedEntry(question, id: reply.id);
    }
    return _answered[reply.id] = entry;
  }

  /// Đề xuất chỉ có nghĩa ở cuộc theo chuyến (contract §3.1).
  ChangeProposal? _proposalOf(AssistantReply reply) => tripId == null ? null : reply.proposal;

  /// Thông tin chuyến chỉ có nghĩa ở cuộc hỏi chung (TASK-210 §6 luật 2).
  PlannedTrip? _plannedTripOf(AssistantReply reply) => tripId == null ? reply.plannedTrip : null;

  /// "Đồng ý" trên thẻ của [proposal] (TASK-122 FR-T122-4). Thẻ không còn mở, hoặc đề xuất đã quá giờ, thì `null`:
  /// không gửi gì. Kết quả để màn báo; thẻ đổi theo §4.
  Future<ProposalApplyResult?> applyProposal(ChangeProposal proposal, ProposalApplier applier) async {
    final card = _cardOf(proposal);
    if (card == null || card.status != ProposalCardStatus.open || proposal.isExpired) return null;
    _setCard(card.withStatus(ProposalCardStatus.applying));
    final result = await applier.apply(proposal);
    if (!ref.mounted) return result;
    _setCard(switch (result) {
      ProposalApplied(:final firstChangedDate) => card.withStatus(
        ProposalCardStatus.applied,
        firstChangedDate: firstChangedDate,
      ),
      ProposalExpired() || ProposalConflict() => card.withStatus(ProposalCardStatus.kept),
      ProposalBusy() || ProposalFailed() => card,
    });
    return result;
  }

  /// "Hoàn tác" sau Đồng ý (TASK-124 FR-T124-5). Thẻ không ở "Đã đổi lịch trình" thì `null`, không gửi gì. Trong
  /// lúc chờ thẻ giữ nguyên; xong thì thẻ thành "Lịch trình giữ nguyên", kết quả khác giữ "Đã đổi lịch trình".
  Future<ProposalUndoResult?> undoProposal(
    ChangeProposal proposal,
    AppliedProposalHandle handle,
    ProposalApplier applier,
  ) async {
    final card = _cardOf(proposal);
    if (card == null || card.status != ProposalCardStatus.applied) return null;
    final result = await applier.undo(handle);
    if (ref.mounted && result is ProposalUndone) _setCard(card.withStatus(ProposalCardStatus.kept));
    return result;
  }

  /// "Giữ nguyên": không gọi mạng (FR-T122-5).
  void keepProposal(ChangeProposal proposal) {
    final card = _cardOf(proposal);
    if (card == null || card.status != ProposalCardStatus.open) return;
    _setCard(card.withStatus(ProposalCardStatus.kept));
  }

  AssistantProposalCard? _cardOf(ChangeProposal proposal) => _answered.values
      .whereType<AssistantAnswerEntry>()
      .map((e) => e.card)
      .where((c) => c != null && identical(c.proposal, proposal))
      .firstOrNull;

  /// Thay thẻ cùng đề xuất với [card], kể cả thẻ không còn trên màn sau một lần đọc lại.
  void _setCard(AssistantProposalCard card) {
    AssistantChatEntry swap(AssistantChatEntry e) =>
        e is AssistantAnswerEntry && identical(e.card?.proposal, card.proposal)
        ? AssistantAnswerEntry(id: e.id, text: e.text, places: e.places, card: card)
        : e;
    _answered.updateAll((_, e) => swap(e));
    state = state.copyWith(entries: [for (final e in state.entries) swap(e)]);
  }

  /// Thay ba chấm của câu trả lời đang hỏi bằng [entry].
  void _settle(AssistantChatEntry entry) {
    if (!ref.mounted) return;
    final entries = [...state.entries];
    if (entries.isEmpty || entries.last is! AssistantPendingEntry) return;
    entries[entries.length - 1] = entry;
    state = state.copyWith(entries: entries);
  }
}
