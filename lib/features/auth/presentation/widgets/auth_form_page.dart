import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';

/// Khung form của RD-71: đầu trang có La Cà, các ô nhập rồi tới nút.
class AuthFormPage extends StatelessWidget {
  const AuthFormPage({
    super.key,
    required this.hero,
    required this.onBack,
    required this.fields,
    required this.actions,
    this.backLocked = false,
  });

  final Widget hero;
  final VoidCallback? onBack;
  final List<Widget> fields;
  final List<Widget> actions;

  /// Nút quay lại vẫn hiện nhưng không bấm được.
  final bool backLocked;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            hero,
            if (onBack != null)
              Positioned(
                left: 4,
                top: MediaQuery.paddingOf(context).top + 4,
                child: IconButton(
                  onPressed: backLocked ? null : onBack,
                  icon: const Icon(Icons.arrow_back),
                  color: AppColors.textPrimary,
                  tooltip: L10n.back,
                ),
              ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final field in fields) ...[field, const SizedBox(height: 14)],
                const SizedBox(height: 2),
                ...actions,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Nút chính của form RD-71.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({super.key, required this.label, required this.onPressed, this.loading = false});

  final String label;
  final VoidCallback? onPressed;

  /// Đang chờ backend: hiện vòng chờ thay chữ, khoá bấm, giữ nguyên màu nút.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            if (loading || onPressed != null)
              BoxShadow(color: AppColors.primary.withValues(alpha: 0.6), offset: const Offset(0, 8), blurRadius: 18, spreadRadius: -8),
          ],
        ),
        child: FilledButton(
          onPressed: loading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            disabledBackgroundColor: loading ? AppColors.primary : AppColors.surfaceVariant,
            disabledForegroundColor: loading ? AppColors.onPrimary : AppColors.textMuted,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            elevation: 0,
            textStyle: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
          ),
          child: loading
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.onPrimary,
                    semanticsLabel: L10n.loading,
                  ),
                )
              : Text(label),
        ),
      ),
    );
  }
}
