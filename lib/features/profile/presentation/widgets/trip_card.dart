import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';

/// Thẻ một chuyến của mình ở Trang cá nhân (RD-36, `.tr36`): đầu thẻ là
/// "Bạn · Chuyến đi · ai xem được", dưới là vé chuyến như danh sách chuyến.
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.onOpen,
    required this.onPrivacy,
  });

  final Trip trip;
  final VoidCallback onOpen;
  final VoidCallback onPrivacy;

  static (String, IconData) privacyOf(TripPrivacy see) => switch (see) {
        TripPrivacy.me => (L10n.mePrivate, Icons.lock_outline),
        TripPrivacy.link => (L10n.meLinkOnly, Icons.link),
        TripPrivacy.all => (L10n.mePublic, Icons.public),
      };

  @override
  Widget build(BuildContext context) {
    final (see, seeIcon) = privacyOf(trip.see);
    final cover = trip.destinations.isEmpty ? 'palms' : PlaceImage.keyFor(trip.destinations.first.name);
    final status = tripStatus(trip);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, AppSpace.s2, 0, AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 4, AppSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(L10n.meYou, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        '${L10n.meTripKind} · $see',
                        style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                AppIconButton(
                  icon: seeIcon,
                  label: L10n.meWhoSees(trip.title),
                  onPressed: onPrivacy,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.s2),
                  child: Row(
                    children: [
                      PlaceImage(name: cover, width: 84, height: 84, borderRadius: AppRadius.md),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              trip.title,
                              style: AppTypography.titleMd,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${dateRange(trip.start, trip.end)} · $status',
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: AppSpace.s1),
                            Row(
                              children: [
                                _Num(label: L10n.meTripDays, value: '${trip.dayCount}'),
                                if (trip.people != null) ...[
                                  const SizedBox(width: AppSpace.s4),
                                  _Num(label: L10n.meTripPeople, value: '${trip.people}'),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Trạng thái theo hôm nay: sắp đi, đang đi hay đã đi.
  static String tripStatus(Trip trip) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(trip.start.year, trip.start.month, trip.start.day);
    final end = DateTime(trip.end.year, trip.end.month, trip.end.day);
    if (today.isBefore(start)) return L10n.meTripUpcoming;
    if (today.isAfter(end)) return L10n.meTripFinished;
    return L10n.meTripOngoing;
  }
}

class _Num extends StatelessWidget {
  const _Num({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ', style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
        Text(value, style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
