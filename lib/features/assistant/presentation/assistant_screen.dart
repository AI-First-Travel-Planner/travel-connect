import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/assistant_proposal/domain/change_proposal.dart';
import '../../../core/shared/assistant_proposal/domain/planned_trip.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../domain/assistant.dart';
import '../state/assistant_chat_controller.dart';
import 'assistant_message_view.dart';

/// RD-28 Trợ lý La Cà (F-37): hỏi đáp (TASK-121, khung RD-28, 28b, 28d, 28g, 28k) và thẻ đề xuất sửa lịch (TASK-122,
/// RD-28e, 28f). [tripId] `null` là hỏi chung; có thì cuộc gắn với chuyến đó. Không có tấm "Trợ lý La Cà", danh sách
/// cuộc, gửi ảnh, số lượt (TASK-121 §1 Ngoài phạm vi). Đóng bằng "Xem lịch trình" thì trả ngày có thay đổi đầu tiên.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({
    super.key,
    this.tripId,
    this.destinationName,
    this.applier,
    this.firstMessage,
    this.onFirstMessageSent,
  });

  final String? tripId;

  /// Tên điểm đến cho tiêu đề cuộc theo chuyến.
  final String? destinationName;

  /// Cổng áp đề xuất vào lịch, RD-63 truyền khi mở cuộc theo chuyến. `null` thì không hiện thẻ đề xuất.
  final ProposalApplier? applier;

  /// Câu gửi ngay khi mở màn, từ ô kể ở Trang chủ. Gửi không được thì câu nằm lại trong ô nhập.
  final String? firstMessage;

  /// Gọi khi máy chủ đã nhận câu trong ô nhập.
  final VoidCallback? onFirstMessageSent;

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  /// Câu người dùng vừa gửi: cuộn lên đầu vùng tin để thấy trọn câu trả lời (FR-T121-3).
  final _latestQuestion = GlobalKey();

  /// Thông tin chuyến vừa đủ, chưa tự mở RD-31 vì đang bị che (TASK-210 §6 luật 4).
  PlannedTrip? _pendingPlan;

  bool get _forTrip => widget.tripId != null;

  AssistantChatController get _controller => ref.read(assistantChatControllerProvider(widget.tripId).notifier);

  @override
  void initState() {
    super.initState();
    final first = widget.firstMessage;
    if (first != null) {
      _input.text = first;
      // Gửi đổi trạng thái provider nên đợi dựng xong khung hình đầu.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sendInput();
      });
    }
    _input.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Đang dựng thì chưa được mở màn khác.
    if (_isOnTop && _pendingPlan != null) WidgetsBinding.instance.addPostFrameCallback((_) => _openPendingPlan());
  }

  /// Không có màn hoặc tấm nào nằm trên, và màn này không đang đóng. Đọc lúc cần: màn đang đóng không được dựng lại.
  bool get _isOnTop => ModalRoute.isCurrentOf(context) ?? true;

  void _openPendingPlan() {
    final plan = _pendingPlan;
    if (plan == null || !mounted || !_isOnTop) return;
    _pendingPlan = null;
    FocusManager.instance.primaryFocus?.unfocus();
    _openPlan(plan);
  }

  void _openPlan(PlannedTrip plan) => ref.read(communityNavigatorProvider).openPlannedTrip(context, plan);

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  List<AssistantSuggestion> _suggestions(AppLocalizations l10n) => _forTrip
      ? [
          (icon: AppIcons.clock, label: l10n.assistantSuggestLaterStart),
          (icon: AppIcons.forkKnife, label: l10n.assistantSuggestChangeDining),
          (icon: AppIcons.coffee, label: l10n.assistantSuggestLighterDay),
        ]
      : [
          (icon: AppIcons.mapTrifold, label: l10n.assistantSuggestWeekend),
          (icon: AppIcons.umbrella, label: l10n.assistantSuggestBeach),
        ];

  Future<void> _sendInput() async {
    final text = _input.text.trim();
    if (await _controller.send(text) == AssistantSendOutcome.sent && mounted && _input.text.trim() == text) {
      _input.clear();
      widget.onFirstMessageSent?.call();
    }
  }

  void _sendSuggestion(String text) => _controller.send(text);

  Future<void> _retrySend() async {
    final text = _controller.retryText;
    if (await _controller.retrySend() == AssistantSendOutcome.sent && mounted && _input.text.trim() == text) {
      _input.clear();
      widget.onFirstMessageSent?.call();
    }
  }

  void _openPlace(AssistantPlaceSuggestion place) =>
      ref.read(communityNavigatorProvider).openPlace(context, placeId: place.placeId, name: place.name);

  /// "Đồng ý": báo kết quả bằng snackbar (TASK-122 §4, §7). Thẻ không còn mở thì controller không gửi gì.
  Future<void> _apply(ChangeProposal proposal) async {
    final applier = widget.applier;
    if (applier == null) return;
    final result = await _controller.applyProposal(proposal, applier);
    if (result == null || !mounted) return;
    final l10n = context.l10n;
    switch (result) {
      case ProposalApplied(:final handle):
        _snackWithUndo(l10n.assistantProposalApplied, proposal, handle, applier);
      case ProposalBusy():
        _snack(l10n.assistantProposalBusy);
      case ProposalConflict():
        _snack(l10n.assistantProposalConflict);
      case ProposalExpired():
        _snack(l10n.assistantProposalExpired);
      case ProposalFailed(:final failure):
        _snack(_message(failure, l10n));
    }
  }

  /// Snackbar [text], kèm "Hoàn tác" nếu [handle] còn hạn; tự đóng đúng lúc hết hạn (TASK-124 FR-T124-5).
  void _snackWithUndo(String text, ChangeProposal proposal, AppliedProposalHandle handle, ProposalApplier applier) {
    final until = handle.undoUntil;
    final left = until?.difference(ref.read(proposalClockProvider)());
    if (left == null || left <= Duration.zero) return _snack(text);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: left,
          // Mặc định Flutter giữ snackbar có nút tới khi chạm; Hoàn tác phải tự tắt khi hết hạn.
          persist: false,
          action: SnackBarAction(
            label: context.l10n.assistantProposalUndo,
            onPressed: () => _undo(proposal, handle, applier),
          ),
        ),
      );
  }

  /// "Hoàn tác": snackbar đã đóng khi bấm; trong lúc chờ không hiện gì thêm (FR-T124-5).
  Future<void> _undo(ChangeProposal proposal, AppliedProposalHandle handle, ProposalApplier applier) async {
    final result = await _controller.undoProposal(proposal, handle, applier);
    if (result == null || !mounted) return;
    final l10n = context.l10n;
    switch (result) {
      case ProposalUndone():
        _snack(l10n.assistantProposalUndone);
      case ProposalUndoConflict():
        _snack(l10n.assistantProposalUndoConflict);
      case ProposalUndoRejected(:final failure):
        _snack(_message(failure, l10n));
      case ProposalUndoExpired():
        break;
      case ProposalUndoBusy():
        _snackWithUndo(l10n.assistantProposalBusy, proposal, handle, applier);
      case ProposalUndoFailed(:final failure):
        _snackWithUndo(_message(failure, l10n), proposal, handle, applier);
    }
  }

  void _keep(ChangeProposal proposal) => _controller.keepProposal(proposal);

  /// "Xem lịch trình": về RD-63, mang theo ngày có thay đổi đầu tiên (FR-T122-6).
  void _viewItinerary(DateTime? firstChangedDate) => Navigator.of(context).pop(firstChangedDate);

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  String _message(Failure failure, AppLocalizations l10n) => switch (failure) {
    OfflineFailure() => l10n.stateOfflineMessage,
    ApiFailure() => failure.displayMessage ?? l10n.stateErrorMessage,
    _ => l10n.stateErrorMessage,
  };

  void _onState(AssistantChatState? previous, AssistantChatState next) {
    final notice = next.notice;
    // Hết lượt hiện ở chỗ ô nhập, không bằng thanh báo.
    if (notice != null && !identical(notice, previous?.notice) && next.lockedUntil == null) {
      final l10n = context.l10n;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(_message(notice.failure, l10n)),
            action: notice.retryable ? SnackBarAction(label: l10n.stateRetry, onPressed: _retrySend) : null,
          ),
        );
    }
    // Câu vừa về đã đủ thông tin chuyến: mở RD-31, một lần cho câu đó (TASK-210 FR-T210-2).
    if ((previous?.isWaiting ?? false) && !next.isWaiting) {
      if (next.entries.last case AssistantAnswerEntry(plannedTrip: final plan?)) {
        _pendingPlan = plan;
        _openPendingPlan();
      }
    }
    final asked = next.entries.whereType<AssistantUserEntry>().length;
    if (asked > (previous?.entries.whereType<AssistantUserEntry>().length ?? 0)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _latestQuestion.currentContext;
        if (target != null && target.mounted) {
          Scrollable.ensureVisible(target, duration: AppMotion.base, curve: AppMotion.easeStandard);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = assistantChatControllerProvider(widget.tripId);
    ref.listen(provider, _onState);
    final state = ref.watch(provider);
    final suggestions = _suggestions(l10n);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(title: l10n.assistantName),
            Expanded(
              child: state.entries.isEmpty
                  ? _NewConversation(
                      forTrip: _forTrip,
                      title: _forTrip
                          ? l10n.assistantTripGreeting(widget.destinationName ?? l10n.notDetermined)
                          : l10n.assistantGreeting,
                      suggestions: suggestions,
                      onTap: state.canSend ? _sendSuggestion : null,
                    )
                  : _Messages(
                      scroll: _scroll,
                      latestQuestion: _latestQuestion,
                      state: state,
                      forTrip: _forTrip,
                      suggestions: suggestions,
                      onSuggestion: _sendSuggestion,
                      onRetry: _controller.retryReply,
                      onOpenPlace: _openPlace,
                      onApply: widget.applier == null ? null : _apply,
                      onKeep: widget.applier == null ? null : _keep,
                      onViewItinerary: widget.applier == null ? null : _viewItinerary,
                      onReviewTrip: _openPlan,
                    ),
            ),
            if (state.lockedUntil != null)
              _QuotaPanel(message: _message(state.notice?.failure ?? const ServerFailure(), l10n))
            else
              _Composer(
                controller: _input,
                hint: _forTrip ? l10n.assistantInputHintTrip : l10n.assistantInputHint,
                canSend: state.canSend && _input.text.trim().isNotEmpty,
                onSend: _sendInput,
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s4, AppSpace.s2),
      child: Row(
        children: [
          IconButton(
            tooltip: L10n.back,
            icon: Icon(AppIcons.arrowLeft, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: AppSpace.s1),
          // Khối giữa không bấm được: tấm "Trợ lý La Cà" ngoài phạm vi (§4).
          ExcludeSemantics(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppColors.primaryContainer, shape: BoxShape.circle),
              clipBehavior: Clip.antiAlias,
              child: Image.asset('assets/mascot/la_ca_dau.png', fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewConversation extends StatelessWidget {
  const _NewConversation({required this.forTrip, required this.title, required this.suggestions, required this.onTap});

  final bool forTrip;
  final String title;
  final List<AssistantSuggestion> suggestions;
  final void Function(String text)? onTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s5, AppSize.layoutGutter, AppSpace.s5),
      children: [
        ExcludeSemantics(
          child: MascotBob(
            child: Image.asset(forTrip ? 'assets/mascot/la_ca_bando.png' : 'assets/mascot/la_ca_vali.png', height: 180),
          ),
        ),
        const SizedBox(height: AppSpace.s5),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTypography.headlineSm.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSpace.s5),
        for (final s in suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s3),
            child: AssistantSuggestionTile(
              suggestion: s,
              onTap: onTap == null ? null : () => onTap!(s.label),
            ),
          ),
      ],
    );
  }
}

class _Messages extends StatelessWidget {
  const _Messages({
    required this.scroll,
    required this.latestQuestion,
    required this.state,
    required this.forTrip,
    required this.suggestions,
    required this.onSuggestion,
    required this.onRetry,
    required this.onOpenPlace,
    required this.onApply,
    required this.onKeep,
    required this.onViewItinerary,
    required this.onReviewTrip,
  });

  final ScrollController scroll;
  final GlobalKey latestQuestion;
  final AssistantChatState state;
  final bool forTrip;
  final List<AssistantSuggestion> suggestions;
  final void Function(String text) onSuggestion;
  final VoidCallback onRetry;
  final void Function(AssistantPlaceSuggestion place) onOpenPlace;
  final void Function(ChangeProposal proposal)? onApply;
  final void Function(ChangeProposal proposal)? onKeep;
  final void Function(DateTime? firstChangedDate)? onViewItinerary;
  final void Function(PlannedTrip plan) onReviewTrip;

  @override
  Widget build(BuildContext context) {
    final entries = state.entries;
    final lastQuestion = entries.lastIndexWhere((e) => e is AssistantUserEntry);
    // Nút mở lại chỉ ở câu lên lịch mới nhất: La Cà đang gom lại thì thông tin cũ không còn đúng (TASK-210 §4).
    final lastPlanning = entries.lastIndexWhere((e) => e is AssistantAnswerEntry && e.isPlanningTrip);
    final plan = lastPlanning < 0 ? null : (entries[lastPlanning] as AssistantAnswerEntry).plannedTrip;
    return SingleChildScrollView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s3, AppSize.layoutGutter, AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, entry) in entries.indexed)
            Padding(
              key: i == lastQuestion ? latestQuestion : null,
              padding: const EdgeInsets.only(bottom: AppSpace.s3),
              child: AssistantMessageView(
                entry: entry,
                isLast: i == entries.length - 1,
                enabled: state.canSend,
                forTrip: forTrip,
                suggestions: suggestions,
                onSuggestion: onSuggestion,
                onRetry: onRetry,
                onOpenPlace: onOpenPlace,
                onApply: onApply,
                onKeep: onKeep,
                onViewItinerary: onViewItinerary,
                onReviewTrip: i == lastPlanning && plan != null ? () => onReviewTrip(plan) : null,
              ),
            ),
        ],
      ),
    );
  }
}

