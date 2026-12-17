import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';

class PlacePhoto extends StatelessWidget {
  const PlacePhoto({super.key, required this.name});

  /// Khoá ảnh trong `assets/photos` (vd 'dalat').
  final String name;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/photos/$name.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const ColoredBox(
          color: AppColors.surfaceVariant,
          child: Center(child: Icon(Icons.landscape_outlined, color: AppColors.primary)),
        ),
      );
}

/// Ảnh bìa điểm đến từ bộ prototype: `assets/photos/<tên>.jpg`.
/// Nơi chưa có ảnh riêng thì dùng ảnh chung `palms.jpg`, giống `where()` của prototype.
class PlaceImage extends StatelessWidget {
  const PlaceImage({
    super.key,
    required this.name,
    this.width,
    this.height,
    this.borderRadius = 0,
    this.overlay = false,
  });

  /// Khoá ảnh (vd 'dalat', 'hoianst'); tên nơi cũng nhận được qua [fromPlace].
  final String name;
  final double? width;
  final double? height;
  final double borderRadius;

  /// Lớp tối dưới chữ trắng (thẻ ý tưởng).
  final bool overlay;

  static const _known = {
    'Đà Lạt': 'dalat',
    'Hội An': 'hoianst',
    'Vũng Tàu': 'vungtau',
    'Huế': 'hue',
    'Đà Nẵng': 'danang',
    'Nha Trang': 'nhatrang',
    'Hà Nội': 'hanoi',
    'Hà Tiên': 'hatien',
    'Hồ Chí Minh': 'hcm',
    'Sài Gòn': 'hcm',
  };

  static String keyFor(String place) => _known[place] ?? 'palms';

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/photos/$name.jpg',
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: AppColors.surfaceVariant,
        child: const Icon(Icons.landscape_outlined, color: AppColors.primary),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: !overlay
          ? image
          : Stack(
              fit: StackFit.passthrough,
              children: [
                image,
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.textPrimary.withValues(alpha: 0),
                          AppColors.textPrimary.withValues(alpha: 0.62),
                          AppColors.textPrimary.withValues(alpha: 0.82),
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

