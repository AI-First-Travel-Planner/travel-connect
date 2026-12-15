import 'package:flutter/material.dart';

/// Bảng màu chuyển từ `spikes/design/design-system/tokens.css` (nguồn thiết kế của nhóm trưởng).
/// Tên theo vai trò, giữ đúng giá trị hex của prototype.
abstract final class AppColors {
  // Màu gốc
  static const blue50 = Color(0xFFE6F0FD);
  static const blue100 = Color(0xFFC9DFFB);
  static const blue300 = Color(0xFF7FB2F2);
  static const blue500 = Color(0xFF2A7DE1);
  static const blue600 = Color(0xFF0862D2);
  static const blue700 = Color(0xFF064EA8);
  static const blue900 = Color(0xFF0B2E5E);

  static const sun100 = Color(0xFFFFF1C9);
  static const sun400 = Color(0xFFFFC22E);
  static const sun700 = Color(0xFF8A5A00);

  static const ink900 = Color(0xFF0F2137);
  static const ink700 = Color(0xFF33465E);
  static const ink600 = Color(0xFF4A5C73);
  static const ink500 = Color(0xFF6F8197);
  static const ink200 = Color(0xFFD3DEEA);
  static const ink100 = Color(0xFFE9F0F8);
  static const ink50 = Color(0xFFF1F6FC);

  // Vai trò
  static const primary = blue600;
  static const onPrimary = Colors.white;
  static const primaryPressed = blue700;
  static const primaryContainer = blue50;
  static const onPrimaryContainer = blue700;

  static const background = ink50;
  static const surface = Colors.white;
  static const surfaceVariant = ink100;
  static const border = ink500;
  static const divider = ink200;

  static const textPrimary = ink900;
  static const textSecondary = ink600;
  static const textMuted = Color(0xFF52647B);

  static const ai = sun400;
  static const onAi = ink900;
  static const aiContainer = sun100;
  static const aiOutline = blue600;

  static const warning = Color(0xFF8F4700);
  static const warningContainer = Color(0xFFFFEFD6);
  static const onWarningContainer = Color(0xFF572B00);

  static const error = Color(0xFFB3261E);
  static const onError = Colors.white;
  static const errorContainer = Color(0xFFFCE9E7);
  static const onErrorContainer = Color(0xFF7A1510);

  static const success = Color(0xFF16703F);
  static const successContainer = Color(0xFFE2F4E9);
  static const onSuccessContainer = Color(0xFF0D4B29);

  static const info = Color(0xFF1F5FA8);
  static const focus = Color(0xFF0B57D0);

  /// Bảy màu cho từng ngày trên bản đồ / lịch trình.
  static const mapDays = [
    Color(0xFF0862D2),
    Color(0xFFB3400F),
    Color(0xFF16703F),
    Color(0xFF7A3FA8),
    Color(0xFFA3195B),
    Color(0xFF0B6576),
    Color(0xFF6B5200),
  ];

  static Color mapDay(int index) => mapDays[index % mapDays.length];
}
