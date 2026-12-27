import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../data/rd13_data.dart';

abstract final class Rd13Style {
  static const double radiusCard = 28;
  static const double radiusTile = 20;
  static const double rowMinHeight = 76;

  static const Color avatarA = AppAvatarColors.avatarA;
  static const Color onAvatarA = AppAvatarColors.onAvatarA;
  static const Color avatarB = AppAvatarColors.avatarB;
  static const Color onAvatarB = AppAvatarColors.onAvatarB;
  static const Color avatarC = AppAvatarColors.avatarC;
  static const Color onAvatarC = AppAvatarColors.onAvatarC;

  static BoxDecoration card({Color? color, List<BoxShadow>? shadows}) => BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(radiusCard),
        boxShadow: shadows,
      );

  static BoxDecoration sheetBox() => BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      );

  static Widget sheetHandle() => Center(
        child: Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(top: AppSpace.s2, bottom: AppSpace.s1),
          decoration: BoxDecoration(
            color: AppColors.border.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      );

  static Widget sheetHeader(String title, {String? subtitle, required VoidCallback onClose}) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s2, AppSpace.s2),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ],
              ),
            ),
            AppIconButton(icon: Icons.close, label: L10n.rd13Close, onPressed: onClose),
          ],
        ),
      );

  static Widget searchField({
    required TextEditingController controller,
    required String hint,
    required ValueChanged<String> onChanged,
    bool autofocus = false,
    int? maxLength,
    Color? background,
  }) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s1),
        child: TextField(
          controller: controller,
          autofocus: autofocus,
          maxLength: maxLength,
          buildCounter: maxLength == null
              ? null
              : (_, {required currentLength, required isFocused, required maxLength}) => null,
          style: AppTypography.body.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
            hintText: hint,
            hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
            filled: true,
            fillColor: background ?? AppColors.surfaceVariant,
            contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpace.s4 + 2),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: onChanged,
        ),
      );

  static Widget avatar(String name, {int index = 0, double size = 44, bool isSelf = false}) {
    if (isSelf || name == 'Bạn') {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(size / 2),
        ),
        child: Icon(Icons.person, size: size * 0.6, color: AppColors.onPrimary),
      );
    }
    final bg = switch (index % 3) {
      0 => avatarA,
      1 => avatarB,
      _ => avatarC,
    };
    final fg = switch (index % 3) {
      0 => onAvatarA,
      1 => onAvatarB,
      _ => onAvatarC,
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size / 2)),
      alignment: Alignment.center,
      child: Text(
        Rd13Data.initials(name),
        style: AppTypography.bodySm.copyWith(color: fg, fontWeight: FontWeight.w700),
        maxLines: 1,
        overflow: TextOverflow.clip,
      ),
    );
  }

  static Widget placeThumb(String name, {double size = 64, IconData fallback = Icons.place_outlined}) {
    final photo = Rd13Data.photoFor(name);
    if (photo.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSpace.s3),
        child: PlacePhoto(name: photo),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpace.s3),
      ),
      alignment: Alignment.center,
      child: Icon(fallback, color: AppColors.primary, size: size * 0.45),
    );
  }

  static Widget emptyState(String title, String hint, {MascotMood mood = MascotMood.hi}) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s6, AppSpace.s5, AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppMascot(mood: mood, size: 96),
            const SizedBox(height: AppSpace.s3),
            Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary), textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.s2),
            Text(hint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
          ],
        ),
      );

  static Widget subNav(List<(String label, String key, bool active, bool alert)> items, ValueChanged<String> onTap) {
    return Material(
      color: AppColors.surface,
      child: Row(
        children: [
          for (final (label, key, active, alert) in items) ...[
            Expanded(
              child: Builder(
                builder: (ctx) => Semantics(
                  button: true,
                  selected: active,
                  child: Material(
                    color: AppColors.surface.withValues(alpha: 0),
                    child: InkWell(
                      onTap: () => onTap(key),
                      child: SizedBox(
                        height: AppSize.touchMin,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    label,
                                    maxLines: 1,
                                    style: AppTypography.bodySm.copyWith(
                                      color: active ? AppColors.primary : AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (alert) ...[
                                    const SizedBox(width: AppSpace.s1),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (active)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: SizedBox(height: 3, child: ColoredBox(color: AppColors.primary)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static void toast(BuildContext context, String text) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text)));
  }
}
