import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../design_system/tokens/app_overlay.dart';
import '../design_system/tokens/app_typography.dart';
import '../theme/app_spacing.dart';

import 'app_button.dart';
export 'app_button.dart';

/// Khung đầu màn con (.c64 header trong prototype): nút quay lại + tiêu đề.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.title, this.onBack, this.trailing, this.subtitle});

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
      child: Row(
        children: [
          if (onBack != null)
            AppIconButton(icon: Icons.arrow_back, label: 'Quay lại', onPressed: onBack)
          else
            const SizedBox(width: AppSize.touchMin),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTypography.titleSm, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (subtitle != null) Text(subtitle!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Bố cục chung của một hàng trong thẻ nhóm: icon trái, tiêu đề giãn hết
/// phần còn lại, các nút bên phải xếp sát lề phải theo đúng thứ tự.
class AppRowLayout extends StatelessWidget {
  const AppRowLayout({
    super.key,
    this.icon,
    this.iconColor,
    required this.title,
    this.trailing = const [],
    this.onTap,
  });

  final IconData? icon;
  final Color? iconColor;
  final Widget title;
  final List<Widget> trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppMetrics.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppMetrics.icon, color: iconColor ?? AppColors.textSecondary),
                const SizedBox(width: AppSpace.s3),
              ],
              Expanded(child: title),
              if (trailing.isNotEmpty) ...[
                const SizedBox(width: AppSpace.s2),
                for (var i = 0; i < trailing.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpace.s1),
                  trailing[i],
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Nút tròn 48dp (.iconbtn).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.selected = false,
    this.onSurface = false,
    this.filled = false,
    this.badge = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  /// Chữ trắng trên nền xanh (đầu trang của Trang chủ).
  final bool onSurface;
  final bool filled;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final color = onSurface ? AppColors.onPrimary : (selected ? AppColors.primary : AppColors.textPrimary);
    return Semantics(
      button: true,
      label: label,
      selected: selected,
      child: SizedBox(
        width: AppSize.touchMin,
        height: AppSize.touchMin,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Material(
              color: filled ? AppColors.surface : AppOverlay.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: AppSize.touchMin,
                  height: AppSize.touchMin,
                  child: Icon(icon, size: AppMetrics.icon, color: onPressed == null ? AppColors.textMuted : color),
                ),
              ),
            ),
            if (badge)
              Positioned(
                right: 10,
                top: 9,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: onSurface ? AppColors.primary : AppColors.background, spreadRadius: 2)],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Hàng có công tắc: bấm cả hàng là đổi trạng thái, công tắc cập nhật theo.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppRowLayout(
      icon: icon,
      onTap: () => onChanged(!value),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
          if (subtitle != null)
            Text(subtitle!, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
      trailing: [Switch(value: value, onChanged: onChanged)],
    );
  }
}

/// Nhãn trạng thái nhỏ (.status): planned / going / warn / fail.
enum AppStatusTone { neutral, planned, going, warn, fail }

class AppStatusChip extends StatelessWidget {
  const AppStatusChip({super.key, required this.label, this.tone = AppStatusTone.neutral, this.icon});

  final String label;
  final AppStatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      AppStatusTone.neutral => (AppColors.surfaceVariant, AppColors.textSecondary),
      AppStatusTone.planned => (AppColors.surfaceVariant, AppColors.primary),
      AppStatusTone.going => (AppColors.success, AppColors.onPrimary),
      AppStatusTone.warn => (AppColors.warningContainer, AppColors.onWarningContainer),
      AppStatusTone.fail => (AppColors.error, AppColors.onPrimary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 6)],
          Text(label, style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}

/// Dải thông báo (.banner).
enum AppBannerTone { info, warning, error, success }

class AppBanner extends StatelessWidget {
  const AppBanner({super.key, required this.text, this.tone = AppBannerTone.info, this.action});

  final String text;
  final AppBannerTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (tone) {
      AppBannerTone.info => (AppColors.surfaceVariant, AppColors.textPrimary, Icons.info_outline),
      AppBannerTone.warning => (AppColors.warningContainer, AppColors.onWarningContainer, Icons.warning_amber_rounded),
      AppBannerTone.error => (AppColors.error, AppColors.onPrimary, Icons.error_outline),
      AppBannerTone.success => (AppColors.success, AppColors.onPrimary, Icons.check_circle_outline),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: AppTypography.bodySm.copyWith(color: fg))),
          if (action != null) ...[const SizedBox(width: 8), action!],
        ],
      ),
    );
  }
}

/// Ô nhập theo `.field` / `.fbox`.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.child,
    this.help,
    this.error,
    this.childReadsLabel = false,
  });

  final String label;
  final Widget child;
  final String? help;
  final String? error;

  /// [child] đã mang tên này cho trình đọc màn hình: chữ ở trên không đọc thêm lần nữa.
  final bool childReadsLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(excluding: childReadsLabel, child: Text(label, style: AppTypography.label)),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: AppMetrics.field),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: error != null ? AppColors.error : AppColors.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: child,
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Row(children: [
            Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.error),
            const SizedBox(width: 6),
            Expanded(child: Text(error!, style: AppTypography.bodySm.copyWith(color: AppColors.error))),
          ]),
        ] else if (help != null) ...[
          const SizedBox(height: 6),
          Text(help!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        ],
      ],
    );
  }
}

/// Chip chọn được (.chip), dùng aria-pressed của prototype = [selected].
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    this.onPressed,
    this.icon,
    this.leading,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.primary : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.surfaceVariant : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: selected ? AppColors.primary : AppColors.border, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 8)]
                  else if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
                  Flexible(
                    child: Text(
                      label,
                      style: AppTypography.bodySm.copyWith(
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: fg,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[const SizedBox(width: 8), trailing!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tiêu đề mục (.sec).
class AppSection extends StatelessWidget {
  const AppSection({super.key, required this.title, this.sub, this.action});

  final String title;
  final String? sub;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(sub!, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                  ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Tấm trượt dưới (.osheet / .sheet).
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required Widget child,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    // Đệm theo bàn phím bằng context của tấm: dùng context của màn gọi thì tấm không dựng lại khi bàn phím đóng, mở,
    // để lại khoảng trống hoặc bị che (BUG-065).
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
      child: child,
    ),
  );
}

/// Hộp thoại xác nhận (.dialog).
Future<bool?> showAppDialog({
  required BuildContext context,
  required String title,
  String? message,
  String cancel = 'Huỷ',
  String confirm = 'Đồng ý',
  bool destructive = false,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: AppTypography.titleMd),
      content: message == null ? null : Text(message, style: AppTypography.bodySm),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actions: [
        AppButton(label: cancel, variant: AppButtonVariant.text, onPressed: () => Navigator.pop(ctx, false)),
        AppButton(
          label: confirm,
          variant: destructive ? AppButtonVariant.destructive : AppButtonVariant.primary,
          onPressed: () => Navigator.pop(ctx, true),
        ),
      ],
    ),
  );
}



