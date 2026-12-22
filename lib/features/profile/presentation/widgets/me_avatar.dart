import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/place_image.dart';

/// Ảnh đại diện của mình (`.av36`): ảnh đã chọn hoặc hình mặc định, kèm nút
/// máy ảnh nhỏ ở góc dưới. Chạm vào mở bảng chọn ảnh.
class MeAvatar extends StatelessWidget {
  const MeAvatar({
    super.key,
    this.photo,
    this.name = '',
    this.size = 100,
    this.onTap,
    this.showCamera = true,
  });

  /// Khoá ảnh trong `assets/photos`; `null` là hình mặc định.
  final String? photo;
  final String name;
  final double size;
  final VoidCallback? onTap;
  final bool showCamera;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.08), offset: const Offset(0, 1), blurRadius: 2),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: photo == null
          ? Icon(Icons.person, size: size * 0.56, color: AppColors.primary)
          : PlaceImage(name: photo!),
    );

    return Semantics(
      button: onTap != null,
      label: L10n.mePhotoTitle,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(onTap: onTap, child: avatar),
          if (showCamera)
            Positioned(
              right: -4,
              bottom: -2,
              child: GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.08), offset: const Offset(0, 2), blurRadius: 8),
                    ],
                  ),
                  child: Icon(Icons.photo_camera_outlined, size: 20, color: AppColors.primary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Khung ảnh trong danh sách chọn ảnh (`.roll11`).
class PhotoChoice extends StatelessWidget {
  const PhotoChoice({
    super.key,
    required this.label,
    required this.selected,
    this.photo,
    this.onTap,
  });

  final String label;
  final bool selected;
  final String? photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (photo == null)
                Icon(Icons.person, size: 48, color: AppColors.primary)
              else
                PlaceImage(name: photo!),
              if (selected)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Container(
                      decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                      child: Icon(Icons.check_circle, size: 24, color: AppColors.primary),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
