import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_repository.dart';
import 'widgets/auth_field.dart';
import 'widgets/auth_hero.dart';
import 'widgets/auth_status.dart';

enum _ResetRequest { sent, failed, noAccount, googleAccount, unverified }

/// RD-72: quên mật khẩu. Chưa gửi thì hiện form email; gửi xong hiện trạng thái
/// "Đã gửi liên kết" với nút gửi lại.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.repository,
    this.initialEmail = '',
    this.onBack,
    this.onLogin,
    this.onGoogle,
    this.onOpenMail,
  });

  /// Gửi yêu cầu đặt lại mật khẩu qua backend (`account-api.md` §2.5).
  final AuthRepository repository;
  final String initialEmail;
  final VoidCallback? onBack;
  final VoidCallback? onLogin;
  final VoidCallback? onGoogle;
  final VoidCallback? onOpenMail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late final _email = TextEditingController(text: widget.initialEmail);
  String? _emailError;
  String _message = '';
  bool _googleHint = false;
  bool _unverifiedHint = false;
  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    final formatError = email.isEmpty
        ? L10n.authEmailRequired
        : !_emailPattern.hasMatch(email)
            ? L10n.authEmailInvalid
            : null;
    setState(() {
      _emailError = formatError;
      _message = '';
      _googleHint = false;
      _unverifiedHint = false;
    });
    if (formatError != null) return;

    setState(() => _sending = true);
    final result = _fromRepository(await widget.repository.requestPasswordReset(email.toLowerCase()));
    if (!mounted) return;
    setState(() {
      _sending = false;
      _googleHint = result == _ResetRequest.googleAccount;
      _unverifiedHint = result == _ResetRequest.unverified;
      switch (result) {
        case _ResetRequest.sent:
          _sent = true;
        case _ResetRequest.noAccount:
          _message = L10n.authNoAccountMessage;
        case _ResetRequest.googleAccount:
          _message = L10n.authGoogleNoPassword;
        case _ResetRequest.unverified:
          _message = L10n.authUnverifiedReset;
        case _ResetRequest.failed:
          _message = L10n.authSendFailed;
      }
    });
  }

  /// Ánh xạ kết quả backend (`account-api.md` §2.5) sang trạng thái màn hình.
  _ResetRequest _fromRepository(Result<bool> result) => switch (result) {
        Ok() => _ResetRequest.sent,
        Err(failure: ApiFailure(code: 'ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE', :final reason)) => switch (reason) {
            'not_found' => _ResetRequest.noAccount,
            'google_only' => _ResetRequest.googleAccount,
            'email_unverified' => _ResetRequest.unverified,
            _ => _ResetRequest.failed,
          },
        Err() => _ResetRequest.failed,
      };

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
        title: L10n.authLinkSent,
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
                      hint: L10n.authEmailHint,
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
                            _googleHint = false;
                            _unverifiedHint = false;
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
                          borderRadius: BorderRadius.circular(16),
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
                    if (_googleHint && widget.onGoogle != null) ...[
                      const SizedBox(height: 14),
                      AuthPrimaryButton(label: L10n.authContinueGoogle, onPressed: widget.onGoogle),
                    ],
                    if (_unverifiedHint && widget.onOpenMail != null)
                      AuthTextButton(label: L10n.authOpenVerifyMail, onPressed: widget.onOpenMail, icon: Icons.mail_outline),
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
