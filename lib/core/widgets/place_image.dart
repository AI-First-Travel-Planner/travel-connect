import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PlacePhoto extends StatelessWidget {
  const PlacePhoto({super.key, required this.name});

  /// Khoá ảnh trong `assets/photos` (vd 'dalat').
  final String name;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/photos/$name.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: AppColors.primaryContainer,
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
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: AppColors.primaryContainer,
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
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00081A36), Color(0x9E081A36), Color(0xD1081A36)],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

