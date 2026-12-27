import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';

abstract final class Rd16Style {
  static Future<T?> sheet<T>({
    required BuildContext context,
    required Widget child,
  }) =>
      showAppSheet<T>(
        context: context,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
            boxShadow: AppShadows.sheet,
          ),
          child: SingleChildScrollView(child: child),
        ),
      );

  static Widget sheetHeader(String title, {String? subtitle, required VoidCallback onClose}) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s2, AppSpace.s1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpace.s1),
                    Text(
                      subtitle,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            AppIconButton(icon: Icons.close, label: L10n.rd13Close, onPressed: onClose),
          ],
        ),
      );

  static Widget choiceRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) =>
      Semantics(
        button: true,
        label: title,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s3, AppSpace.s3),
                child: Row(
                  children: [
                    Container(
                      width: AppSize.touchMin,
                      height: AppSize.touchMin,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Icon(icon, size: 24, color: AppColors.onPrimaryContainer),
                    ),
                    const SizedBox(width: AppSpace.s4 - 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                          const SizedBox(height: AppSpace.s1),
                          Text(
                            subtitle,
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.s2),
                    Icon(Icons.chevron_right, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  static Widget notice({
    required IconData icon,
    required String text,
    required Color background,
    required Color foreground,
    IconData? trailingIcon,
    Color? trailingColor,
  }) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
        child: Container(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: foreground),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Text(
                  text,
                  style: AppTypography.bodySm.copyWith(color: foreground),
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpace.s2),
                Icon(trailingIcon, size: 22, color: trailingColor ?? foreground),
              ],
            ],
          ),
        ),
      );

  static Widget field({
    required String label,
    required TextEditingController controller,
    String? hint,
    String? error,
    bool uppercase = false,
    FocusNode? focusNode,
    ValueChanged<String>? onChanged,
  }) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: AppSpace.s1),
              child: Text(
                label,
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s1),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.lg + 2),
                boxShadow: error == null
                    ? null
                    : [BoxShadow(color: AppColors.error, spreadRadius: 2)],
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
              child: SizedBox(
                height: 54,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: onChanged,
                  style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                  textCapitalization: uppercase ? TextCapitalization.characters : TextCapitalization.none,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                    border: const OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                ),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpace.s1),
              Padding(
                padding: const EdgeInsets.only(left: AppSpace.s1),
                child: Text(
                  error,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      );

  static Widget primaryButton({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    AppButtonVariant variant = AppButtonVariant.primary,
  }) =>
      AppButton(
        label: label,
        icon: icon,
        variant: variant,
        onPressed: onPressed,
      );
}
