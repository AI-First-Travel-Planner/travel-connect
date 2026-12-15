import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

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
                Text(title, style: const TextStyle(fontSize: 20, height: 1.35, fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
                if (subtitle != null) Text(subtitle!, style: AppText.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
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
    final color = onSurface ? Colors.white : (selected ? AppColors.primary : AppColors.textPrimary);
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
              color: filled ? AppColors.surface : Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: AppSize.touchMin,
                  height: AppSize.touchMin,
                  child: Icon(icon, size: AppSize.icon, color: onPressed == null ? AppColors.textMuted : color),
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
      AppStatusTone.neutral => (AppColors.surfaceVariant, AppColors.ink700),
      AppStatusTone.planned => (AppColors.primaryContainer, AppColors.onPrimaryContainer),
      AppStatusTone.going => (AppColors.successContainer, AppColors.onSuccessContainer),
      AppStatusTone.warn => (AppColors.warningContainer, AppColors.onWarningContainer),
      AppStatusTone.fail => (AppColors.errorContainer, AppColors.onErrorContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 6)],
          Text(label, style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: fg)),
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
      AppBannerTone.info => (AppColors.primaryContainer, AppColors.textPrimary, Icons.info_outline),
      AppBannerTone.warning => (AppColors.warningContainer, AppColors.onWarningContainer, Icons.warning_amber_rounded),
      AppBannerTone.error => (AppColors.errorContainer, AppColors.onErrorContainer, Icons.error_outline),
      AppBannerTone.success => (AppColors.successContainer, AppColors.onSuccessContainer, Icons.check_circle_outline),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: AppText.bodySm.copyWith(color: fg))),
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
  });

  final String label;
  final Widget child;
  final String? help;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: AppSize.field),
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
            const Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.error),
            const SizedBox(width: 6),
            Expanded(child: Text(error!, style: AppText.bodySm.copyWith(color: AppColors.error))),
          ]),
        ] else if (help != null) ...[
          const SizedBox(height: 6),
          Text(help!, style: AppText.bodySm.copyWith(color: AppColors.textSecondary)),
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
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.onPrimaryContainer : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primaryContainer : AppColors.surface,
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
                      style: AppText.bodySm.copyWith(
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: fg,
                      ),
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
                Text(title, style: const TextStyle(fontSize: 20, height: 1.35, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(sub!, style: AppText.bodySm.copyWith(fontSize: 13, color: AppColors.textSecondary)),
                  ),
              ],
            ),
          ),
          if (action != null) action!,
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
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
      title: Text(title, style: AppText.titleMd),
      content: message == null ? null : Text(message, style: AppText.bodySm),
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



