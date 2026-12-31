import 'package:flutter/material.dart';

import '../../../../core/data/destination_catalog.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/visited_map/domain/visited_city.dart';
import '../../../../core/widgets/place_image.dart';

/// Tấm thành phố ở bản đồ của một người (RD-08f): các chuyến công khai và bài check-in ở những thành phố của ghim.
class PersonCitySheet extends StatelessWidget {
  const PersonCitySheet({
    super.key,
    required this.cities,
    required this.trips,
    required this.checkins,
    required this.onOpenTrip,
    required this.onOpenCheckin,
  });

  final List<VisitedCity> cities;

  /// Mọi chuyến, bài check-in đang hiện trên trang; tấm tự lọc theo [cities].
  final List<SharedTripSummary> trips;
  final List<CheckinPost> checkins;
  final ValueChanged<SharedTripSummary> onOpenTrip;
  final ValueChanged<CheckinPost> onOpenCheckin;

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
    final here = [
      for (final post in checkins)
        if (post.place.destinationName case final String city when keys.contains(_key(city))) post,
    ];
    final summary = [
      if (rows.isNotEmpty) L10n.meTripsInCity(rows.length),
      if (here.isNotEmpty) L10n.meCheckinsInCity(here.length),
    ].join(' · ');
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
                      summary,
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
                  _Row(
                    key: Key('person-city-trip-${trip.id}'),
                    title: trip.title,
                    publishedAt: trip.publishedAt,
                    photo: photo == null ? null : PlaceImage(name: photo),
                    onTap: () => onOpenTrip(trip),
                  ),
                for (final post in here)
                  _Row(
                    key: Key('person-city-checkin-${post.id}'),
                    title: post.place.name,
                    publishedAt: post.publishedAt,
                    photo: switch (post.photos.firstOrNull) {
                      null => null,
                      final photo => CommunityImage(photo: photo),
                    },
                    onTap: () => onOpenCheckin(post),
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
  const _Row({super.key, required this.title, required this.publishedAt, required this.photo, required this.onTap});

  final String title;
  final DateTime publishedAt;

  /// `null` thì hiện ô có biểu tượng nơi.
  final Widget? photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final at = publishedAt.toLocal();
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
                  Text(
                    title,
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
