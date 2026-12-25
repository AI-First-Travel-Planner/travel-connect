import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 420);
  static const route = Duration(milliseconds: 900);
  static const spring = Duration(milliseconds: 500);

  static const easeStandard = Cubic(0.2, 0, 0, 1);
  static const easeExit = Cubic(0.3, 0, 1, 1);
}
abstract final class AppShadows {
  static List<BoxShadow> get card => [
        BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.06), offset: const Offset(0, 1), blurRadius: 2),
        BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.08), offset: const Offset(0, 4), blurRadius: 14),
      ];
  static List<BoxShadow> get sheet => [
        BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.16), offset: const Offset(0, -2), blurRadius: 24),
      ];
  static List<BoxShadow> get dialog => [
        BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.26), offset: const Offset(0, 12), blurRadius: 40),
      ];
  static List<BoxShadow> get field => [
        BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.05), offset: const Offset(0, 1), blurRadius: 2),
      ];

  static List<BoxShadow> get globe => [
        BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.28), offset: const Offset(0, 12), blurRadius: 28),
      ];
}
abstract final class AppMetrics {
  static const double bottomNav = 78;
  static const double field = 56;
  static const double icon = 24;

  static const double wheelRow = 48;
  static const double wheelHeight = wheelRow * 5;
  static const double wheelWidth = 96;
  static const double pill = 999;
  static const double sheetMax = 520;
  static const double pickerMax = 440;
  static const double iconBox = 44;
  static const double tileMin = 72;
  static const double chipStrip = 48;
  static const double dotSmall = 14;
  static const double cardRadius = 20;
  static const double iconRadius = 14;
  static const double noteMax = 200;
  static const double sheetViewport = 360;
  static const double sheetFooter = 56;
  static const double timelineGutter = 52;
}
