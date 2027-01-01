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
        errorBuilder: (_, _, _) => ColoredBox(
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
    this.alignment = Alignment.center,
    this.image,
  });

  /// Khoá ảnh (vd 'dalat', 'hoianst'); tên nơi cũng nhận được qua [fromPlace].
  final String name;
  final double? width;
  final double? height;
  final double borderRadius;

  /// Lớp tối dưới chữ trắng (thẻ ý tưởng).
  final bool overlay;

  /// Góc giữ lại khi ảnh bị cắt (vd ba thẻ RD-62 cùng ảnh, mỗi thẻ một góc).
  final Alignment alignment;

  /// Ảnh máy chủ đã tải xong, vẽ thay ảnh đóng gói với cùng cách cắt và lớp tối; `null` thì vẽ [name].
  final ImageProvider? image;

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
    'TP.HCM': 'hcm',
  };

  static String keyFor(String place) => photoKeyOf(place) ?? 'palms';

  /// Khoá ảnh riêng của [place], `null` khi chưa có: dùng ở chỗ không được mượn ảnh nơi khác (RD-61).
  static String? photoKeyOf(String place) => _known[place];

  /// RD-61 chỉ dùng ảnh của chính nơi đến, theo thứ tự bốn bước.
  static List<String> photosOf(String place) => switch (photoKeyOf(place)) {
    'vungtau' => const ['nhinhaidang', 'haidang', 'baisau', 'tuongchua'],
    'danang' => const ['danang', 'mykhe', 'sontra', 'cham'],
    'hoianst' => const ['hoianst', 'hoian'],
    null => const [],
    final key => [key],
  };

  @override
  Widget build(BuildContext context) {
    final picture = Image(
      image: image ?? AssetImage('assets/photos/$name.jpg'),
      width: width,
      height: height,
      fit: BoxFit.cover,
      alignment: alignment,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: AppColors.surfaceVariant,
        child: Icon(Icons.landscape_outlined, color: AppColors.primary),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: !overlay
          ? picture
          : Stack(
              fit: StackFit.passthrough,
              children: [
                picture,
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

