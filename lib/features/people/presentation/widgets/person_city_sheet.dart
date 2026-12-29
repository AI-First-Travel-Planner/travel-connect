import 'package:flutter/material.dart';

import '../../../../core/data/destination_catalog.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/visited_map/domain/visited_city.dart';
import '../../../../core/widgets/place_image.dart';

/// Tấm thành phố ở bản đồ của một người (RD-08f): các chuyến công khai đi qua những thành phố của ghim.
class PersonCitySheet extends StatelessWidget {
  const PersonCitySheet({super.key, required this.cities, required this.trips, required this.onOpenTrip});

  final List<VisitedCity> cities;

  /// Mọi chuyến đang hiện trên trang; tấm tự lọc theo [cities].
  final List<SharedTripSummary> trips;
  final ValueChanged<SharedTripSummary> onOpenTrip;

  /// Khớp theo tên trong danh mục, để "TP.HCM" và "Hồ Chí Minh" là một.
  static String _key(String place) => DestinationCatalog.find(place)?.name ?? place;

  @override
  Widget build(BuildContext context) {
    final keys = {for (final city in cities) _key(city.name)};
    final rows = [
      for (final trip in trips)
        if (trip.destinationNames.where((n) => keys.contains(_key(n))).firstOrNull case final String first)
          (trip: trip, photo: DestinationCatalog.coverFor(first)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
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
                    Text(
                      L10n.meTripsInCity(rows.length),
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(top: AppSpace.s2),
              children: [
                for (final (:trip, :photo) in rows)
                  _TripRow(
                    key: Key('person-city-trip-${trip.id}'),
                    trip: trip,
                    photo: photo,
                    onTap: () => onOpenTrip(trip),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({super.key, required this.trip, required this.photo, required this.onTap});

  final SharedTripSummary trip;
  final String? photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final at = trip.publishedAt.toLocal();
    final date = '${'${at.day}'.padLeft(2, '0')}/${'${at.month}'.padLeft(2, '0')}/${at.year}';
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
                child: photo == null
                    ? ColoredBox(
                        color: AppColors.surfaceVariant,
                        child: Icon(Icons.place_outlined, color: AppColors.primary),
                      )
                    : PlaceImage(name: photo!),
              ),
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    trip.title,
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(date, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(AppIcons.caretRight, size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
