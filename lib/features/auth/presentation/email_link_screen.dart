import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../data/account_service.dart';
import 'widgets/auth_field.dart';
import 'widgets/auth_status.dart';

enum EmailLinkKind { verify, reset }

/// RD-72 (`web72`): trang mở từ liên kết trong email.
/// Xác minh email hoặc đặt mật khẩu mới, có trạng thái thành công và lỗi.
class EmailLinkScreen extends StatefulWidget {
  const EmailLinkScreen({
    super.key,
    required this.service,
    required this.token,
    required this.kind,
    this.onBackToApp,
    this.onLogin,
  });

  final LocalAccountService service;
  final String token;
  final EmailLinkKind kind;
  final VoidCallback? onBackToApp;
  final VoidCallback? onLogin;

  @override
  State<EmailLinkScreen> createState() => _EmailLinkScreenState();
}

class _EmailLinkScreenState extends State<EmailLinkScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _show = false;
  String? _passwordError;
  String? _confirmError;

  VerifyOutcome? _verify;
  bool _linkValid = true;
  String? _email;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(EmailLinkScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token == widget.token && oldWidget.kind == widget.kind && oldWidget.service == widget.service) return;
    _saved = false;
    _passwordError = null;
    _confirmError = null;
    _password.clear();
    _confirm.clear();
    _load();
  }

  void _load() {
    if (widget.kind == EmailLinkKind.verify) {
      _email = widget.service.emailForVerification(widget.token);
      _verify = widget.service.verifyEmail(widget.token);
    } else {
      _linkValid = widget.service.resetLinkValid(widget.token);
      _email = widget.service.emailForReset(widget.token);
    }
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    final password = _password.text;
    final confirm = _confirm.text;
    setState(() {
      _passwordError = password.isEmpty
          ? L10n.authNewPasswordRequired
          : password.length < 8
              ? L10n.authPasswordShort
              : null;
      _confirmError = confirm.isEmpty
          ? L10n.authReenterRequired
          : confirm != password
              ? L10n.authPasswordMismatch
              : null;
    });
    if (_passwordError != null || _confirmError != null) return;
    if (!widget.service.resetPassword(widget.token, password)) {
      setState(() => _linkValid = false);
      return;
    }
    setState(() => _saved = true);
  }

  String _masked(String? email) {
    final at = email?.indexOf('@') ?? -1;
    if (email == null || at <= 2) return email ?? '';
    return '${email.substring(0, 2)}•••${email.substring(at)}';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.kind == EmailLinkKind.verify) {
      final verified = _verify == VerifyOutcome.verified || _verify == VerifyOutcome.alreadyVerified;
      return AuthStatusPage(
        onBack: widget.onBackToApp,
        backIcon: Icons.close,
        backTooltip: L10n.close,
        icon: verified ? Icons.check_circle_outline : Icons.error_outline,
        iconColor: verified ? AppColors.success : AppColors.error,
        title: verified ? L10n.authEmailVerifiedTitle : L10n.authPasswordInvalid,
        message: Text(
          verified
              ? (_verify == VerifyOutcome.verified ? L10n.authEmailVerifiedBody : L10n.authEmailVerifiedBefore)
              : L10n.authVerifyInvalidBody,
        ),
        footer: [
          AuthPrimaryButton(label: widget.onLogin != null ? L10n.authBackToLogin : L10n.authBackToApp, onPressed: widget.onLogin ?? widget.onBackToApp),
        ],
      );
    }

    if (_saved) {
      return AuthStatusPage(
        onBack: widget.onBackToApp,
        backIcon: Icons.close,
        backTooltip: L10n.close,
        icon: Icons.check_circle_outline,
        iconColor: AppColors.success,
        title: L10n.authPasswordDoneTitle,
        message: Text(L10n.authPasswordDoneBody),
        footer: [
          AuthPrimaryButton(label: L10n.authBackToLogin, onPressed: widget.onLogin),
        ],
      );
    }

    if (!_linkValid) {
      return AuthStatusPage(
        onBack: widget.onBackToApp,
        backIcon: Icons.close,
        backTooltip: L10n.close,
        icon: Icons.error_outline,
        iconColor: AppColors.error,
        title: L10n.authPasswordInvalid,
        message: Text(L10n.authPasswordInvalidBody),
        footer: [
          AuthPrimaryButton(label: L10n.authBackToLogin, onPressed: widget.onLogin),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: AppSize.touchMin,
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: widget.onBackToApp,
                  icon: const Icon(Icons.close),
                  color: AppColors.primary,
                  tooltip: L10n.close,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      L10n.authPasswordResetTitle,
                      style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: L10n.authPasswordForPrefix),
                          TextSpan(
                            text: _masked(_email),
                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                      style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      key: const Key('new-password'),
                      label: L10n.authNewPassword,
                      controller: _password,
                      icon: Icons.lock_outline,
                      hint: L10n.authNewPasswordHint,
                      obscure: !_show,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      error: _passwordError,
                      onChanged: (_) => setState(() => _passwordError = null),
                      trailing: IconButton(
                        onPressed: () => setState(() => _show = !_show),
                        tooltip: _show ? L10n.authHidePassword : L10n.authShowPassword,
                        icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 22),
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AuthField(
                      key: const Key('confirm-password'),
                      label: L10n.authReenterPassword,
                      controller: _confirm,
                      icon: Icons.lock_outline,
                      hint: L10n.authConfirmPasswordHint,
                      obscure: !_show,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      error: _confirmError,
                      onSubmitted: (_) => _save(),
                      onChanged: (_) => setState(() => _confirmError = null),
                    ),
                    const SizedBox(height: 20),
                    AuthPrimaryButton(label: L10n.authSavePassword, onPressed: _save),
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
