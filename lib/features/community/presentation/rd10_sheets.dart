import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/rd10_data.dart';
import 'rd09_style.dart';
import '../../../core/theme/app_spacing.dart';

abstract final class Rd10Sheets {
  static Future<void> openUse({
    required BuildContext context,
    required Rd10SharedTrip trip,
    required bool copied,
    required VoidCallback onCopy,
    required VoidCallback onOpenCopied,
    required VoidCallback onAskAi,
  }) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: AppColors.surface,
        builder: (ctx) => Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
            boxShadow: AppShadows.sheet,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Rd09Style.sheetHeader(L10n.rd10UseTitle, subtitle: trip.title, onClose: () => Navigator.pop(ctx)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
                  child: Column(
                    children: [
                      _Choice(
                        icon: copied ? Icons.check_circle_outline : Icons.content_copy_outlined,
                        filled: false,
                        title: copied ? L10n.rd10OpenCopied : L10n.rd10CopyWhole,
                        subtitle: copied ? L10n.rd10OpenCopiedSub : L10n.rd10CopyWholeSub,
                        onTap: () {
                          Navigator.pop(ctx);
                          if (copied) {
                            onOpenCopied();
                          } else {
                            onCopy();
                          }
                        },
                      ),
                      const SizedBox(height: AppSpace.s2),
                      _Choice(
                        icon: Icons.auto_awesome,
                        filled: true,
                        title: L10n.rd10AskAi,
                        subtitle: L10n.rd10AskAiSub,
                        onTap: () {
                          Navigator.pop(ctx);
                          onAskAi();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  static Future<void> openMenu({
    required BuildContext context,
    required Rd10SharedTrip trip,
    required VoidCallback onHideTrip,
    required VoidCallback onHideAuthor,
    required VoidCallback onReport,
  }) =>
      showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        backgroundColor: AppColors.surface,
        builder: (ctx) => Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
            boxShadow: AppShadows.sheet,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s2),
                  child: Text(
                    L10n.rd09Options,
                    style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                  ),
                ),
                _menuRow(
                  icon: Icons.visibility_off_outlined,
                  label: L10n.rd10HideTrip,
                  onTap: () {
                    Navigator.pop(ctx);
                    onHideTrip();
                  },
                ),
                _menuRow(
                  icon: Icons.person_remove_outlined,
                  label: '${L10n.rd10HideAuthor} ${trip.author}',
                  onTap: () {
                    Navigator.pop(ctx);
                    onHideAuthor();
                  },
                ),
                _menuRow(
                  icon: Icons.flag_outlined,
                  label: L10n.rd10Report,
                  onTap: () {
                    Navigator.pop(ctx);
                    onReport();
                  },
                ),
                const SizedBox(height: AppSpace.s2),
              ],
            ),
          ),
        ),
      );

  static Future<bool?> confirmReport(BuildContext context, String author) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            L10n.rd09ReportPostTitle,
            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
          ),
          content: Text(
            L10n.rd09ReportPostBody(author),
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
          actions: [
            AppButton(label: L10n.cancel, variant: AppButtonVariant.text, onPressed: () => Navigator.pop(ctx, false)),
            AppButton(label: L10n.rd10Report, variant: AppButtonVariant.destructive, onPressed: () => Navigator.pop(ctx, true)),
          ],
        ),
      );

  static Widget _menuRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) =>
      Semantics(
        button: true,
        label: label,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin + 12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpace.s4),
                    Expanded(
                      child: Text(label, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.filled,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final bool filled;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: title,
        child: Material(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 88),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, AppSpace.s3, AppSpace.s4, AppSpace.s3),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: filled ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        icon,
                        size: 26,
                        color: filled ? AppColors.onPrimary : AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpace.s4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: AppTypography.bodyLg.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
