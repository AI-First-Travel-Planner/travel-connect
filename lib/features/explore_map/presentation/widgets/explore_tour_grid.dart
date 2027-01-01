import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../tour/domain/tour.dart';
import '../../../tour/presentation/widgets/tour_widgets.dart';
import 'explore_map_sheet.dart';
import 'explore_place_card.dart';

/// Lớp Tour & vé (RD-02g): chỉ để xem, app không đặt tour.
class ExploreTourGrid extends StatelessWidget {
  const ExploreTourGrid({super.key, required this.title, required this.tours, required this.onTour, this.onSeeAll});

  final String title;
  final List<TourSummary> tours;
  final ValueChanged<TourSummary> onTour;

  /// Mở RD-19 khi máy chủ còn tour chưa hiện ở đây; `null` là đã đủ.
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) => ExploreCardGrid(
    title: title,
    count: tours.length,
    card: (i) => _card(context, tours[i]),
    footer: onSeeAll == null
        ? null
        : AppButton(label: context.l10n.tourSeeAll, variant: AppButtonVariant.text, onPressed: onSeeAll),
  );

  Widget _card(BuildContext context, TourSummary tour) => LayoutBuilder(
    builder: (context, box) => ExploreCard(
      key: ValueKey('explore-tour-${tour.id}'),
      image: TourPhoto(photo: tour.cover, width: box.maxWidth),
      title: tour.name,
      onTap: () => onTour(tour),
      details: [
        Text(
          tourPriceText(context, tour.priceVnd),
          style: tour.priceVnd == null
              ? AppTypography.bodySm.copyWith(color: AppColors.textSecondary)
              : AppTypography.bodySm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
        ),
        if (tour.isSample)
          Text(context.l10n.tourSample, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
      ],
    ),
  );
}
