import 'package:flutter/painting.dart';

/// Token chữ — MASTER §3.2. `type.family` chờ brand ⇒ dùng phông mặc định hệ thống.
/// `height` = chiều cao dòng ÷ cỡ chữ (vd 22sp / 28 ⇒ 28 / 22).
abstract final class AppTypography {
  static const TextStyle titleLg = TextStyle(fontSize: 22, height: 28 / 22);
  static const TextStyle titleMd =
      TextStyle(fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w700);
  static const TextStyle body = TextStyle(fontSize: 16, height: 24 / 16);
  static const TextStyle bodySm = TextStyle(fontSize: 14, height: 20 / 14);
  static const TextStyle label =
      TextStyle(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500);
  static const TextStyle money = TextStyle(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
