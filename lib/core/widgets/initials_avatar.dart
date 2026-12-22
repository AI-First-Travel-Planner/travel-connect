import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';

/// Ảnh đại diện `.ava`: ảnh hồ sơ, hoặc La Cà mặc định của prototype khi
/// chưa có ảnh. Chỉ dùng chữ cái đầu khi không tải được asset mặc định.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.name, required this.size, this.photo});

  final String name;
  final double size;
  final String? photo;

  static const defaultAsset = 'assets/mascot/la_ca_hi.png';

  static String letterOf(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.split(RegExp(r'\s+')).last.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.primaryContainer, shape: BoxShape.circle),
      child: Image.asset(
        photo == null ? defaultAsset : 'assets/photos/$photo.jpg',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _letter(),
      ),
    );
  }

  Widget _letter() => Text(
        letterOf(name),
        style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.onPrimaryContainer),
      );
}
