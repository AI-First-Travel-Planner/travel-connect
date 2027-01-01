import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../../core/shared/trip_list/presentation/trip_ticket.dart';
import '../../../../core/shared/visited_map/domain/visited_city.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/place_image.dart';

/// Tấm thành phố đã tới (`OVER.city36`): chuyến và check-in ở thành phố đó.
class CitySheet extends StatelessWidget {
  const CitySheet({
    super.key,
    required this.cities,
    required this.trips,
    required this.checkins,
    required this.onOpenTrip,
    required this.onOpenCheckin,
  });

  final List<VisitedCity> cities;
  final List<TripSummary> trips;
  final List<CheckinPost> checkins;
  final ValueChanged<TripSummary> onOpenTrip;
  final ValueChanged<CheckinPost> onOpenCheckin;

  @override
  Widget build(BuildContext context) {
    final sub = [
      if (trips.isNotEmpty) L10n.meTripsInCity(trips.length),
      if (checkins.isNotEmpty) L10n.meCheckinsInCity(checkins.length),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(cities.map((c) => c.name).join(', '), style: AppTypography.titleMd),
                    if (sub.isNotEmpty)
                      Text(sub, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(top: AppSpace.s2),
              children: [
                for (final trip in trips)
                  _Row(
                    photo: PlaceImage(name: PlaceImage.keyFor(trip.destinations?.firstOrNull?.name ?? '')),
                    title: L10n.meTripCity(trip.title ?? context.l10n.notDetermined),
                    sub: tripDates(trip) ?? context.l10n.notDetermined,
                    onTap: () => onOpenTrip(trip),
                  ),
                for (final checkin in checkins)
                  _Row(
                    photo: switch (checkin.photos.firstOrNull) {
                      null => null,
                      final photo => CommunityImage(photo: photo),
                    },
                    title: checkin.place.name,
                    sub: dayMonth(checkin.publishedAt.toLocal()),
                    onTap: () => onOpenCheckin(checkin),
                  ),
                if (trips.isEmpty && checkins.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s2),
                    child: Text(
                      L10n.meEmptyAllBody,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.photo, required this.title, required this.sub, required this.onTap});

  /// `null` thì hiện ô có biểu tượng nơi.
  final Widget? photo;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                width: 56,
                height: 56,
                child: photo ??
                    ColoredBox(
                      color: AppColors.surfaceVariant,
                      child: Icon(Icons.place_outlined, color: AppColors.primary),
                    ),
              ),
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(sub, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