/// MASTER `Composer`: ô chữ giãn tới bốn dòng, nút gửi. Không có nút ảnh (RD-28c ngoài phạm vi).
class _Composer extends StatelessWidget {
  const _Composer({required this.controller, required this.hint, required this.canSend, required this.onSend});

  final TextEditingController controller;
  final String hint;
  final bool canSend;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.only(left: AppSpace.s4, right: AppSpace.s1),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.field,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                    keyboardType: TextInputType.multiline,
                    inputFormatters: [LengthLimitingTextInputFormatter(assistantMaxLength)],
                    style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
                  child: IconButton(
                    key: const ValueKey('assistant-send'),
                    tooltip: l10n.assistantSend,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      disabledBackgroundColor: AppColors.surfaceVariant,
                      disabledForegroundColor: AppColors.textMuted,
                      minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
                    ),
                    icon: Icon(AppIcons.paperPlaneTilt),
                    onPressed: canSend ? onSend : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s1),
          Text(l10n.assistantPrivacyNote, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

/// RD-28k (trừ phần đếm lượt): La Cà ngủ thay ô nhập tới 0:00 giờ Việt Nam.
class _QuotaPanel extends StatelessWidget {
  const _QuotaPanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s3),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.s3),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            ExcludeSemantics(child: Image.asset('assets/mascot/la_ca_sleep.png', width: 56, height: 56)),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message, style: AppTypography.label.copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: AppSpace.s1),
                  Text(
                    context.l10n.assistantQuotaHint,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
