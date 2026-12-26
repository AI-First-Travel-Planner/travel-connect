import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../domain/place_detail.dart';
import 'place_info_table.dart';

const double _cardWidth = 168;
const double _photoHeight = 88;

/// Chiều cao đặt sẵn khi dải còn đang tải, để phần trên không bị đẩy lệch (§6.7).
const double _pendingHeight = 196;

/// "Tham quan gần đây", "Ăn uống gần đây" (RD-06d, FR-T114-5). Rỗng hoặc lỗi thì ẩn cả dải.
class NearbyPlaceStrip extends StatelessWidget {
  const NearbyPlaceStrip({super.key, required this.title, required this.places, required this.onOpen});

  final String title;
  final AsyncValue<List<NearbyPlace>> places;
  final void Function(PlaceInfo place) onOpen;

  @override
  Widget build(BuildContext context) {
    return switch (places) {
      AsyncData(:final value) when value.isNotEmpty => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s5, AppSize.layoutGutter, AppSpace.s2),
            child: Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
          ),
          // Thẻ tự cao theo chữ, không đặt chiều cao cố định để chữ 130% không tràn.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, near) in value.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpace.s3),
                  _NearbyCard(near: near, onTap: () => onOpen(near.place)),
                ],
              ],
            ),
          ),
        ],
      ),
      AsyncLoading() => const SizedBox(height: _pendingHeight),
      _ => const SizedBox.shrink(),
    };
  }
}

class _NearbyCard extends StatelessWidget {
  const _NearbyCard({required this.near, required this.onTap});

  final NearbyPlace near;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final place = near.place;
    final distance = formatDistance(near.distanceMeters);
    final rating = place.rating;
    return Semantics(
      button: true,
      label: context.l10n.placeDetailNearbySemantics(place.name, distance),
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox(
        width: _cardWidth,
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
                  height: _photoHeight,
                  color: AppColors.surfaceVariant,
                  alignment: Alignment.center,
                  child: Icon(placeKindIcon(place), size: 32, color: AppColors.textMuted),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.s2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: AppSpace.s1),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (rating != null) ...[
                            ExcludeSemantics(child: Icon(AppIcons.starFill, size: 14, color: AppColors.warning)),
                            const SizedBox(width: AppSpace.s1),
                            Text(
                              '${formatRating(rating, null)} · ',
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                          Text(distance, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                      if (place.address case final address?)
                        Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                        ),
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
