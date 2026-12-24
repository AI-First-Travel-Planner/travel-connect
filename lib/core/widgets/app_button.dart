import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../design_system/tokens/app_typography.dart';

/// Nút theo `components.css` (.btn.primary / .tonal / .secondary / .text / .destructive).
enum AppButtonVariant { primary, tonal, secondary, text, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.block = false,
    this.busy = false,
    this.dimmed = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool block;
  final bool busy;

  /// Biểu mẫu còn thiếu ô: nút mờ nhưng vẫn bấm được để báo ô thiếu (MASTER §5).
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final disabled = (onPressed == null || dimmed) && !busy;
    final (bg, fg) = switch (variant) {
      _ when disabled => (AppColors.surfaceVariant, AppColors.textMuted),
      AppButtonVariant.primary => (AppColors.primary, AppColors.onPrimary),
      AppButtonVariant.tonal => (AppColors.primaryContainer, AppColors.onPrimaryContainer),
      AppButtonVariant.secondary => (AppColors.surface, AppColors.primary),
      AppButtonVariant.text => (AppColors.surface.withValues(alpha: 0), AppColors.primary),
      AppButtonVariant.destructive => (AppColors.error, AppColors.onPrimary),
    };

    final child = Row(
      mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: 20),
        if (busy || icon != null) const SizedBox(width: 8),
        Flexible(child: Text(label, style: AppTypography.label.copyWith(color: fg), textAlign: TextAlign.center)),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: !disabled && variant == AppButtonVariant.secondary
                ? BorderSide(color: AppColors.border)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: variant == AppButtonVariant.text ? 12 : 20, vertical: 12),
              child: DefaultTextStyle(
                style: AppTypography.label,
                child: IconTheme.merge(
                  data: IconThemeData(color: fg),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
