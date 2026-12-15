import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Kiểu chữ chuyển từ `components.css` (.t-display … .t-money).
/// Họ chữ Be Vietnam Pro khi có asset font, chưa có thì dùng Roboto của Material.
abstract final class AppText {
  static const family = 'Be Vietnam Pro';

  static const display = TextStyle(fontSize: 30, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -0.3);
  static const titleLg = TextStyle(fontSize: 22, height: 1.27, fontWeight: FontWeight.w700);
  static const titleMd = TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w700);
  static const body = TextStyle(fontSize: 16, height: 1.5);
  static const bodySm = TextStyle(fontSize: 14, height: 1.43);
  static const label = TextStyle(fontSize: 14, height: 1.43, fontWeight: FontWeight.w600);
  static const caption = TextStyle(fontSize: 12, height: 1.34, fontWeight: FontWeight.w500);
  static const money = TextStyle(fontSize: 18, height: 1.34, fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()]);

  static const sectionTitle = TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary);
}
