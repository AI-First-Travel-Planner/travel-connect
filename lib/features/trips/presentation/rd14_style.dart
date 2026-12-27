import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';

abstract final class Rd14Style {
  static Future<void> sheet({
    required BuildContext context,
    required Widget child,
  }) =>
      showAppSheet<void>(
        context: context,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
              boxShadow: AppShadows.sheet,
            ),
            child: SingleChildScrollView(child: child),
          ),
        ),
      );

  static Widget sheetHeader(String title, {String? subtitle, required VoidCallback onClose}) =>         Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s3, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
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

  static Widget note(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s3, 0),
        child: Text(
          text,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
      );

  static Widget row({required String title, required String subtitle, required VoidCallback onTap}) =>
      Semantics(
        button: true,
        label: title,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s3, AppSpace.s2),
                child: Row(
                  children: [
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
                            maxLines: 2,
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

  static Widget twoButtons({
    required String left,
    required VoidCallback onLeft,
    IconData? leftIcon,
    required String right,
    required VoidCallback onRight,
    IconData? rightIcon,
  }) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s3, 0),
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                label: left,
                icon: leftIcon,
                variant: AppButtonVariant.tonal,
                onPressed: onLeft,
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            Expanded(
              child: AppButton(
                label: right,
                icon: rightIcon,
                onPressed: onRight,
              ),
            ),
          ],
        ),
      );

  static Widget toggleList({
    required List<(String key, String title, String subtitle, bool value)> items,
    required ValueChanged<String> onChanged,
  }) =>
      Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: AppColors.surfaceVariant),
            _ToggleRow(
              title: items[i].$2,
              subtitle: items[i].$3,
              value: items[i].$4,
              onChanged: (_) => onChanged(items[i].$1),
            ),
          ],
        ],
      );

  static Future<void> pillMenu({
    required BuildContext context,
    required Offset anchor,
    required List<(IconData icon, String label, VoidCallback onTap)> items,
  }) {
    final scrimColor = AppColors.textPrimary.withValues(alpha: 0.56);
    return showDialog<void>(
      context: context,
      barrierColor: scrimColor,
      barrierDismissible: true,
      builder: (ctx) {
        final overlay = Overlay.of(ctx).context;
        final overlayBox = overlay.findRenderObject() as RenderBox;
        final size = overlayBox.size;
        const margin = AppSpace.s2;
        const gap = AppSpace.s1;
        return CustomSingleChildLayout(
          delegate: _Rd14MenuDelegate(anchor: anchor, screen: size, margin: margin, gap: gap),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: gap),
                _Pill(
                  icon: items[i].$1,
                  label: items[i].$2,
                  onTap: () {
                    Navigator.pop(ctx);
                    items[i].$3();
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static Offset anchorOf(BuildContext context) {
    final box = context.findRenderObject() as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    return box.localToGlobal(Offset.zero, ancestor: overlay);
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: value,
        label: title,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: () => onChanged(!value),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
                child: Row(
                  children: [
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
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Switch(value: value, onChanged: onChanged),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _Rd14MenuDelegate extends SingleChildLayoutDelegate {
  const _Rd14MenuDelegate({
    required this.anchor,
    required this.screen,
    required this.margin,
    required this.gap,
  });

  final Offset anchor;
  final Size screen;
  final double margin;
  final double gap;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => BoxConstraints(
        minWidth: 0,
        maxWidth: screen.width - 2 * margin,
        minHeight: 0,
        maxHeight: screen.height - 2 * margin,
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = size.width - margin - childSize.width;
    final maxTop = size.height - margin - childSize.height;
    final left = (anchor.dx + gap - childSize.width).clamp(margin, maxLeft);
    final below = anchor.dy + gap;
    final above = anchor.dy - gap - childSize.height;
    final top = below > maxTop && above >= margin ? above : below;
    return Offset(left, top.clamp(margin, maxTop));
  }

  @override
  bool shouldRelayout(covariant _Rd14MenuDelegate oldDelegate) =>
      anchor != oldDelegate.anchor || screen != oldDelegate.screen;
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Material(
            color: AppColors.surface,
            elevation: AppElevation.dialog,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s4, AppSpace.s1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.surfaceVariant,
                      child: Icon(icon, size: 22, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpace.s2),
                    Flexible(
                      child: Text(
                        label,
                        style: AppTypography.label.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
