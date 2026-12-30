import 'package:flutter/material.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_repository.dart';
import '../domain/identity_client.dart' show PhoneCodeTicket;
import '../domain/phone_number.dart';
import 'new_password_screen.dart';
import 'phone_code_screen.dart';
import 'widgets/auth_field.dart';
import 'widgets/auth_hero.dart';
import 'widgets/auth_status.dart';

/// RD-72e và RD-72g dùng cùng phản hồi cho mọi trạng thái tài khoản email.
/// Số điện thoại thì nhập mã SMS (RD-71j) rồi đặt mật khẩu mới (RD-72j) ngay trong app.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.repository,
    this.initialEmail = '',
    this.onBack,
    this.onLogin,
    this.onOpenMail,
    this.onPasswordSet,
    this.onSignInAgain,
  });

  /// Gửi yêu cầu đặt lại mật khẩu qua backend (`account-api.md` §2.5).
  final AuthRepository repository;
  final String initialEmail;
  final VoidCallback? onBack;
  final VoidCallback? onLogin;
  final VoidCallback? onOpenMail;

  /// Đã đặt mật khẩu mới và có phiên của số `+84…` này.
  final ValueChanged<String>? onPasswordSet;

  /// Mật khẩu của số `+84…` này có thể đã đổi nhưng chưa có phiên: về Đăng nhập.
  final ValueChanged<String>? onSignInAgain;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late final _email = TextEditingController(text: widget.initialEmail);
  String? _emailError;
  String _message = '';
  bool _sending = false;

  /// Đang gửi mã SMS: khoá ô nhập. Đường email không khoá.
  bool _sendingCode = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!mounted || _sending) return;
    final input = readAccountInput(_email.text);
    final formatError = switch (input) {
      EmptyAccountInput() => L10n.authEmailRequired,
      InvalidPhoneInput() => L10n.authPhoneInvalid,
      ForeignPhoneInput() => L10n.authPhoneForeign,
      EmailInput(:final email) => _emailPattern.hasMatch(email) ? null : L10n.authEmailInvalid,
      PhoneInput() => null,
    };
    setState(() {
      _emailError = formatError;
      _message = '';
    });
    if (formatError != null) return;
    if (input case PhoneInput(:final phoneNumber)) return _resetByPhone(phoneNumber);

    final email = _email.text.trim().toLowerCase();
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

  /// Gửi mã, nhập mã ở RD-71j rồi đặt mật khẩu ở RD-72j. Khoảng 60 giây giữa hai lần gửi do seam danh tính giữ.
  Future<void> _resetByPhone(String phone) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _sending = _sendingCode = true);
    final sent = await widget.repository.sendPhoneCode(phone);
    if (!mounted) return;
    setState(() => _sending = _sendingCode = false);
    // Người dùng đã rời màn trong lúc chờ (kể cả màn đang trượt ra).
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final PhoneCodeTicket ticket;
    switch (sent) {
      case Ok(:final value):
        ticket = value;
      case Err(:final failure):
        return _showSendFailure(failure);
    }

    final verified = await _open<bool>(PhoneCodeScreen(
      phoneNumber: phone,
      repository: widget.repository,
      ticket: ticket,
      onVerified: () {},
      afterVerified: () async => null,
    ));
    if (!mounted || verified != true) return;
    final outcome = await _open<NewPasswordOutcome>(NewPasswordScreen(phoneNumber: phone, repository: widget.repository));
    if (!mounted) return;
    switch (outcome) {
      case null:
        break;
      case NewPasswordOutcome.saved:
        widget.onPasswordSet?.call(phone);
      case NewPasswordOutcome.unclear:
        widget.onSignInAgain?.call(phone);
      case NewPasswordOutcome.verificationExpired:
        setState(() => _message = L10n.authPhoneCheckExpired);
      case NewPasswordOutcome.notRegistered:
        setState(() => _emailError = L10n.authPhoneNotRegistered);
    }
  }

  /// Snackbar của màn vừa đóng (kể cả "Thử lại") không còn nghĩa ở màn này.
  Future<T?> _open<T>(Widget screen) async {
    final result = await Navigator.of(context).push(MaterialPageRoute<T>(builder: (_) => screen));
    if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    return result;
  }

  void _showSendFailure(Failure failure) {
    if (failure is OfflineFailure) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.l10n.stateOfflineMessage),
        action: SnackBarAction(label: L10n.retry, onPressed: _send),
      ));
      return;
    }
    final text = failure.displayMessage ?? L10n.authLiveError;
    final aboutNumber =
        failure is ApiFailure && const {'AUTH_PHONE_INVALID_NUMBER', 'AUTH_PHONE_CODE_WAIT'}.contains(failure.code);
    setState(() => aboutNumber ? _emailError = text : _message = text);
  }

  void _resend() {
    setState(() => _sent = false);
    _send();
  }

  @override
  Widget build(BuildContext context) {
    // "Thử lại" của màn này không tự tắt và không còn tác dụng khi màn đã đóng.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) ScaffoldMessenger.of(context).hideCurrentSnackBar();
      },
      child: _page(context),
    );
  }

  Widget _page(BuildContext context) {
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
                      label: L10n.authAccount,
                      controller: _email,
                      icon: Icons.mail_outline,
                      hint: L10n.authEmailHint,
                      enabled: !_sendingCode,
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
