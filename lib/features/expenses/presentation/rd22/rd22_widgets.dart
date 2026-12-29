import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../data/expense_models.dart';

abstract final class Rd22Widgets {
  static BoxDecoration card() => BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.card,
      );

  static Widget groupIcon(int group, {double size = 44}) {
    final color = AppExpenseColors.values[rd22GroupIconColorIndex(group)];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.lg - 2),
      ),
      child: Icon(
        rd22GroupIcons[group],
        size: size * 0.5,
        color: AppColors.onPrimary,
      ),
    );
  }

  static Widget avatar(Rd22Member member, {double size = 32}) {
    if (member.photo != null) {
      return InitialsAvatar(name: member.name, size: size, photo: member.photo);
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        InitialsAvatar.letterOf(member.name),
        style: AppTypography.bodySm.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.onPrimaryContainer,
        ),
      ),
    );
  }

  static Widget sheetHeader(String title, {String? subtitle, required VoidCallback onClose}) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary)),
              if (subtitle != null && subtitle.isNotEmpty) ...[
                const SizedBox(height: AppSpace.s1),
                Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ],
          ),
        ),
        AppIconButton(icon: Icons.close, label: L10n.close, onPressed: onClose),
      ],
    );
  }

  static Widget sheet({
    required BuildContext context,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        boxShadow: AppShadows.sheet,
      ),
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sheetHeader(title, subtitle: subtitle, onClose: () => Navigator.pop(context)),
          Flexible(child: SingleChildScrollView(child: child)),
        ],
      ),
    );
  }

  static Widget sectionTitle(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s5, AppSpace.s1, AppSpace.s2),
        child: Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
      );

  static Widget emptyState({
    required MascotMood mood,
    required String title,
    String? body,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s6, AppSpace.s6, AppSpace.s6, AppSpace.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppMascot(size: 112, mood: mood),
          const SizedBox(height: AppSpace.s3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
          ),
          if (body != null && body.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s2),
            Text(
              body,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  static Widget progressBar(double ratio, Color color) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm + 1),
      child: Container(
        height: 10,
        color: AppColors.primaryContainer,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: ratio.clamp(0.0, 1.0),
            child: Container(color: color),
          ),
        ),
      ),
    );
  }

  static Widget sheetRow({
    required Widget leading,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool selected = false,
  }) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
            child: Row(
              children: [
                leading,
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                      if (subtitle != null && subtitle.isNotEmpty)
                        Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (trailing != null) trailing
                else if (selected) Icon(Icons.check, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> popMenu({
    required BuildContext context,
    required List<(IconData, String, VoidCallback)> items,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: L10n.close,
      barrierColor: AppColors.textPrimary.withValues(alpha: 0.16),
      pageBuilder: (ctx, _, _) => Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s6 + AppSpace.s4, AppSpace.s3, 0),
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            elevation: 8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in items)
                  InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      item.$3();
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
                        child: Row(
                          children: [
                            Icon(item.$1, size: 20, color: AppColors.primary),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Text(
                                item.$2,
                                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget expenseRow({
    required Trip trip,
    required Rd22Draft expense,
    required List<Rd22Member> members,
    required VoidCallback onTap,
  }) {
    final group = expense.group;
    return Material(
      color: AppColors.surface.withValues(alpha: 0),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s2, AppSpace.s4, AppSpace.s2),
            child: Row(
              children: [
                group == null
                    ? Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppRadius.lg - 2),
                        ),
                        child: Icon(Icons.receipt_long_outlined, color: AppColors.textSecondary),
                      )
                    : Rd22Widgets.groupIcon(group),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Rd22Format.displayNote(trip, expense),
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpace.s1),
                      Text(
                        Rd22Format.subtitle(trip, expense, members),
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Text(
                  money(expense.amount),
                  style: AppTypography.money.copyWith(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
