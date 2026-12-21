import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/result/result.dart';
import '../domain/auth_repository.dart';
import 'widgets/auth_status.dart';

/// RD-72: kiểm tra hộp thư sau khi đăng ký, gửi lại email xác minh.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    required this.email,
    required this.repository,
    this.hasSession = true,
    this.onContinue,
    this.onBackToLogin,
    this.onOpenMail,
  });

  final String email;
  final bool hasSession;
  /// Gửi lại thư xác minh qua backend (`account-api.md` §2.4).
  final AuthRepository repository;
  final VoidCallback? onContinue;
  final VoidCallback? onBackToLogin;
  final VoidCallback? onOpenMail;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

enum _Resend { idle, sending, sent, failed }

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  _Resend _status = _Resend.idle;

  Future<void> _resend() async {
    if (!widget.hasSession) {
      // Staging chưa có API gửi lại thư khi không có phiên.
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.authInboxHelp)));
      return;
    }
    setState(() => _status = _Resend.sending);
    final sent = await widget.repository.resendVerificationEmail() is Ok<DateTime>;
    if (!mounted) return;
    setState(() => _status = sent ? _Resend.sent : _Resend.failed);
  }

  @override
  Widget build(BuildContext context) {
    return AuthStatusPage(
      onBack: widget.onBackToLogin,
      icon: Icons.send_outlined,
      title: L10n.authCheckInbox,
      message: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: L10n.authVerifySentPrefix),
            TextSpan(
              text: widget.email,
              style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const TextSpan(text: L10n.authVerifySentSuffix),
          ],
        ),
      ),
      footer: [
        AuthPrimaryButton(label: L10n.authContinue, onPressed: widget.onContinue),
        AuthTextButton(
          key: const Key('resend-verification'),
          label: switch (_status) {
            _Resend.sent => L10n.authResendSuccess,
            _Resend.failed => L10n.authResendFailed,
            _ => L10n.authResendVerification,
          },
          onPressed: _resend,
          busy: _status == _Resend.sending,
        ),
        if (widget.onOpenMail != null)
          AuthTextButton(label: L10n.authOpenMail, onPressed: widget.onOpenMail, icon: Icons.mail_outline),
      ],
    );
  }
}
