import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
import '../../../core/shared/assistant_proposal/domain/partial_trip.dart';
import '../../../core/shared/assistant_proposal/domain/planned_trip.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/assistant.dart';
import '../state/assistant_chat_controller.dart';
import 'assistant_message_view.dart';
import 'create_trip_bar.dart';

/// Còn cách đầu danh sách chừng này thì tải tin cũ hơn (TASK-208 FR-T208-2).
const double _olderDistance = 400;

/// Chỗ ở đầu danh sách khi còn tin cũ, đủ cho dòng lỗi và "Thử lại".
const double _topHeight = 96;

const _tripNotFound = 'TRIP_NOT_FOUND';

/// RD-28 Trợ lý La Cà (F-37): hỏi đáp (TASK-121, khung RD-28, 28b, 28d, 28g, 28k) và thẻ đề xuất sửa lịch (TASK-122,
/// RD-28e, 28f). [tripId] `null` là hỏi chung; có thì cuộc gắn với chuyến đó và mở lại tin cũ (TASK-208). Không có tấm "Trợ lý La Cà", danh sách
/// cuộc, gửi ảnh, số lượt (TASK-121 §1 Ngoài phạm vi). Đóng bằng "Xem lịch trình" thì trả ngày có thay đổi đầu tiên.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({
    super.key,
    this.tripId,
    this.destinationName,
    this.applier,
    this.onViewItinerary,
    this.firstMessage,
    this.firstMessageKey,
    this.onFirstMessageSent,
    this.onFirstMessageRejected,
  });

  final String? tripId;

  /// Tên điểm đến cho tiêu đề cuộc theo chuyến.
  final String? destinationName;

  /// Cổng áp đề xuất vào lịch, RD-63 truyền khi mở cuộc theo chuyến. `null` thì không hiện thẻ đề xuất.
  final ProposalApplier? applier;

  /// Việc của "Xem lịch trình" khi RD-63 không nằm dưới màn này (TASK-209); `null` thì đóng màn, trả ngày.
  final VoidCallback? onViewItinerary;

  /// Câu gửi ngay khi mở màn, từ ô kể ở Trang chủ. Gửi không được thì câu nằm lại trong ô nhập.
  final String? firstMessage;

  /// `Idempotency-Key` của [firstMessage]. Mở lại màn với cùng câu, cùng key thì máy chủ trả đúng lần gửi cũ (BUG-049).
  final String? firstMessageKey;

  /// Gọi khi máy chủ đã nhận [firstMessage].
  final VoidCallback? onFirstMessageSent;

  /// Gọi khi máy chủ từ chối [firstMessage]: gửi lại phải dùng key mới.
  final VoidCallback? onFirstMessageRejected;

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();

  /// Câu người dùng vừa gửi: cuộn lên đầu vùng tin để thấy trọn câu trả lời (FR-T121-3).
  final _latestQuestion = GlobalKey();

  /// Lấy sẵn để đóng thanh báo khi rời màn: trong `dispose` không tra `context` được.
  late ScaffoldMessengerState _messenger;

  /// Thanh báo đang có nút gọi lại màn này ("Hoàn tác", "Thử lại").
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _actionBar;

  /// Thông tin chuyến vừa đủ, chưa tự mở RD-31 vì đang bị che (TASK-210 §6 luật 4).
  PlannedTrip? _pendingPlan;

  /// [AssistantScreen.firstMessage] tới khi máy chủ nhận.
  late String? _firstMessage = widget.firstMessage;

  /// Key của [_firstMessage], bỏ khi máy chủ từ chối, hoặc khi cuộc đã có câu khác (yêu cầu không còn giống lần đầu).
  late String? _firstKey = widget.firstMessageKey;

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
    _messenger = ScaffoldMessenger.of(context);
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

  /// Đã có câu trả lời trong cuộc này. Giữ lại khi "Thử lại" bỏ câu lỗi, để thanh Tạo chuyến không biến mất rồi hiện
  /// lại (TASK-211 §4).
  bool _answered = false;

  /// Thanh Tạo chuyến, `null` khi cuộc này chưa có hoặc không cần: chưa có câu trả lời, hoặc đã có nút "Xem lại thông
  /// tin chuyến". Đang gõ thì vẫn trả thanh; nơi dựng ẩn nó đi mà giữ chỗ trống (BUG-055).
  CreateTripBar? _createTripBar(AssistantChatState state) {
    final locked = state.lockedUntil != null;
    if (_forTrip || state.readyTrip != null || !(_answered || locked)) return null;
    final trip = state.tripSoFar(unsent: locked ? _input.text : '');
    final busy = state.isSending || state.isWaiting;
    return CreateTripBar(trip: trip, onCreate: busy ? null : () => _createTrip(trip));
  }

  void _createTrip(PartialTrip trip) {
    if (!_isOnTop) return;
    FocusManager.instance.primaryFocus?.unfocus();
    ref.read(communityNavigatorProvider).openPartialTrip(context, trip);
  }

  @override
  void dispose() {
    if (_actionBar != null) {
      final messenger = _messenger;
      // Đóng sau khung hình này: đang gỡ cây widget thì thanh báo chưa đổi trạng thái được.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (messenger.mounted) messenger.clearSnackBars();
      });
    }
    _input.dispose();
    super.dispose();
  }

  void _showActionBar(SnackBar bar) {
    _messenger.hideCurrentSnackBar();
    final shown = _actionBar = _messenger.showSnackBar(bar);
    shown.closed.whenComplete(() {
      if (identical(_actionBar, shown)) _actionBar = null;
    });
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
    _onOutcome(text, await _controller.send(text, key: text == _firstMessage ? _firstKey : null));
  }

  void _onOutcome(String text, AssistantSendOutcome outcome) {
    if (!mounted) return;
    if (outcome == AssistantSendOutcome.sent) {
      _onSent(text);
      if (text == _firstMessage) {
        _firstMessage = null;
        widget.onFirstMessageSent?.call();
      }
    } else if (outcome == AssistantSendOutcome.failed && text == _firstMessage && _controller.retryText == null) {
      _firstKey = null;
      widget.onFirstMessageRejected?.call();
    }
  }

  Future<void> _sendSuggestion(String text) async {
    if (await _controller.send(text) == AssistantSendOutcome.sent) _onSent(null);
  }

  /// Câu vừa gửi được: xoá ô nhập nếu câu lấy từ đó, cuộn câu lên đầu vùng tin (FR-T121-3). Tin nạp từ lịch sử không
  /// cuộn (TASK-208 §6 quy tắc 9).
  void _onSent(String? input) {
    if (!mounted) return;
    _firstKey = null;
    if (input != null && _input.text.trim() == input) _input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToQuestion(_latestQuestion);
    });
  }

  Future<void> _retrySend() async {
    if (!mounted) return;
    final text = _controller.retryText;
    final outcome = await _controller.retrySend();
    if (text != null) _onOutcome(text, outcome);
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
    _showActionBar(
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
    if (!mounted) return;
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
  void _viewItinerary(DateTime? firstChangedDate) {
    final open = widget.onViewItinerary;
    open == null ? Navigator.of(context).pop(firstChangedDate) : open();
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  String _message(Failure failure, AppLocalizations l10n) => switch (failure) {
    OfflineFailure() => l10n.stateOfflineMessage,
    ApiFailure() => failure.displayMessage ?? l10n.stateErrorMessage,
    _ => l10n.stateErrorMessage,
  };

  void _onState(AssistantChatState? previous, AssistantChatState next) {
    _answered = _answered || next.entries.any((e) => e is! AssistantUserEntry && e is! AssistantPendingEntry);
    final notice = next.notice;
    // Hết lượt hiện ở chỗ ô nhập, không bằng thanh báo.
    if (notice != null && !identical(notice, previous?.notice) && next.lockedUntil == null) {
      final l10n = context.l10n;
      final text = _message(notice.failure, l10n);
      if (notice.retryable) {
        _showActionBar(
          SnackBar(content: Text(text), action: SnackBarAction(label: l10n.stateRetry, onPressed: _retrySend)),
        );
      } else {
        _snack(text);
      }
    }
    // Câu vừa về đã đủ thông tin chuyến: mở RD-31, một lần cho câu đó (TASK-210 FR-T210-2).
    if ((previous?.isWaiting ?? false) && !next.isWaiting) {
      if (next.entries.lastOrNull case AssistantAnswerEntry(plannedTrip: final plan?)) {
        _pendingPlan = plan;
        _openPendingPlan();
      }
    }
  }

  Widget _body(AssistantChatState state, AppLocalizations l10n, CreateTripBar? bar) {
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final failure = state.historyFailure;
    if (state.phase == AssistantHistoryPhase.loading) return const StateView.loading(skeleton: _ChatSkeleton());
    if (state.phase == AssistantHistoryPhase.failed) {
      // Chuyến không còn thì nói đúng câu của máy chủ (TASK-208 §7).
      return failure is ApiFailure && failure.code == _tripNotFound && failure.displayMessage != null
          ? StateView.empty(
              message: failure.displayMessage,
              actionLabel: l10n.stateRetry,
              onAction: _controller.retryHistory,
            )
          : StateView.failure(failure!, onRetry: _controller.retryHistory);
    }
    final suggestions = _suggestions(l10n);
    if (state.entries.isEmpty && !state.hasMore) {
      final intro = _NewConversation(
        forTrip: _forTrip,
        title: _forTrip
            ? l10n.assistantTripGreeting(widget.destinationName ?? l10n.notDetermined)
            : l10n.assistantGreeting,
        greeting: state.greeting,
        suggestions: suggestions,
        onTap: state.canSend ? _sendSuggestion : null,
      );
      return bar == null || typing ? intro : Column(children: [Expanded(child: intro), bar]);
    }
    final applier = widget.applier;
    return _Messages(
      latestQuestion: _latestQuestion,
      state: state,
      forTrip: _forTrip,
      suggestions: suggestions,
      currentVersion: applier?.currentVersion,
      onOlder: _controller.loadOlder,
      onRetryOlder: () => _controller.loadOlder(retry: true),
      onSuggestion: _sendSuggestion,
      onRetry: _controller.retryReply,
      onOpenPlace: _openPlace,
      onApply: applier == null ? null : _apply,
      onKeep: applier == null ? null : _keep,
      onViewItinerary: applier == null ? null : _viewItinerary,
      onReviewTrip: _openPlan,
      createTripBar: bar,
      hidesBar: typing,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = assistantChatControllerProvider(widget.tripId);
    ref.listen(provider, _onState);
    final state = ref.watch(provider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(title: l10n.assistantName),
            Expanded(child: _body(state, l10n, _createTripBar(state))),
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
  const _NewConversation({
    required this.forTrip,
    required this.title,
    required this.greeting,
    required this.suggestions,
    required this.onTap,
  });

  final bool forTrip;
  final String title;

  /// Lời chào của máy chủ, ngay dưới tiêu đề; `null` thì không hiện.
  final String? greeting;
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
        if (greeting case final greeting?) ...[
          const SizedBox(height: AppSpace.s2),
          Text(
            greeting,
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
        ],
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

/// Khung xương lúc đọc tin cũ lần đầu.
class _ChatSkeleton extends StatelessWidget {
  const _ChatSkeleton();

  static const _bubbles = [(true, 180.0), (false, 260.0), (true, 140.0), (false, 220.0)];

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.stateLoading,
    container: true,
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (mine, width) in _bubbles)
            Align(
              alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: width,
                height: AppSize.touchMin,
                margin: const EdgeInsets.only(bottom: AppSpace.s3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Cuộn câu hỏi mới nhất lên đầu vùng tin.
void _scrollToQuestion(GlobalKey question) {
  final target = question.currentContext;
  if (target != null && target.mounted) {
    Scrollable.ensureVisible(target, duration: AppMotion.base, curve: AppMotion.easeStandard);
  }
}

/// Bộ cuộn của vùng tin: mở ra ở cuối; phần đầu đổi chiều cao thì giữ nguyên khoảng cách tới cuối, nên tin đang thấy
/// đứng yên. Chỉnh ngay trong lúc dàn trang, không có khung hình nào nhảy.
class _ChatScrollController extends ScrollController {
  _ChatScrollController() : super(keepScrollOffset: false);

  /// Khoảng cách tới cuối phải giữ ở lần dàn trang này; `null` là để yên.
  double? _toEnd = 0;

  void holdDistanceToEnd() {
    if (hasClients && position.hasContentDimensions) _toEnd = position.maxScrollExtent - position.pixels;
  }

  void release() => _toEnd = null;

  /// Đứng yên ở cuối, không đang cuộn và không có ngón tay nào đặt trên tin.
  bool get isRestingAtEnd =>
      hasClients &&
      position.hasContentDimensions &&
      position.extentAfter < 1 &&
      (position as _ChatScrollPosition).isIdle;

  /// Vị trí hiện tại là chỗ mới: bàn phím đóng thì không hạ tin xuống nữa.
  void forgetLift() => (position as _ChatScrollPosition)._lifted = 0;

  /// Vùng tin đổi chiều cao giữa lúc [isDriven]: đích cũ đã lệch.
  VoidCallback? onTargetMoved;

  /// Đang chạy hoạt ảnh cuộn tới một chỗ đã tính từ trước.
  bool get isDriven => hasClients && (position as _ChatScrollPosition).isDriven;

  @override
  ScrollPosition createScrollPosition(ScrollPhysics physics, ScrollContext context, ScrollPosition? oldPosition) =>
      _ChatScrollPosition(this, physics: physics, context: context, oldPosition: oldPosition);
}

class _ChatScrollPosition extends ScrollPositionWithSingleContext {
  _ChatScrollPosition(this._controller, {required super.physics, required super.context, super.oldPosition})
    : super(keepScrollOffset: false);

  final _ChatScrollController _controller;

  bool get isDriven => activity is DrivenScrollActivity;

  bool get isIdle => activity is IdleScrollActivity;

  /// Phần tin đã được nâng lên vì vùng tin thấp đi (bàn phím mở, ô nhập giãn dòng). Vùng tin cao lại thì hạ đúng phần
  /// này; người dùng đã cuộn hoặc gửi câu thì thôi, để đóng bàn phím là thấy thêm phần dưới (BUG-047).
  double _lifted = 0;

  /// Flutter kéo [pixels] về trong giới hạn mới trước khi báo chiều cao mới; nhớ lại để không bù hai lần.
  double _clipped = 0;

  @override
  void correctBy(double correction) {
    _clipped += correction;
    super.correctBy(correction);
  }

  @override
  bool applyViewportDimension(double viewportDimension) {
    if (hasPixels && hasViewportDimension && viewportDimension != this.viewportDimension) {
      if (isDriven) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _controller.onTargetMoved?.call());
      } else {
        final shorter = this.viewportDimension - viewportDimension;
        final lift = shorter > 0 ? shorter : -math.min(_lifted, -shorter);
        _lifted += lift;
        correctPixels(pixels - _clipped + lift);
      }
    }
    _clipped = 0;
    return super.applyViewportDimension(viewportDimension);
  }

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    final wanted = _controller._toEnd == null ? pixels : maxScrollExtent - _controller._toEnd!;
    final inRange = wanted.clamp(minScrollExtent, maxScrollExtent);
    if (inRange != pixels) correctPixels(inRange);
    return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
  }

  @override
  void beginActivity(ScrollActivity? newActivity) {
    if (newActivity?.isScrolling ?? false) _lifted = 0;
    super.beginActivity(newActivity);
  }

  /// Bàn phím có thể trượt trong lúc người dùng đang kéo; trình đọc màn hình đưa tin vào màn không qua hoạt động cuộn
  /// nào. Dừng ở đâu thì tính lại từ đó (BUG-055).
  @override
  void didEndScroll() {
    _lifted = 0;
    super.didEndScroll();
  }
}

class _Messages extends StatefulWidget {
  const _Messages({
    required this.latestQuestion,
    required this.state,
    required this.forTrip,
    required this.suggestions,
    required this.currentVersion,
    required this.onOlder,
    required this.onRetryOlder,
    required this.onSuggestion,
    required this.onRetry,
    required this.onOpenPlace,
    required this.onApply,
    required this.onKeep,
    required this.onViewItinerary,
    required this.onReviewTrip,
    required this.createTripBar,
    required this.hidesBar,
  });

  final GlobalKey latestQuestion;
  final AssistantChatState state;
  final bool forTrip;
  final List<AssistantSuggestion> suggestions;
  final int? currentVersion;

  /// Tải tin cũ hơn; gọi thừa thì controller bỏ qua.
  final VoidCallback onOlder;
  final VoidCallback onRetryOlder;
  final void Function(String text) onSuggestion;
  final VoidCallback onRetry;
  final void Function(AssistantPlaceSuggestion place) onOpenPlace;
  final void Function(ChangeProposal proposal)? onApply;
  final void Function(ChangeProposal proposal)? onKeep;
  final void Function(DateTime? firstChangedDate)? onViewItinerary;
  final void Function(PlannedTrip plan) onReviewTrip;

  /// Nằm đè lên đáy vùng tin, không đẩy vùng tin thấp đi: [_ChatScrollPosition] coi vùng tin thấp đi là bàn phím mở và
  /// nâng tin lên, nên thanh hiện ra sẽ đẩy câu vừa hỏi khuất ở đầu (TASK-211).
  final CreateTripBar? createTripBar;

  /// Đang gõ: ẩn thanh, giữ chỗ trống của nó. Chiều cao nội dung không đổi theo bàn phím nên tin không lệch (BUG-055).
  final bool hidesBar;

  @override
  State<_Messages> createState() => _MessagesState();
}

class _MessagesState extends State<_Messages> {
  final _scroll = _ChatScrollController();

  /// Chỗ trống của thanh Tạo chuyến, để biết thanh cao bao nhiêu.
  final _barSpace = GlobalKey();

  /// Cột chỉ gồm các tin, theo đúng thứ tự [_laidOut].
  final _column = GlobalKey();

  /// Chiều rộng và các tin của lần dàn trang gần nhất.
  double? _width;
  var _laidOut = const <AssistantChatEntry>[];

  @override
  void initState() {
    super.initState();
    _scroll
      ..addListener(_loadNearTop)
      ..onTargetMoved = _rescroll;
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterLayout());
  }

  @override
  void didUpdateWidget(_Messages old) {
    super.didUpdateWidget(old);
    final (before, now) = (old.state, widget.state);
    final topChanged =
        !identical(before.entries.firstOrNull, now.entries.firstOrNull) ||
        before.hasMore != now.hasMore ||
        before.greeting != now.greeting ||
        before.olderFailure != now.olderFailure;
    final barAdded = old.createTripBar == null && widget.createTripBar != null;
    // Câu trả lời về lúc đang ở cuối thì nằm khuất sau thanh: đưa câu vừa hỏi lên đầu.
    final last = now.entries.lastOrNull;
    final replied =
        !identical(before.entries.lastOrNull, last) && last is! AssistantUserEntry && last is! AssistantPendingEntry;
    final coversReply = replied && widget.createTripBar != null && _scroll.isRestingAtEnd;
    if (topChanged) _scroll.holdDistanceToEnd();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _afterLayout(moved: topChanged || barAdded, coversReply: coversReply),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _afterLayout({bool moved = false, bool coversReply = false}) {
    if (!mounted) return;
    _scroll.release();
    // Đang cuộn tới câu vừa gửi mà phía trên đổi chiều cao, hoặc thanh hiện ra: đích cũ đã lệch, cuộn lại tới câu đó.
    if (moved) _rescroll();
    if (coversReply) _revealReply();
    _loadNearTop();
  }

  /// Vùng tin sắp dàn theo chiều rộng khác (xoay máy, chia đôi màn hình): tin nào cũng đổi chiều cao. Đang ở cuối thì
  /// vẫn ở cuối; đang thấy câu vừa hỏi cùng câu trả lời thì vẫn thấy cặp đó; còn lại thì giữ tin đang nằm ở đầu vùng tin
  /// (BUG-056). Gọi lúc dàn trang chứ không lúc [MediaQuery] đổi, vì đang có màn khác che thì tới khi quay lại mới dàn.
  /// Tin mới có thể về cùng lần dàn này.
  void _keepPlace() {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) return;
    final entries = widget.state.entries;
    final position = _scroll.position;
    final wasDriven = _scroll.isDriven;
    final atEnd = position.extentAfter < 1;
    final toReply = atEnd ? !identical(_laidOut.lastOrNull, entries.lastOrNull) : _showsLatestReply;
    final atStart = position.pixels < 1 && identical(_laidOut.firstOrNull, entries.firstOrNull);
    final top = atEnd || toReply || atStart ? null : _topEntry();
    if (atEnd) _scroll.holdDistanceToEnd();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll
        ..release()
        ..forgetLift();
      if (_scroll.isDriven) {
        // Lệnh cuộn chạy sau lần dàn này đã tính theo chiều rộng mới.
        if (wasDriven) _rescroll();
        return;
      }
      if (toReply) return _revealReply(animate: false);
      if (atEnd) return;
      final target = top == null ? (atStart ? 0.0 : null) : _offsetOfEntry(top.entry, top.passed);
      if (target != null) _scroll.jumpTo(target.clamp(0, _scroll.position.maxScrollExtent));
    });
  }

  /// Câu vừa hỏi hiện trọn trong vùng tin và dưới nó còn chỗ cho câu trả lời.
  bool get _showsLatestReply {
    final question = widget.latestQuestion.currentContext?.findRenderObject();
    if (question is! RenderBox || !question.attached) return false;
    final top = _offsetOf(question);
    final position = _scroll.position;
    return top != null &&
        top > position.pixels - 1 &&
        top + question.size.height < position.pixels + position.viewportDimension;
  }

  List<RenderBox> get _boxes => switch (_column.currentContext?.findRenderObject()) {
    final RenderFlex column => column.getChildrenAsList(),
    _ => const [],
  };

  /// Tin đang nằm ở đầu vùng tin, đã qua hết các tin thì là tin cuối. `passed` dương là phần của tin đó đã cuộn qua, âm
  /// là khoảng còn cách tin đó.
  ({AssistantChatEntry entry, double passed})? _topEntry() {
    final boxes = _boxes;
    for (final (i, box) in boxes.indexed) {
      final passed = _scroll.offset - _offsetOf(box)!;
      if (passed < box.size.height - 1 || i == boxes.length - 1) {
        return (entry: _laidOut[i], passed: passed < 0 ? passed : passed / box.size.height);
      }
    }
    return null;
  }

  /// Mốc cuộn để [entry] về lại chỗ [_topEntry] đã đo; `null` khi tin đó không còn.
  double? _offsetOfEntry(AssistantChatEntry entry, double passed) {
    final i = _laidOut.indexWhere((e) => identical(e, entry) || (e.id != null && e.id == entry.id));
    if (i < 0) return null;
    final box = _boxes[i];
    return _offsetOf(box)! + (passed < 0 ? passed : passed * box.size.height);
  }

  /// Mốc cuộn đưa [target] lên đầu vùng tin, theo lần dàn trang gần nhất.
  static double? _offsetOf(RenderObject target) =>
      RenderAbstractViewport.maybeOf(target)?.getOffsetToReveal(target, 0).offset;

  /// Đưa câu vừa hỏi lên đầu vùng tin để thấy câu trả lời, như lúc vừa gửi (FR-T121-3). Câu hỏi quá dài thì cuộn thêm
  /// cho tới khi còn chỗ thấy dòng đầu câu trả lời.
  void _revealReply({bool animate = true}) {
    // Từ đây câu hỏi là mốc: đóng bàn phím thì đứng yên, kể cả khi câu đó đã ở đầu sẵn và không phải cuộn.
    _scroll.forgetLift();
    final question = widget.latestQuestion.currentContext?.findRenderObject();
    if (question is! RenderBox || !question.attached) return;
    final top = _offsetOf(question);
    if (top == null) return;
    final position = _scroll.position;
    final bar = widget.hidesBar ? 0.0 : _barSpace.currentContext?.size?.height ?? 0;
    final roomForQuestion = position.viewportDimension - bar - AppSize.touchMin;
    final target = (top + math.max(0, question.size.height - roomForQuestion)).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() <= AppSpace.s3) return;
    if (!animate) return position.jumpTo(target);
    position.animateTo(target, duration: AppMotion.base, curve: AppMotion.easeStandard);
  }

  void _rescroll() {
    if (mounted && _scroll.isDriven) _scrollToQuestion(widget.latestQuestion);
  }

  /// Gần đầu, kể cả khi tin chưa lấp đầy vùng tin, thì tải tiếp.
  void _loadNearTop() {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) return;
    if (_scroll.position.pixels < _olderDistance) widget.onOlder();
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.state.entries;
    final lastQuestion = entries.lastIndexWhere((e) => e is AssistantUserEntry);
    // Nút mở lại chỉ ở câu lên lịch mới nhất.
    final lastPlanning = widget.state.lastPlanningIndex;
    final plan = widget.state.readyTrip;
    final bar = widget.createTripBar;
    final messages = LayoutBuilder(
      builder: (context, box) {
        if (_width != null && _width != box.maxWidth) _keepPlace();
        _width = box.maxWidth;
        _laidOut = entries;
        return SingleChildScrollView(
          key: const ValueKey('assistant-messages'),
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s3, AppSize.layoutGutter, AppSpace.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?_top(context),
              Column(
                key: _column,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, entry) in entries.indexed)
                    Padding(
                      key: i == lastQuestion ? widget.latestQuestion : null,
                      padding: const EdgeInsets.only(bottom: AppSpace.s3),
                      child: AssistantMessageView(
                        entry: entry,
                        isLast: i == entries.length - 1,
                        enabled: widget.state.canSend,
                        forTrip: widget.forTrip,
                        suggestions: widget.suggestions,
                        onSuggestion: widget.onSuggestion,
                        onRetry: widget.onRetry,
                        onOpenPlace: widget.onOpenPlace,
                        onApply: widget.onApply,
                        onKeep: widget.onKeep,
                        onViewItinerary: widget.onViewItinerary,
                        currentVersion: widget.currentVersion,
                        onReviewTrip: i == lastPlanning && plan != null ? () => widget.onReviewTrip(plan) : null,
                      ),
                    ),
                ],
              ),
              if (bar != null) CreateTripBarSpace(key: _barSpace, trip: bar.trip),
            ],
          ),
        );
      },
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        // LayoutBuilder vẽ lại theo từng nhịp của ba chấm: không để lan ra cả trang.
        RepaintBoundary(child: messages),
        if (bar != null && !widget.hidesBar)
          Align(
            alignment: Alignment.bottomCenter,
            child: ColoredBox(color: AppColors.background, child: bar),
          ),
      ],
    );
  }

  /// Đầu danh sách: đang tải tin cũ, tải hỏng, hoặc lời chào khi đã hết tin cũ.
  Widget? _top(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    if (!state.hasMore) {
      final greeting = state.greeting;
      return greeting == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s3),
              child: AssistantGreetingBubble(text: greeting),
            );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _topHeight),
      child: state.olderFailure == null
          ? (state.isLoadingOlder ? const Center(child: CircularProgressIndicator()) : null)
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.chatOlderFailed,
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(AppSize.touchMin, AppSize.touchMin)),
                  onPressed: widget.onRetryOlder,
                  child: Text(l10n.stateRetry),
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
