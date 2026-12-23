import 'package:flutter/material.dart';

import 'tokens/app_colors.dart';
import 'tokens/app_dimens.dart';
import 'tokens/app_overlay.dart';
import 'tokens/app_theme_extension.dart';
import 'tokens/app_typography.dart';

/// Theme Material 3 dựng hoàn toàn từ token (MASTER §3): bản sáng và bản tối
/// của cùng một design system. Bảng tối lấy từ prototype (`man-39.js` artboard
/// d) và `spikes/design/app.css`.
abstract final class AppTheme {
  static final ThemeData _light = _build(AppColorPalette.light, Brightness.light, AppSemanticColors.light);
  static final ThemeData _dark = _build(AppColorPalette.dark, Brightness.dark, AppSemanticColors.dark);

  /// Trả cùng một instance mỗi lần gọi.
  static ThemeData light() => _light;

  /// Bản tối: cùng token, chỉ đổi bảng màu.
  static ThemeData dark() => _dark;

  static ThemeData of(Brightness brightness) => brightness == Brightness.dark ? _dark : _light;

  static ThemeData _build(AppColorPalette c, Brightness brightness, AppSemanticColors semantic) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.error,
      onError: c.onPrimary,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerHighest: c.surfaceVariant,
      outline: c.border,
      // Đường chia (MASTER §3.1). Thiếu thì Flutter lấy onSurface.
      outlineVariant: c.border,
    );

    const textTheme = TextTheme(
      titleLarge: AppTypography.titleLg,
      titleMedium: AppTypography.titleMd,
      bodyLarge: AppTypography.body,
      bodyMedium: AppTypography.bodySm,
      labelLarge: AppTypography.label,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      // Lớp phủ khi focus phải trong suốt để chữ vẫn đọc được; viền focus (§3.1) làm ở component.
      focusColor: c.focus.withValues(alpha: 0.12),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: textTheme.apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      ),
      dividerColor: c.border,
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: AppOverlay.transparent,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: AppElevation.card,
        surfaceTintColor: AppOverlay.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        elevation: AppElevation.sheet,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        elevation: AppElevation.dialog,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        ),
      ),
      extensions: [semantic],
    );
  }
}
