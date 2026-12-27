import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/assistant.dart';
import '../state/assistant_chat_controller.dart';

/// Thẻ nơi đi rộng cố định, trượt ngang (TASK-121 §4).
const double _placeCardWidth = 200;
const double _placeFrameHeight = 96;

/// Bong bóng chiếm tối đa phần này của bề ngang.
const double _bubbleWidthFactor = 0.8;

/// Một gợi ý bấm được của cuộc mới (MASTER `ChatMessage`, RD-28 "Cuộc mới").
typedef AssistantSuggestion = ({IconData icon, String label});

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
              Image.asset('assets/mascot/la_ca_think.png', width: 32, height: 32),
              const SizedBox(width: AppSpace.s2),
              Flexible(child: Text(forTrip ? l10n.assistantThinkingTrip : l10n.assistantThinking, style: _theirStyle)),
              const SizedBox(width: AppSpace.s2),
              Text('•••', style: AppTypography.label.copyWith(color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
      AssistantAnswerEntry(:final text, :final places) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (text != null) _Bubble(child: Text(text, style: _theirStyle)),
          if (places.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s2),
            _PlaceStrip(places: places, onOpen: onOpenPlace),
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
      AssistantFailedEntry() => _Bubble(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.assistantReplyFailed, style: _theirStyle),
            if (isLast)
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

/// Thẻ nơi đi: khung theo loại nơi (ảnh để phiếu sau, §11 A7), tên, lý do. Không có "Lên lịch".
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
                Container(
                  height: _placeFrameHeight,
                  color: AppColors.surfaceVariant,
                  alignment: Alignment.center,
                  child: Icon(_icon, size: 32, color: AppColors.textMuted),
                ),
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
