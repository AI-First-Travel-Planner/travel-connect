import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/format/money_format.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/assistant_proposal/domain/change_proposal.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart' show clock;
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/motion_clock.dart';
import '../domain/assistant.dart';
import '../state/assistant_chat_controller.dart';

/// Thẻ nơi đi rộng cố định, trượt ngang (TASK-121 §4).
const double _placeCardWidth = 200;
const double _placeFrameHeight = 96;

/// Bong bóng chiếm tối đa phần này của bề ngang.
const double _bubbleWidthFactor = 0.8;

/// Một gợi ý bấm được của cuộc mới (MASTER `ChatMessage`, RD-28 "Cuộc mới").
typedef AssistantSuggestion = ({IconData icon, String label});

/// Ba chấm nhấp nhô lần lượt trong lúc chờ La Cà trả lời.
class _ThinkingDots extends StatelessWidget {
  const _ThinkingDots();

  static const _period = 1.1;
  static const _stagger = 0.14;
  static const _hop = 5.0;

  /// Mỗi chấm nhảy trong 60% đầu của nhịp rồi nghỉ.
  static double _rise(double seconds, int index) {
    final p = (seconds - index * _stagger) / _period % 1;
    return p < 0.6 ? _hop * math.sin(p / 0.6 * math.pi) : 0;
  }

  @override
  Widget build(BuildContext context) {
    final dot = Text('•', style: AppTypography.label.copyWith(color: AppColors.textMuted));
    return MotionClock(
      builder: (_, seconds, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Transform.translate(offset: Offset(0, seconds == null ? 0 : -_rise(seconds, i)), child: dot),
        ],
      ),
    );
  }
}

/// Một dòng trong vùng tin (MASTER `ChatMessage`): người dùng bên phải, La Cà bên trái.
class AssistantMessageView extends StatelessWidget {
  const AssistantMessageView({
    super.key,
    required this.entry,
    required this.isLast,
    required this.enabled,
    required this.forTrip,
    required this.suggestions,
    required this.onSuggestion,
    required this.onRetry,
    required this.onOpenPlace,
    this.onApply,
    this.onKeep,
    this.onViewItinerary,
    this.currentVersion,
    this.onReviewTrip,
  });

  final AssistantChatEntry entry;

  /// Gợi ý sau câu "không làm được" và nút "Thử lại" chỉ ở tin cuối.
  final bool isLast;

  /// Đang chờ hoặc hết lượt thì gợi ý, "Thử lại" mờ.
  final bool enabled;
  final bool forTrip;
  final List<AssistantSuggestion> suggestions;
  final void Function(String text) onSuggestion;
  final VoidCallback onRetry;
  final void Function(AssistantPlaceSuggestion place) onOpenPlace;

  /// Ba hành động của thẻ đề xuất. `null` (cuộc không có `applier`) thì không hiện thẻ (FR-T122-3).
  final void Function(ChangeProposal proposal)? onApply;
  final void Function(ChangeProposal proposal)? onKeep;
  final void Function(DateTime? firstChangedDate)? onViewItinerary;

  /// `version` của lịch đang có, để biết đề xuất cũ còn dùng được không; `null` khi chưa đọc xong lịch.
  final int? currentVersion;

  /// "Xem lại thông tin chuyến" (TASK-210); `null` thì câu này không có nút.
  final VoidCallback? onReviewTrip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (entry) {
      AssistantUserEntry(:final text) => _Bubble(mine: true, child: Text(text, style: _mineStyle)),
      AssistantPendingEntry() => _Bubble(
        child: Semantics(
          label: l10n.assistantThinking,
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppMascot(size: 44, mood: MascotMood.think, motion: MascotMotion.waiting),
              const SizedBox(width: AppSpace.s2),
              Flexible(child: Text(forTrip ? l10n.assistantThinkingTrip : l10n.assistantThinking, style: _theirStyle)),
              const SizedBox(width: AppSpace.s2),
              const _ThinkingDots(),
            ],
          ),
        ),
      ),
      AssistantAnswerEntry(:final text, :final places, :final card) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (text != null) _Bubble(child: Text(text, style: _theirStyle)),
          if (places.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s2),
            _PlaceStrip(places: places, onOpen: onOpenPlace),
          ],
          if (card != null && onApply != null && onKeep != null && onViewItinerary != null) ...[
            const SizedBox(height: AppSpace.s2),
            _ProposalCard(
              card: card,
              currentVersion: currentVersion,
              onApply: () => onApply!(card.proposal),
              onKeep: () => onKeep!(card.proposal),
              onView: () => onViewItinerary!(card.firstChangedDate),
            ),
          ],
          if (onReviewTrip != null) ...[
            const SizedBox(height: AppSpace.s2),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(AppSize.touchMin, AppSize.touchMin)),
                onPressed: onReviewTrip,
                child: Text(l10n.assistantReviewTrip),
              ),
            ),
          ],
        ],
      ),
      AssistantUnsupportedEntry(:final text) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bubble(child: Text(text, style: _theirStyle)),
          if (isLast) ...[
            const SizedBox(height: AppSpace.s2),
            for (final s in suggestions)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.s2),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _SuggestionPill(label: s.label, onTap: enabled ? () => onSuggestion(s.label) : null),
                ),
              ),
          ],
        ],
      ),
      AssistantFailedEntry(:final question) => _Bubble(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.assistantReplyFailed, style: _theirStyle),
            if (isLast && question.isNotEmpty)
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(AppSize.touchMin, AppSize.touchMin)),
                onPressed: enabled ? onRetry : null,
                child: Text(l10n.stateRetry),
              ),
          ],
        ),
      ),
    };
  }
}

