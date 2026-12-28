import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_mascot.dart';
import '../data/rd09_data.dart';

abstract final class Rd09Style {
  static Color toneBackground(String tone) => switch (tone) {
        'a' => AppAvatarColors.avatarA,
        'b' => AppAvatarColors.avatarB,
        _ => AppAvatarColors.avatarC,
      };

  static Color toneForeground(String tone) => switch (tone) {
        'a' => AppAvatarColors.onAvatarA,
        'b' => AppAvatarColors.onAvatarB,
        _ => AppAvatarColors.onAvatarC,
      };

  static Widget avatar(Rd09Author author, {double size = 44, bool isMe = false}) {
    if (isMe || author.name == Rd09Data.me.name) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: AppMascot(size: size * 0.9),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: toneBackground(author.tone), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        author.initials,
        style: (size <= 34
                ? AppTypography.captionSm
                : size >= 90
                    ? AppTypography.headline
                    : AppTypography.bodyMd)
            .copyWith(
          color: toneForeground(author.tone),
          fontWeight: FontWeight.w700,
        ),
        maxLines: 1,
      ),
    );
  }

  static Widget actionButton({
    required IconData icon,
    required String label,
    required String semanticLabel,
    required VoidCallback? onPressed,
    bool selected = false,
    bool selectedColorIsError = true,
    String? count,
    bool trailingSpacer = false,
  }) =>
      Semantics(
        button: true,
        label: semanticLabel,
        selected: selected,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin, minWidth: AppSize.touchMin),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 25,
                      color: selected
                          ? (selectedColorIsError ? AppColors.error : AppColors.primary)
                          : AppColors.textSecondary,
                    ),
                    if (count != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        count,
                        style: AppTypography.bodyMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? (selectedColorIsError ? AppColors.error : AppColors.primary)
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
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
                    style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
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
            IconButton(
              onPressed: onClose,
              icon: Icon(Icons.close, color: AppColors.textPrimary),
              tooltip: L10n.close,
            ),
          ],
        ),
      );
}
