import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_save.dart' show isSameDate;

/// Hai chỗ đặt mục: dưới danh sách nơi của RD-63 (có nút "Đưa vào lịch") và trên tiêu đề danh sách của tấm RD-18
/// (chạm cả dòng).
enum UnscheduledVariant { page, sheet }

/// Mục "Chưa xếp giờ" (TASK-088 FR-T088-2): các nơi máy chủ để riêng vì thiếu thời lượng hoặc khung giờ. Không có
/// gợi ý thì ẩn. Mục chỉ vẽ lại theo lịch máy chủ trả, không tự bỏ dòng (§6 luật 2).
class UnscheduledSection extends StatelessWidget {
  const UnscheduledSection({super.key, required this.suggestions, required this.variant, required this.onPick});

  final List<UnscheduledSuggestion> suggestions;
  final UnscheduledVariant variant;
  final ValueChanged<UnscheduledSuggestion> onPick;

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    final page = variant == UnscheduledVariant.page;
    return Column(
      key: ValueKey('unscheduled-${variant.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: page
              ? const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s2)
              : const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s2),
          child: Semantics(
            header: true,
            child: Text(context.l10n.unscheduledTitle, style: page ? AppTypography.titleMd : AppTypography.label),
          ),
        ),
        for (final s in suggestions)
          page
              ? _PageRow(key: ValueKey('unscheduled-page-${s.place.id}'), suggestion: s, onPick: onPick)
              : _SheetRow(key: ValueKey('unscheduled-sheet-${s.place.id}'), suggestion: s, onPick: onPick),
      ],
    );
  }
}

/// Ngày chọn sẵn khi đưa [suggestion] vào lịch: ngày máy chủ gắn nếu còn trong [itinerary], không thì ngày đang xem
/// [viewing] (AC-27). Trả đúng `DateTime` của ngày trong lịch để chip ngày so khớp được.
DateTime suggestionStartDate(UnscheduledSuggestion suggestion, Itinerary itinerary, DateTime viewing) {
  final date = suggestion.date;
  if (date != null) {
    for (final day in itinerary.days) {
      if (isSameDate(day.date, date)) return day.date;
    }
  }
  return viewing;
}

class _Icon extends StatelessWidget {
  const _Icon();

  @override
  Widget build(BuildContext context) => Container(
    width: AppSize.touchMin - AppSpace.s2,
    height: AppSize.touchMin - AppSpace.s2,
    decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.md)),
    child: Icon(AppIcons.hourglass, size: 24, color: AppColors.primary),
  );
}

class _Texts extends StatelessWidget {
  const _Texts(this.suggestion);

  final UnscheduledSuggestion suggestion;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(suggestion.place.name, style: AppTypography.label),
      Text(
        context.l10n.unscheduledHint,
        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );
}

/// RD-63: tên, câu hướng dẫn và nút "Đưa vào lịch".
class _PageRow extends StatelessWidget {
  const _PageRow({super.key, required this.suggestion, required this.onPick});

  final UnscheduledSuggestion suggestion;
  final ValueChanged<UnscheduledSuggestion> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
        child: Row(
          children: [
            const _Icon(),
            const SizedBox(width: AppSpace.s3),
            Expanded(child: _Texts(suggestion)),
            const SizedBox(width: AppSpace.s2),
            // Nhãn đọc có tên nơi; chữ "Đưa vào lịch" trên nút giữ nguyên cho người nhìn.
            Semantics(
              container: true,
              button: true,
              label: l10n.unscheduledActionFor(suggestion.place.name),
              onTap: () => onPick(suggestion),
              excludeSemantics: true,
              child: AppButton(
                label: l10n.unscheduledAction,
                variant: AppButtonVariant.tonal,
                onPressed: () => onPick(suggestion),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// RD-18: chạm cả dòng.
class _SheetRow extends StatelessWidget {
  const _SheetRow({super.key, required this.suggestion, required this.onPick});

  final UnscheduledSuggestion suggestion;
  final ValueChanged<UnscheduledSuggestion> onPick;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: () => onPick(suggestion),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
            child: Row(
              children: [
                const _Icon(),
                const SizedBox(width: AppSpace.s3),
                Expanded(child: _Texts(suggestion)),
                Icon(AppIcons.caretRight, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
