import 'package:flutter/material.dart';

import '../../../../core/l10n/strings.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';

/// Trang trạng thái của RD-72: biểu tượng tròn, tiêu đề, đoạn giải thích và
/// nhóm nút ở đáy (theo `.v72` của prototype).
class AuthStatusPage extends StatelessWidget {
  const AuthStatusPage({
    super.key,
    this.onBack,
    this.backIcon = Icons.arrow_back,
    this.backTooltip = 'Quay lại',
    required this.icon,
    this.iconColor,
    required this.title,
    required this.message,
    required this.footer,
  });

  final VoidCallback? onBack;
  final IconData backIcon;
  final String backTooltip;
  final IconData icon;
  final Color? iconColor;
  final String title;
  final Widget message;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: AppSize.touchMin,
              child: Align(
                alignment: Alignment.centerLeft,
                child: onBack == null
                    ? null
                    : IconButton(
                        onPressed: onBack,
                        icon: Icon(backIcon),
                        color: AppColors.primary,
                        tooltip: backTooltip,
                      ),
              ),
            ),
            // Cả nội dung lẫn nhóm nút cuộn chung: màn bị co (bàn phím mở, chữ lớn) thì nút trôi
            // xuống sau câu hướng dẫn thay vì đè lên nó. Đủ chỗ thì nút vẫn nằm sát đáy.
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
                            child: Column(
                              children: [
                                ExcludeSemantics(
                                  child: Container(
                                    width: 112,
                                    height: 112,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(icon, size: 52, color: iconColor ?? AppColors.primary),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.titleLg.copyWith(height: 32 / 24, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 12),
                                DefaultTextStyle(
                                  style: AppTypography.body.copyWith(height: 25 / 16, color: AppColors.textSecondary),
                                  textAlign: TextAlign.center,
                                  child: message,
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final item in footer) ...[item, const SizedBox(height: 2)],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nút chính của luồng xác thực: cao 56, bo 18, đổ bóng như RD-71.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({super.key, required this.label, this.onPressed, this.busy = false});

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withValues(alpha: 0.6), offset: const Offset(0, 8), blurRadius: 18, spreadRadius: -8),
          ],
        ),
        child: FilledButton(
          onPressed: busy ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
            disabledForegroundColor: AppColors.onPrimary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            elevation: 0,
            textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
          ),
          child: busy
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.onPrimary)),
                    SizedBox(width: 10),
                    Flexible(child: Text(L10n.authSending, overflow: TextOverflow.ellipsis)),
                  ],
                )
              : Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

/// Nút chữ (gửi lại, mở email, về đăng nhập).
class AuthTextButton extends StatelessWidget {
  const AuthTextButton({super.key, required this.label, this.onPressed, this.icon, this.busy = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextButton(
        onPressed: busy ? null : onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy)
              const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            else if (icon != null)
              Icon(icon, size: 20),
            if (busy || icon != null) const SizedBox(width: 8),
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}
