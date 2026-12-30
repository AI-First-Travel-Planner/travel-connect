import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_repository.dart';
import 'widgets/auth_field.dart';
import 'widgets/auth_hero.dart';
import 'widgets/auth_status.dart';

/// RD-72e và RD-72g dùng cùng phản hồi cho mọi trạng thái tài khoản.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.repository,
    this.initialEmail = '',
    this.onBack,
    this.onLogin,
    this.onOpenMail,
  });

  /// Gửi yêu cầu đặt lại mật khẩu qua backend (`account-api.md` §2.5).
  final AuthRepository repository;
  final String initialEmail;
  final VoidCallback? onBack;
  final VoidCallback? onLogin;
  final VoidCallback? onOpenMail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late final _email = TextEditingController(text: widget.initialEmail);
  String? _emailError;
  String _message = '';
  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final email = _email.text.trim().toLowerCase();
    final formatError = email.isEmpty
        ? L10n.authForgotEmailRequired
        : !_emailPattern.hasMatch(email)
            ? L10n.authEmailInvalid
            : null;
    setState(() {
      _emailError = formatError;
      _message = '';
    });
    if (formatError != null) return;

    setState(() => _sending = true);
    final result = await widget.repository.requestPasswordReset(email);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = switch (result) {
        Ok() || Err(failure: ApiFailure(code: 'ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE')) => true,
        Err() => false,
      };
      if (_sent) {
        _email.text = email;
      } else {
        _message = L10n.authSendFailed;
      }
    });
  }

  void _resend() {
    setState(() => _sent = false);
    _send();
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return AuthStatusPage(
        onBack: widget.onLogin,
        icon: Icons.send_outlined,
        title: L10n.authCheckInbox,
        message: Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: L10n.authLinkSentPrefix),
              TextSpan(
                text: _email.text.trim(),
                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const TextSpan(text: L10n.authLinkSentSuffix),
            ],
          ),
        ),
        footer: [
          AuthPrimaryButton(label: L10n.authBackToLogin, onPressed: widget.onLogin),
          AuthTextButton(label: L10n.authResend, onPressed: _resend),
          if (widget.onOpenMail != null)
            AuthTextButton(label: L10n.authOpenMail, onPressed: widget.onOpenMail, icon: Icons.mail_outline),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Stack(
              children: [
                const AuthHero(title: L10n.authForgotTitle),
                Positioned(
                  left: 4,
                  top: MediaQuery.paddingOf(context).top + 4,
                  child: IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back),
                    color: AppColors.primary,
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
                    Text(
                      L10n.authForgotGuide,
                      style: AppTypography.body.copyWith(height: 22 / 16, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    AuthField(
                      label: L10n.authEmail,
                      controller: _email,
                      icon: Icons.mail_outline,
                      hint: L10n.authForgotEmailHint,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      error: _emailError,
                      onSubmitted: (_) => _send(),
                      onChanged: (_) {
                        if (_emailError != null || _message.isNotEmpty) {
                          setState(() {
                            _emailError = null;
                            _message = '';
                          });
                        }
                      },
                    ),
                    if (_message.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.error_outline, size: 20, color: AppColors.error),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _message,
                                style: AppTypography.bodySm.copyWith(color: AppColors.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    AuthPrimaryButton(label: L10n.authSendLink, onPressed: _send, busy: _sending),
                    const SizedBox(height: 2),
                    AuthTextButton(label: L10n.authBackToLogin, onPressed: widget.onLogin),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
