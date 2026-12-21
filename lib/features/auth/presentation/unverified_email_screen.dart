import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../data/account_service.dart';
import 'widgets/auth_status.dart';

/// RD-72d: email chưa xác minh, nhắc lại trong lúc dùng ứng dụng.
class UnverifiedEmailScreen extends StatefulWidget {
  const UnverifiedEmailScreen({
    super.key,
    required this.email,
    required this.service,
    this.onBackToVerification,
    this.onBack,
    this.onLogin,
    this.onOpenMail,
  });

  final String email;
  final LocalAccountService service;
  final VoidCallback? onBackToVerification;
  final VoidCallback? onBack;
  final VoidCallback? onLogin;
  final VoidCallback? onOpenMail;

  @override
  State<UnverifiedEmailScreen> createState() => _UnverifiedEmailScreenState();
}

class _UnverifiedEmailScreenState extends State<UnverifiedEmailScreen> {
  bool _sending = false;
  String? _feedback;

  Future<void> _resend() async {
    setState(() {
      _sending = true;
      _feedback = null;
    });
    final outcome = await widget.service.sendVerification(widget.email);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _feedback = outcome == SendOutcome.sent ? L10n.authResendSuccess : L10n.authResendFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
          color: AppColors.primary,
          tooltip: L10n.back,
        ),
        title: const Text(L10n.authVerifyTitle),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.surface.withValues(alpha: 0),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(
              color: AppColors.warningContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, size: 22, color: AppColors.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        L10n.authUnverifiedBanner(widget.email),
                        style: AppTypography.bodySm.copyWith(height: 22 / 14, color: AppColors.onWarningContainer),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    key: const Key('unverified-resend'),
                    onPressed: _sending ? null : _resend,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.warning,
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
                    ),
                    child: Text(_sending ? L10n.authSending : L10n.settingsResendEmail),
                  ),
                ),
                if (_feedback != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      _feedback!,
                      style: AppTypography.label.copyWith(color: AppColors.onWarningContainer),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AuthPrimaryButton(label: L10n.authReviewVerifyMail, onPressed: widget.onBackToVerification),
          if (widget.onOpenMail != null)
            AuthTextButton(label: L10n.authOpenMail, onPressed: widget.onOpenMail, icon: Icons.mail_outline),
          const SizedBox(height: 2),
          AuthTextButton(label: L10n.authBackToLogin, onPressed: widget.onLogin),
          const SizedBox(height: 12),
          Text(
            L10n.authStillUsable,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
