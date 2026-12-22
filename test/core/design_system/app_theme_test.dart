// TASK-001 · TC-05 — theme Material 3 lấy từ token (FR-T001-2, FR-T001-3).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_theme_extension.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';

import 'contrast_test.dart' show contrastRatio;

void main() {
  final theme = AppTheme.light();

  test('Material 3', () => expect(theme.useMaterial3, isTrue));

  test('vùng chạm tối thiểu: padded (48 dp)', () {
    expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
    expect(AppSize.touchMin, 48);
  });

  test('cỡ chữ TextTheme khớp token MASTER §3.2', () {
    expect(theme.textTheme.titleLarge!.fontSize, 22);
    expect(theme.textTheme.titleMedium!.fontSize, 16);
    expect(theme.textTheme.titleMedium!.fontWeight, FontWeight.w700);
    expect(theme.textTheme.bodyLarge!.fontSize, 16);
    expect(theme.textTheme.bodyMedium!.fontSize, 14);
    expect(theme.textTheme.labelLarge!.fontSize, 14);
    expect(theme.textTheme.labelLarge!.fontWeight, FontWeight.w500);
  });

  test('chiều cao dòng theo MASTER §3.2', () {
    expect(AppTypography.titleLg.fontSize! * AppTypography.titleLg.height!,
        closeTo(28, 0.001));
    expect(AppTypography.body.fontSize! * AppTypography.body.height!,
        closeTo(24, 0.001));
    expect(AppTypography.bodySm.fontSize! * AppTypography.bodySm.height!,
        closeTo(20, 0.001));
  });

  test('type.money: 18sp, đậm, số đều độ rộng', () {
    expect(AppTypography.money.fontSize, 18);
    expect(AppTypography.money.fontWeight, FontWeight.w700);
    expect(AppTypography.money.fontFeatures,
        contains(const FontFeature.tabularFigures()));
  });

  test('khoảng cách, bo góc, độ nổi, lề theo MASTER §3.3', () {
    expect([AppSpace.s1, AppSpace.s2, AppSpace.s3, AppSpace.s4, AppSpace.s5, AppSpace.s6],
        [4, 8, 12, 16, 24, 32]);
    // Sang chốt 22/12: theo MASTER §3.3 radius.sm/md/lg = 8/16/24.
    expect([AppRadius.sm, AppRadius.md, AppRadius.lg], [8, 16, 24]);
    expect([AppElevation.card, AppElevation.sheet, AppElevation.dialog], [1, 3, 6]);
    expect(AppSize.layoutGutter, 16);
  });

  test('ColorScheme lấy từ token', () {
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.onPrimary, AppColors.onPrimary);
    expect(theme.colorScheme.surface, AppColors.surface);
    expect(theme.colorScheme.onSurface, AppColors.textPrimary);
    expect(theme.colorScheme.onSurfaceVariant, AppColors.textSecondary);
    expect(theme.colorScheme.outline, AppColors.border);
    expect(theme.colorScheme.error, AppColors.error);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
  });

  test('đường chia dùng color.border (MASTER §3.1)', () {
    expect(theme.colorScheme.outlineVariant, AppColors.border);
  });

  test('chữ trên nền tô khi có focus bàn phím vẫn ≥4.5:1 (MASTER §9)', () {
    for (final base in [AppColors.background, AppColors.surface]) {
      final focused = Color.alphaBlend(theme.focusColor, base);
      for (final text in [AppColors.textPrimary, AppColors.textSecondary]) {
        expect(contrastRatio(text, focused), greaterThanOrEqualTo(4.5));
      }
    }
  });

  test('chiều cao dòng của label và money theo MASTER §3.2', () {
    expect(AppTypography.label.fontSize! * AppTypography.label.height!,
        closeTo(20, 0.001));
    expect(AppTypography.money.fontSize! * AppTypography.money.height!,
        closeTo(24, 0.001));
  });

  test('card, bottom sheet, dialog dùng độ nổi và bo góc từ token', () {
    expect(theme.cardTheme.elevation, AppElevation.card);
    expect(
        theme.cardTheme.shape,
        const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.md))));
    expect(theme.bottomSheetTheme.elevation, AppElevation.sheet);
    expect(
        theme.bottomSheetTheme.shape,
        const RoundedRectangleBorder(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(AppRadius.lg))));
    expect(theme.dialogTheme.elevation, AppElevation.dialog);
    expect(
        theme.dialogTheme.shape,
        const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg))));
  });

  test('ThemeExtension có đủ vai trò ngoài ColorScheme', () {
    final ext = theme.extension<AppSemanticColors>();
    expect(ext, isNotNull);
    expect(ext!.warning, AppColors.warning);
    expect(ext.warningContainer, AppColors.warningContainer);
    expect(ext.onWarningContainer, AppColors.onWarningContainer);
    expect(ext.success, AppColors.success);
    expect(ext.info, AppColors.info);
    expect(ext.textMuted, AppColors.textMuted);
    expect(ext.focus, AppColors.focus);
    expect(ext.surfaceVariant, AppColors.surfaceVariant);
    expect(ext.mapDay, AppColors.mapDay);
  });
}
