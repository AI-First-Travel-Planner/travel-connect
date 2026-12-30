import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/jobs/job_poller.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/assistant_proposal/domain/change_proposal.dart';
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

/// 0:00 giờ Việt Nam (UTC+7, không đổi giờ) kế tiếp, theo giờ UTC: mốc `resetsAt` của contract §3.5.
DateTime nextVietnamMidnight(DateTime now) {
  const offset = Duration(hours: 7);
  final vn = now.toUtc().add(offset);
  return DateTime.utc(vn.year, vn.month, vn.day + 1).subtract(offset);
}

/// Một dòng trong vùng tin.
sealed class AssistantChatEntry {
  const AssistantChatEntry();
}

/// Câu của người dùng, bên phải.
final class AssistantUserEntry extends AssistantChatEntry {
  const AssistantUserEntry(this.text);

  final String text;
}

/// La Cà đang nghĩ (ba chấm).
final class AssistantPendingEntry extends AssistantChatEntry {
  const AssistantPendingEntry();
}

/// Trả lời `completed`. [text] `null` khi chỉ có thẻ nơi đi, thẻ đề xuất hoặc thông tin chuyến.
final class AssistantAnswerEntry extends AssistantChatEntry {
  const AssistantAnswerEntry({
    this.text,
    this.places = const [],
    this.card,
    this.isPlanningTrip = false,
    this.plannedTrip,
  });

  final String? text;
  final List<AssistantPlaceSuggestion> places;

  /// Thẻ đề xuất sửa lịch (TASK-122), chỉ ở cuộc theo chuyến.
  final AssistantProposalCard? card;

  /// Câu nói chuyện lên lịch, và thông tin chuyến khi đã đủ (TASK-210), chỉ ở cuộc hỏi chung.
  final bool isPlanningTrip;
  final PlannedTrip? plannedTrip;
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
  const AssistantProposalCard(this.proposal, {this.status = ProposalCardStatus.open, this.firstChangedDate});

  final ChangeProposal proposal;
  final ProposalCardStatus status;

  /// Ngày "Xem lịch trình" mở ở RD-63, khi [status] là [ProposalCardStatus.applied].
  final DateTime? firstChangedDate;
}

/// Trả lời `unsupported`: câu máy chủ gửi, lịch giữ nguyên (contract §3.3). Màn hiện kèm gợi ý của cuộc mới.
final class AssistantUnsupportedEntry extends AssistantChatEntry {
  const AssistantUnsupportedEntry(this.text);

  final String text;
}

/// La Cà chưa trả lời được ([question] để "Thử lại" gửi lại đúng câu đó).
final class AssistantFailedEntry extends AssistantChatEntry {
  const AssistantFailedEntry(this.question);

  final String question;
}

/// Thanh báo sau một lần gửi không được. [retryable]: "Thử lại" gửi lại cùng `Idempotency-Key`.
class AssistantNotice {
  const AssistantNotice(this.failure, {required this.retryable});

  final Failure failure;
  final bool retryable;
}

class AssistantChatState {
  const AssistantChatState({this.entries = const [], this.isSending = false, this.notice, this.lockedUntil});

  final List<AssistantChatEntry> entries;

  /// Đang gửi `POST`, chưa có `202`.
  final bool isSending;
  final AssistantNotice? notice;

  /// Hết lượt (`429`): khoá ô nhập tới mốc này (FR-T121-5).
  final DateTime? lockedUntil;

  bool get isWaiting => entries.isNotEmpty && entries.last is AssistantPendingEntry;
  bool get canSend => !isSending && !isWaiting && lockedUntil == null;

  AssistantChatState copyWith({
    List<AssistantChatEntry>? entries,
    bool? isSending,
    AssistantNotice? Function()? notice,
    DateTime? Function()? lockedUntil,
  }) => AssistantChatState(
    entries: entries ?? this.entries,
    isSending: isSending ?? this.isSending,
    notice: notice == null ? this.notice : notice(),
    lockedUntil: lockedUntil == null ? this.lockedUntil : lockedUntil(),
  );
}

enum AssistantSendOutcome { sent, failed, ignored }

