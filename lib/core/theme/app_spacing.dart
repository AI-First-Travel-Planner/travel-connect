import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';

/// Giá trị bổ sung CHƯA có trong MASTER §3.3 (chỉ chuyển động, bóng đổ, kích
/// thước). Không khai báo lại màu, cỡ chữ, khoảng cách hay bo góc chính thức:
/// những thứ đó nằm ở `core/design_system/tokens/`. Chờ duyệt để gộp vào token.

/// Chuyển động dùng chung; MASTER §3.3 chưa có token chuyển động.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 420);
  static const route = Duration(milliseconds: 900);
  static const spring = Duration(milliseconds: 500);

  static const easeStandard = Cubic(0.2, 0, 0, 1);
  static const easeExit = Cubic(0.3, 0, 1, 1);
}

/// Bóng đổ theo lớp, dựng từ `color.text.primary` của token kèm độ mờ;
/// MASTER §3.3 chỉ có độ nổi dạng số cho Material.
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

  /// Bóng mảnh của trường nhập.
  static List<BoxShadow> get field => [
        BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.05), offset: const Offset(0, 1), blurRadius: 2),
      ];

  static List<BoxShadow> get globe => [
        BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.28), offset: const Offset(0, 12), blurRadius: 28),
      ];
}

/// Kích thước chưa có token chính thức.
abstract final class AppMetrics {
  static const double bottomNav = 78;
  static const double field = 56;
  static const double icon = 24;

  static const double wheelRow = 48;
  static const double wheelHeight = wheelRow * 5;
  static const double wheelWidth = 96;

  /// Bo tròn hoàn toàn (chip, chấm, avatar tròn).
  static const double pill = 999;
}
