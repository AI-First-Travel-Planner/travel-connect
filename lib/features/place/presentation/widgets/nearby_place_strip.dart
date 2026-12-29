import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/saved/state/saved_controller.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/place_detail.dart';
import 'place_info_table.dart';
import 'place_photo_gallery.dart';

const double _cardWidth = 168;
const double _photoHeight = 88;

/// Chiều cao đặt sẵn khi dải còn đang tải, để phần trên không bị đẩy lệch (§6.7).
const double _pendingHeight = 196;

/// "Tham quan gần đây", "Ăn uống gần đây" (RD-06d, FR-T114-5). Rỗng hoặc lỗi thì ẩn cả dải.
/// Mỗi thẻ có dấu trang lưu, bỏ lưu theo [saved] (FR-T148-6); chưa biết trạng thái lưu hoặc đang gửi thì khoá.
class NearbyPlaceStrip extends StatelessWidget {
  const NearbyPlaceStrip({
    super.key,
    required this.title,
    required this.places,
    required this.onOpen,
    required this.saved,
    required this.onToggleSave,
  });

  final String title;
  final AsyncValue<List<NearbyPlace>> places;
  final void Function(PlaceInfo place) onOpen;
  final AsyncValue<SavedPlaces> saved;
  final void Function(PlaceInfo place) onToggleSave;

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
                  _NearbyCard(
                    near: near,
                    onTap: () => onOpen(near.place),
                    isSaved: saved.value?.of(near.place.id) != null,
                    onToggleSave: switch (saved.value) {
                      final s? when !s.isBusy(near.place.id) => () => onToggleSave(near.place),
                      _ => null,
                    },
                  ),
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
  const _NearbyCard({required this.near, required this.onTap, required this.isSaved, required this.onToggleSave});

  final NearbyPlace near;
  final VoidCallback onTap;
  final bool isSaved;

  /// `null` là khoá: chưa biết trạng thái lưu, hoặc đang gửi.
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final place = near.place;
    final distance = formatDistance(near.distanceMeters);
    final rating = place.rating;
    final l10n = context.l10n;
    // Dấu trang nằm ngoài vùng gộp nhãn của thẻ để trình đọc màn hình chạm được riêng (NFR-11).
    return SizedBox(
      width: _cardWidth,
      child: Stack(
        children: [
          _card(context, place, distance, rating),
          Positioned(
            top: AppSpace.s1,
            right: AppSpace.s1,
            child: AppIconButton(
              icon: isSaved ? AppIcons.bookmarkSimpleFill : AppIcons.bookmarkSimple,
              label: isSaved ? l10n.savedRemoveSemantics(place.name) : l10n.placeSaveSemantics(place.name),
              selected: isSaved,
              // Nền trắng để dấu trang đọc được trên ảnh tối.
              filled: true,
              onPressed: onToggleSave,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, PlaceInfo place, String distance, double? rating) {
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
                SizedBox(
                  width: _cardWidth,
                  height: _photoHeight,
                  child: switch (place.coverPhoto) {
                    final photo? => PlacePhoto(photo: photo, place: place, iconSize: 32),
                    null => PlaceKindFrame(place: place, iconSize: 32),
                  },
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
