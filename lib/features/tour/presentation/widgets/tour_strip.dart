import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../domain/tour.dart';
import '../../state/tour_controllers.dart';
import '../tour_detail_screen.dart';
import 'tour_widgets.dart';

const _maxCards = 10;
const _cardWidth = 156.0;
const _photoHeight = 116.0;

/// Các thẻ của dải "Hoạt động quanh {điểm đến}" ở RD-63. [builder] dựng khung dải: nhận `null` khi đang tải, danh sách
/// rỗng khi chưa có tour hoặc đọc lỗi (dải ẩn).
class TourStrip extends ConsumerWidget {
  const TourStrip({super.key, required this.destinationId, required this.destinationName, required this.builder});

  final String destinationId;

  /// `null` khi nơi mở chưa biết tên điểm đến.
  final String? destinationName;
  final Widget Function(List<Widget>? cards) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(tourListProvider((destinationId: destinationId, q: null)));
    final list = value.value;
    if (list == null) return builder(value.isLoading ? null : const []);
    return builder([
      for (final tour in list.items.take(_maxCards))
        _Card(
          key: ValueKey('rd63-tour-${tour.id}'),
          tour: tour,
          onTap: () => openTourDetail(context, tour.id, destinationName: destinationName),
        ),
    ]);
  }
}

class _Card extends StatelessWidget {
  const _Card({super.key, required this.tour, required this.onTap});

  final TourSummary tour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _cardWidth,
    child: MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  width: _cardWidth,
                  height: _photoHeight,
                  child: TourPhoto(photo: tour.cover, width: _cardWidth),
                ),
              ),
              const SizedBox(height: AppSpace.s2),
              Text(tour.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.titleMd),
              Text(
                tourPriceText(context, tour.priceVnd),
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
              // Thẻ hẹp: chữ thường thay cho nhãn có nền, để chữ lớn còn xuống dòng được.
              if (tour.isSample)
                Text(context.l10n.tourSample, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    ),
  );
}