/// Một cuộc trò chuyện theo [AssistantChatController.tripId] (`null` là hỏi chung). `autoDispose`: rời màn là bỏ cả
/// cuộc (contract §3.2).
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
  Timer? _unlock;

  /// Câu của lần "Thử lại" đang treo, nếu có: màn xoá ô nhập khi câu đó gửi được.
  String? get retryText => _attempt?.fromInput == true ? _attempt!.text : null;

  @override
  AssistantChatState build() {
    ref.onDispose(() {
      _poller?.stop();
      _unlock?.cancel();
    });
    return const AssistantChatState();
  }

  /// Gửi một câu gõ tay hoặc gợi ý. Câu rỗng, đang chờ, đang hết lượt thì bỏ qua.
  Future<AssistantSendOutcome> send(String text) async {
    final question = text.trim();
    if (question.isEmpty || !state.canSend) return AssistantSendOutcome.ignored;
    return _post(question, generateUuidV7(), fromInput: true);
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
    if (last is! AssistantFailedEntry || !state.canSend) return AssistantSendOutcome.ignored;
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
          entries.add(AssistantUserEntry(text));
        } else if (entries.isNotEmpty && entries.last is AssistantFailedEntry) {
          // "Thử lại" trên bong bóng lỗi: thay bong bóng đó, không nhân đôi câu hỏi.
          entries.removeLast();
        }
        entries.add(const AssistantPendingEntry());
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
          ApiFailure() => false,
        };
        _fail(failure, retryable: retryable);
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
    final clock = ref.read(assistantClockProvider);
    final repository = ref.read(assistantRepositoryProvider);
    _poller = JobPoller<AssistantReply>(
      poll: () => repository.fetchReply(replyId),
      isTerminal: (reply) => reply.status != AssistantReplyStatus.pending,
      stopOn: (failure) => failure is ApiFailure && failure.code == _messageNotFound,
      onResult: (result) => _onReply(result, question),
      onTimeout: () => _settle(AssistantFailedEntry(question)),
      interval: assistantPollInterval,
      deadline: assistantReplyDeadline,
      createTimer: clock.createTimer,
      now: clock.now,
    )..start();
  }

  void _onReply(Result<AssistantReply> result, String question) {
    switch (result) {
      case Ok(:final value):
        final text = value.text?.trim() ?? '';
        switch (value.status) {
          case AssistantReplyStatus.pending:
            return;
          case AssistantReplyStatus.completed
              when text.isNotEmpty ||
                  value.placeSuggestions.isNotEmpty ||
                  _proposalOf(value) != null ||
                  _plannedTripOf(value) != null:
            final proposal = _proposalOf(value);
            _settle(
              AssistantAnswerEntry(
                text: text.isEmpty ? null : value.text,
                places: value.placeSuggestions,
                card: proposal == null ? null : AssistantProposalCard(proposal),
                isPlanningTrip: tripId == null && value.isPlanningTrip,
                plannedTrip: _plannedTripOf(value),
              ),
            );
          case AssistantReplyStatus.unsupported when text.isNotEmpty:
            _settle(AssistantUnsupportedEntry(value.text!));
          // `failed`, hoặc trả lời rỗng: không hiện bong bóng trống (§6.8).
          case _:
            _settle(AssistantFailedEntry(question));
        }
      case Err(failure: ApiFailure(code: _messageNotFound)):
        _settle(AssistantFailedEntry(question));
      // Mất mạng, 5xx khi hỏi: vẫn ba chấm, hỏi tiếp tới hết giờ (§4).
      case Err():
        return;
    }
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
    _setCard(AssistantProposalCard(proposal, status: ProposalCardStatus.applying));
    final result = await applier.apply(proposal);
    if (!ref.mounted) return result;
    _setCard(switch (result) {
      ProposalApplied(:final firstChangedDate) => AssistantProposalCard(
        proposal,
        status: ProposalCardStatus.applied,
        firstChangedDate: firstChangedDate,
      ),
      ProposalExpired() || ProposalConflict() => AssistantProposalCard(proposal, status: ProposalCardStatus.kept),
      ProposalBusy() || ProposalFailed() => AssistantProposalCard(proposal),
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
    if (_cardOf(proposal)?.status != ProposalCardStatus.applied) return null;
    final result = await applier.undo(handle);
    if (ref.mounted && result is ProposalUndone) {
      _setCard(AssistantProposalCard(proposal, status: ProposalCardStatus.kept));
    }
    return result;
  }

  /// "Giữ nguyên": không gọi mạng (FR-T122-5).
  void keepProposal(ChangeProposal proposal) {
    if (_cardOf(proposal)?.status != ProposalCardStatus.open) return;
    _setCard(AssistantProposalCard(proposal, status: ProposalCardStatus.kept));
  }

  AssistantProposalCard? _cardOf(ChangeProposal proposal) => state.entries
      .whereType<AssistantAnswerEntry>()
      .map((e) => e.card)
      .where((c) => c != null && identical(c.proposal, proposal))
      .firstOrNull;

  /// Thay thẻ cùng đề xuất với [card].
  void _setCard(AssistantProposalCard card) {
    state = state.copyWith(
      entries: [
        for (final e in state.entries)
          if (e is AssistantAnswerEntry && identical(e.card?.proposal, card.proposal))
            AssistantAnswerEntry(text: e.text, places: e.places, card: card)
          else
            e,
      ],
    );
  }

  /// Thay ba chấm bằng [entry].
  void _settle(AssistantChatEntry entry) {
    if (!ref.mounted) return;
    final entries = [...state.entries];
    if (entries.isEmpty || entries.last is! AssistantPendingEntry) return;
    entries[entries.length - 1] = entry;
    state = state.copyWith(entries: entries);
  }
}
