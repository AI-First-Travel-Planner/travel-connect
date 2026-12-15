import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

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
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool block;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final (bg, fg) = switch (variant) {
      AppButtonVariant.primary => (AppColors.primary, AppColors.onPrimary),
      AppButtonVariant.tonal => (AppColors.primaryContainer, AppColors.onPrimaryContainer),
      AppButtonVariant.secondary => (AppColors.surface, AppColors.primary),
      AppButtonVariant.text => (Colors.transparent, AppColors.primary),
      AppButtonVariant.destructive => (AppColors.error, AppColors.onError),
    };

    final child = Row(
      mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
        else if (icon != null)
          Icon(icon, size: 20),
        if (busy || icon != null) const SizedBox(width: 8),
        Flexible(child: Text(label, style: AppText.label.copyWith(color: fg), textAlign: TextAlign.center)),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        child: Material(
          color: enabled ? bg : (variant == AppButtonVariant.text ? Colors.transparent : AppColors.surfaceVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: variant == AppButtonVariant.secondary
                ? const BorderSide(color: AppColors.border)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: variant == AppButtonVariant.text ? 12 : 20, vertical: 12),
              child: DefaultTextStyle(
                style: AppText.label,
                child: IconTheme.merge(
                  data: IconThemeData(color: enabled ? fg : AppColors.textMuted),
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