TextStyle get _mineStyle => AppTypography.body.copyWith(color: AppColors.onPrimary);
TextStyle get _theirStyle => AppTypography.body.copyWith(color: AppColors.textPrimary);

class _Bubble extends StatelessWidget {
  const _Bubble({required this.child, this.mine = false});

  final Widget child;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(AppRadius.md);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: _bubbleWidthFactor,
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
            decoration: BoxDecoration(
              color: mine ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: radius,
                topRight: radius,
                bottomLeft: mine ? radius : const Radius.circular(AppRadius.sm / 2),
                bottomRight: mine ? const Radius.circular(AppRadius.sm / 2) : radius,
              ),
              boxShadow: mine ? null : AppShadows.card,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Gợi ý dạng nút viền (RD-28g).
class _SuggestionPill extends StatelessWidget {
  const _SuggestionPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? AppColors.textMuted : AppColors.primary;
    return Material(
      color: AppColors.surface,
      shape: StadiumBorder(side: BorderSide(color: color)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
            child: Align(
              widthFactor: 1,
              child: Text(label, style: AppTypography.label.copyWith(color: color)),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceStrip extends StatelessWidget {
  const _PlaceStrip({required this.places, required this.onOpen});

  final List<AssistantPlaceSuggestion> places;
  final void Function(AssistantPlaceSuggestion place) onOpen;

  @override
  Widget build(BuildContext context) {
    // Thẻ tự cao theo chữ, không đặt chiều cao cố định để chữ 130% không tràn.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, place) in places.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpace.s3),
            _PlaceCard(place: place, onTap: () => onOpen(place)),
          ],
        ],
      ),
    );
  }
}

/// Thẻ nơi đi: ảnh, tên, lý do; chưa có ảnh thì khung theo loại nơi (BUG-062). Không có "Lên lịch".
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.onTap});

  final AssistantPlaceSuggestion place;
  final VoidCallback onTap;

  IconData get _icon => switch (place.type) {
    SuggestedPlaceType.dining => AppIcons.forkKnife,
    SuggestedPlaceType.lodging => AppIcons.bed,
    SuggestedPlaceType.attraction => AppIcons.mapTrifold,
    SuggestedPlaceType.unknown => AppIcons.mapPin,
  };

  /// Tác giả, giấy phép của ảnh hiện ở trang chi tiết (`place-api.md` §3.7).
  Widget _photo() {
    final frame = Container(
      height: _placeFrameHeight,
      color: AppColors.surfaceVariant,
      alignment: Alignment.center,
      child: Icon(_icon, size: 32, color: AppColors.textMuted),
    );
    final url = place.photoUrl;
    if (url == null) return frame;
    return Image.network(
      url.toString(),
      width: _placeCardWidth,
      height: _placeFrameHeight,
      fit: BoxFit.cover,
      frameBuilder: (_, child, loaded, _) => loaded == null ? frame : child,
      // Bắt buộc có: thiếu thì lỗi tải ảnh, có chứa URL ký, rơi vào nhật ký gỡ lỗi (TASK-138 §6.4).
      errorBuilder: (_, _, _) => frame,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: place.reason.isEmpty ? place.name : context.l10n.assistantPlaceSemantics(place.name, place.reason),
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox(
        width: _placeCardWidth,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _photo(),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.s3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                      ),
                      if (place.reason.isNotEmpty) ...[
                        const SizedBox(height: AppSpace.s1),
                        Text(
                          place.reason,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bong bóng lời chào của máy chủ, trên cùng khi đã hết tin cũ (TASK-208 §6 quy tắc 10).
class AssistantGreetingBubble extends StatelessWidget {
  const AssistantGreetingBubble({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => _Bubble(child: Text(text, style: _theirStyle));
}

/// Thẻ đề xuất thay đổi (RD-28e, RD-28f; TASK-122 §4). Đang chờ quyết thì viền nét đứt (`AiMark`); đã quyết, hoặc đề
/// xuất cũ không dùng được nữa (TASK-208 §6 quy tắc 11), thì viền liền. Thẻ chưa có trong MASTER nên dựng tại đây, không thêm vào `core/widgets`.
class _ProposalCard extends StatelessWidget {
  const _ProposalCard({
    required this.card,
    required this.currentVersion,
    required this.onApply,
    required this.onKeep,
    required this.onView,
  });

  final AssistantProposalCard card;
  final int? currentVersion;
  final VoidCallback onApply;
  final VoidCallback onKeep;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final proposal = card.proposal;
    final status = card.status;
    final open = status == ProposalCardStatus.open;
    final old = open && card.fromHistory;
    final version = currentVersion;
    final past = old && (proposal.isExpired || (version != null && version != proposal.baseVersion));
    final deciding = !past && (open || status == ProposalCardStatus.applying);
    // Đề xuất cũ mà chưa đọc xong lịch: chưa biết còn dùng được không nên chưa có nút.
    final showButtons = deciding && !(old && version == null);
    final applied = status == ProposalCardStatus.applied;
    final title = switch (status) {
      ProposalCardStatus.applied => l10n.assistantProposalApplied,
      ProposalCardStatus.kept => l10n.assistantProposalKept,
      _ => past ? l10n.assistantProposalPast : l10n.assistantProposalTitle,
    };
    final cost = _costLine(proposal.cost.differenceVnd, l10n);
    final content = Padding(
      padding: const EdgeInsets.all(AppSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (applied) ...[
                ExcludeSemantics(child: Icon(AppIcons.checkCircle, size: 20, color: AppColors.primary)),
                const SizedBox(width: AppSpace.s2),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                ),
              ),
            ],
          ),
          for (final change in proposal.changes) ...[
            const SizedBox(height: AppSpace.s3),
            _ChangeRow(row: _rowOf(change, l10n)),
          ],
          if (cost != null) ...[
            const SizedBox(height: AppSpace.s3),
            Text(cost, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          ],
          if (!past)
            for (final change in proposal.changes.where((c) => c.openingHoursUnknown)) ...[
              const SizedBox(height: AppSpace.s2),
              _Warning(
                text: l10n.assistantProposalHoursUnknown(change.after?.placeName ?? l10n.notDetermined),
              ),
            ],
          if (deciding && proposal.isExpired) ...[
            const SizedBox(height: AppSpace.s3),
            _Warning(text: l10n.assistantProposalExpired),
          ],
          if (showButtons) ...[
            const SizedBox(height: AppSpace.s4),
            // MASTER `DecisionBar`: hai nút ngang cỡ, giữ lịch cũ là lựa chọn bình thường.
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    style: _decisionStyle,
                    onPressed: open ? onKeep : null,
                    child: Text(l10n.assistantProposalKeep, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: FilledButton(
                    style: _decisionStyle,
                    onPressed: open && !proposal.isExpired ? onApply : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (status == ProposalCardStatus.applying) ...[
                          const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          const SizedBox(width: AppSpace.s2),
                        ],
                        Flexible(child: Text(l10n.assistantProposalAccept, textAlign: TextAlign.center)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (applied) ...[
            const SizedBox(height: AppSpace.s4),
            FilledButton.tonal(style: _decisionStyle, onPressed: onView, child: Text(l10n.assistantProposalView)),
          ],
        ],
      ),
    );
    final radius = BorderRadius.circular(AppRadius.md);
    if (deciding) {
      return CustomPaint(
        painter: _DashedBorder(color: AppColors.primary, radius: AppRadius.md),
        child: Material(color: AppColors.surface, borderRadius: radius, child: content),
      );
    }
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: applied ? AppColors.primary : AppColors.border, width: applied ? 2 : 1),
      ),
      child: content,
    );
  }
}

ButtonStyle get _decisionStyle =>
    FilledButton.styleFrom(minimumSize: const Size(AppSize.touchMin, AppSize.touchMin));

/// Dòng tiền theo `differenceVnd` (FR-T122-2): bằng 0 thì ẩn; `null` là "chưa xác định", không hiện 0 (BR-01).
String? _costLine(int? difference, AppLocalizations l10n) => switch (difference) {
  null => l10n.assistantProposalCostUnknown,
  0 => null,
  < 0 => l10n.assistantProposalLess(formatVnd(-difference)),
  _ => l10n.assistantProposalMore(formatVnd(difference)),
};

/// Một dòng thay đổi: [label] ở trên; [before] gạch ngang → [after] in đậm ở dưới.
typedef _Row = ({String? label, String? before, String? after});

String _dayMonth(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

/// Chữ từng loại dòng theo bảng §4. Thiếu giá trị thì "chưa xác định".
_Row _rowOf(ProposalChange change, AppLocalizations l10n) {
  final before = change.before;
  final after = change.after;
  final missing = l10n.notDetermined;
  String name(ProposalPoint? p) => p?.placeName ?? missing;
  String time(ProposalPoint? p) => p?.startTime == null ? missing : clock(p!.startTime!);
  String date(ProposalPoint? p) => p?.date == null ? missing : _dayMonth(p!.date!);
  return switch (change.kind) {
    ProposalChangeKind.changeTime => (label: name(after ?? before), before: time(before), after: time(after)),
    ProposalChangeKind.moveDay => (label: name(after ?? before), before: date(before), after: date(after)),
    ProposalChangeKind.replacePlace => (label: null, before: name(before), after: name(after)),
    ProposalChangeKind.add => (label: l10n.assistantChangeAdd(name(after)), before: null, after: '${date(after)} ${time(after)}'),
    ProposalChangeKind.remove => (label: l10n.assistantChangeRemove(name(before)), before: null, after: null),
    ProposalChangeKind.changeDining => (
      label: switch (after?.meal ?? before?.meal) {
        ProposalMealKind.lunch => l10n.assistantChangeLunch,
        ProposalMealKind.dinner => l10n.assistantChangeDinner,
        ProposalMealKind.cafe => l10n.assistantChangeCafe,
        null => null,
      },
      before: before?.placeName ?? l10n.assistantChangeNotChosen,
      after: after == null ? l10n.assistantChangeDropDining : name(after),
    ),
    ProposalChangeKind.changeLodging => (
      label: l10n.assistantChangeLodging,
      before: before?.placeName ?? l10n.assistantChangeNotChosen,
      after: name(after),
    ),
  };
}

class _ChangeRow extends StatelessWidget {
  const _ChangeRow({required this.row});

  final _Row row;

  @override
  Widget build(BuildContext context) {
    final (:label, :before, :after) = row;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        if (before != null || after != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.s2,
            children: [
              if (before != null)
                Text(
                  before,
                  style: AppTypography.label.copyWith(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w400,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (before != null && after != null) Icon(AppIcons.arrowRight, size: 16, color: AppColors.textMuted),
              if (after != null)
                Text(after, style: AppTypography.label.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
            ],
          ),
      ],
    );
    if (before == null || after == null) return MergeSemantics(child: body);
    // Dòng gạch ngang có nhãn "trước: …, sau: …" (§8).
    return Semantics(
      label: [?label, context.l10n.assistantChangeSemantics(before, after)].join(', '),
      excludeSemantics: true,
      child: body,
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Icon(AppIcons.warning, size: 18, color: AppColors.warning)),
        const SizedBox(width: AppSpace.s2),
        Expanded(child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary))),
      ],
    );
  }
}

/// Viền nét đứt bo góc của thẻ đang chờ quyết.
class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  static const _dash = 6.0;
  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(0.75));
    for (final PathMetric metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += _dash + _gap) {
        canvas.drawPath(metric.extractPath(d, d + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Một gợi ý dạng thẻ ở khối cuộc mới (RD-28, RD-28d).
class AssistantSuggestionTile extends StatelessWidget {
  const AssistantSuggestionTile({super.key, required this.suggestion, required this.onTap});

  final AssistantSuggestion suggestion;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin + AppSpace.s2),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Icon(suggestion.icon, size: 22, color: enabled ? AppColors.primary : AppColors.textMuted),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Text(
                    suggestion.label,
                    style: AppTypography.label.copyWith(color: enabled ? AppColors.textPrimary : AppColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
