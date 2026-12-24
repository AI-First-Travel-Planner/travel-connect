import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';

/// Các tấm, menu nổi và widget phụ của RD-63, tách khỏi thân màn lịch từng ngày.
abstract final class Rd63Sheets {
  static Future<T?> open<T>(BuildContext context, Widget child) => showAppSheet<T>(
        context: context,
        child: child,
      );

  static Future<bool?> confirmDeleteStop(BuildContext context, String name) => showAppDialog(
        context: context,
        title: L10n.deleteActivity,
        message: L10n.deleteActivityBody,
        cancel: L10n.cancel,
        confirm: L10n.delete,
        destructive: true,
      );

  static Future<bool?> confirmDeleteDay(BuildContext context, String name, int count) => showAppDialog(
        context: context,
        title: '$name?',
        message: '$count ${L10n.activities} ${L10n.deleteDayBody}',
        cancel: L10n.cancel,
        confirm: L10n.delete,
        destructive: true,
      );
}

class Rd63WarningBox extends StatelessWidget {
  const Rd63WarningBox({super.key, required this.warnings});

  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    if (warnings.isEmpty) return const SizedBox.shrink();
    return Container(
      key: const ValueKey('warn63'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s2),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final w in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, size: 17, color: AppColors.warning),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      w,
                      style: AppTypography.captionSm.copyWith(
                        color: AppColors.onWarningContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class Rd63PopAction extends StatelessWidget {
  const Rd63PopAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.danger = false,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final bool danger;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final fg = !enabled
        ? AppColors.textMuted
        : danger
            ? AppColors.error
            : selected
                ? AppColors.primary
                : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s1),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppMetrics.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.all(AppSpace.s1),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: fg),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(child: Text(label, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: fg))),
              if (selected) ...[
                Icon(Icons.check, size: 18, color: AppColors.primary),
                const SizedBox(width: AppSpace.s2),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class Rd63SheetHeader extends StatelessWidget {
  const Rd63SheetHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (subtitle != null)
                Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: L10n.close,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}
