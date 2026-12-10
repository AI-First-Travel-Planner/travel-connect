import 'package:flutter/material.dart';

import 'tokens/app_colors.dart';
import 'tokens/app_dimens.dart';
import 'tokens/app_theme_extension.dart';
import 'tokens/app_typography.dart';

/// Theme Material 3 dựng hoàn toàn từ token (MASTER §3). Chế độ tối: chưa yêu cầu ở GĐ1.
abstract final class AppTheme {
  static final ThemeData _light = _build();

  /// Trả cùng một instance mỗi lần gọi.
  static ThemeData light() => _light;

  static ThemeData _build() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.primary,
      onSecondary: AppColors.onPrimary,
      error: AppColors.error,
      onError: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceContainerHighest: AppColors.surfaceVariant,
      outline: AppColors.border,
      // Đường chia (MASTER §3.1). Thiếu thì Flutter lấy onSurface (đen).
      outlineVariant: AppColors.border,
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
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      // Lớp phủ khi focus phải trong suốt để chữ vẫn đọc được; viền focus (§3.1) làm ở component.
      focusColor: AppColors.focus.withValues(alpha: 0.12),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      cardTheme: const CardThemeData(
        elevation: AppElevation.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        elevation: AppElevation.sheet,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        elevation: AppElevation.dialog,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        ),
      ),
      extensions: const [AppSemanticColors.light],
    );
  }
}
