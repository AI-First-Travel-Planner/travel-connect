import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/widgets/state_view.dart';
import '../../domain/tour.dart';
import '../../state/tour_controllers.dart';
import '../tour_detail_screen.dart';
import 'tour_widgets.dart';

const _thumb = 64.0;

/// Các dòng tour trong tấm RD-18: chip Tour ([q] `null`) hoặc phần tour của kết quả tìm. Chạm một dòng mở RD-19b.
///
/// Khi tìm, tour là phần thêm sau danh sách nơi: đọc lỗi thì coi như không có tour, không che kết quả của nơi.
class TourMatches extends ConsumerWidget {
  const TourMatches({super.key, required this.destinationId, this.q, this.empty});

  final String destinationId;
  final String? q;

  /// Hiện khi không có tour nào. `null` là đã có nội dung khác ở trên: không hiện gì, kể cả lúc đang tải.
  final Widget? empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = tourListProvider((destinationId: destinationId, q: q));
    final value = ref.watch(provider);
    final nothing = empty ?? const SizedBox.shrink();
    final list = value.value;
    if (list == null) {
      if (value.isLoading) return empty == null ? nothing : const StateView.loading();
      return q == null ? tourFailure(context, value.error!, onRetry: () => ref.invalidate(provider)) : nothing;
    }
    if (list.items.isEmpty) return nothing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final tour in list.items)
          _Row(key: ValueKey('rd18-tour-${tour.id}'), tour: tour, onTap: () => openTourDetail(context, tour.id)),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({super.key, required this.tour, required this.onTap});

  final TourSummary tour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox.square(
                  dimension: _thumb,
                  child: TourPhoto(photo: tour.cover, width: _thumb, iconSize: AppSpace.s5),
                ),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tour.name, style: AppTypography.label),
                    Text(
                      '${tourPriceText(context, tour.priceVnd)} · ${tourDurationText(context, tour.durationMinutes)}',
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    ),
                    if (tour.isSample) ...[const SizedBox(height: AppSpace.s1), const TourSampleChip()],
                  ],
                ),
              ),
              ExcludeSemantics(child: Icon(AppIcons.caretRight, color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    ),
  );
}
