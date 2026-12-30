import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_repository.dart';
import '../domain/phone_number.dart';
import 'widgets/auth_field.dart';
import 'widgets/auth_form_page.dart';
import 'widgets/auth_hero.dart';

/// Vì sao RD-72j đóng. Người dùng tự quay lại thì màn trả `null`.
enum NewPasswordOutcome {
  /// Đã đặt mật khẩu và đang có phiên của tài khoản.
  saved,

  /// Mật khẩu có thể đã đổi nhưng không có phiên: phải đăng nhập lại.
  unclear,

  /// Lần xác minh số hết hiệu lực, mật khẩu chưa đổi.
  verificationExpired,

  /// Số chưa có tài khoản.
  notRegistered,
}

/// RD-72j Đặt mật khẩu mới, mở sau khi đúng mã SMS nên đang có phiên Firebase tạm.
/// Trừ [NewPasswordOutcome.saved], màn đóng xong phiên tạm rồi mới rời.
class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key, required this.phoneNumber, required this.repository});

  /// Dạng `+84…`.
  final String phoneNumber;
  final AuthRepository repository;

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _password = TextEditingController();
  final _again = TextEditingController();
  final _passwordFocus = FocusNode();
  final _againFocus = FocusNode();
  String? _passwordError;
  String? _againError;
  bool _showPassword = false;
  bool _busy = false;

  /// Đã có lần gọi không rõ kết quả: 401 sau đó có thể vì máy chủ đã đổi mật khẩu và thu hồi phiên tạm.
  bool _unclear = false;

  // Thử lại cùng mật khẩu thì giữ khoá; đổi mật khẩu thì khoá mới (rule 04).
  String? _key;
  String? _keyPassword;

  @override
  void dispose() {
    _password.dispose();
    _again.dispose();
    _passwordFocus.dispose();
    _againFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!mounted || _busy) return;
    final password = _password.text;
    setState(() {
      _passwordError = password.isEmpty
          ? L10n.authNewPasswordRequired
          : password.length < 8
              ? L10n.authPasswordShort
              : password.length > 128
                  ? L10n.authPasswordLong
                  : null;
      _againError = _again.text.isEmpty
          ? L10n.authReenterRequired
          : _passwordError == null && _again.text != password
              ? L10n.authPasswordMismatch
              : null;
    });
    if (_passwordError != null) return _passwordFocus.requestFocus();
    if (_againError != null) return _againFocus.requestFocus();
    FocusManager.instance.primaryFocus?.unfocus();
    _save(password);
  }

  Future<void> _save(String password) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (_key == null || _keyPassword != password) {
      _key = generateUuidV7();
      _keyPassword = password;
    }
    setState(() => _busy = true);
    final result = await widget.repository.resetPasswordWithPhone(newPassword: password, idempotencyKey: _key!);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop(NewPasswordOutcome.saved);
      case Err(failure: UnauthenticatedFailure()):
        await _leave(_unclear ? NewPasswordOutcome.unclear : NewPasswordOutcome.verificationExpired);
      case Err(failure: ApiFailure(code: AuthRepository.phoneSessionNotOpened)):
        await _leave(NewPasswordOutcome.unclear);
      case Err(failure: ApiFailure(code: 'ACCOUNT_NOT_REGISTERED')):
        await _leave(NewPasswordOutcome.notRegistered);
      case Err(failure: ApiFailure(code: 'ACCOUNT_REGISTRATION_INVALID', :final fieldErrors))
          when fieldErrors.any((e) => e.field == 'newPassword'):
        setState(() {
          _busy = false;
          _passwordError = fieldErrors.firstWhere((e) => e.field == 'newPassword').messageVi;
        });
      case Err(:final failure):
        if (failure is! ApiFailure) _unclear = true;
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            failure is OfflineFailure ? context.l10n.stateOfflineMessage : failure.displayMessage ?? L10n.authLiveError,
          ),
          // Theo ô hiện tại: người dùng có thể đã sửa mật khẩu trước khi bấm.
          action: SnackBarAction(label: L10n.retry, onPressed: _submit),
        ));
    }
  }

  /// Phiên tạm đóng lỗi vẫn rời: lần đăng nhập sau thay phiên này.
  Future<void> _leave([NewPasswordOutcome? outcome]) async {
    setState(() => _busy = true);
    await widget.repository.closeLocalSession();
    if (mounted) Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _leave();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          top: false,
          child: AuthFormPage(
            hero: const AuthHero(title: L10n.authPasswordResetTitle),
            // `backLocked` chỉ có tác dụng từ khung hình sau.
            onBack: () {
              if (!_busy) _leave();
            },
            backLocked: _busy,
            fields: [
              Text(
                '${L10n.authPasswordForPrefix}${formatPhone(widget.phoneNumber)}.',
                style: AppTypography.bodyMd.copyWith(height: 22 / 15, color: AppColors.textSecondary),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthField(
                    label: L10n.authNewPassword,
                    controller: _password,
                    icon: Icons.lock_outline,
                    obscure: !_showPassword,
                    enabled: !_busy,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    focusNode: _passwordFocus,
                    error: _passwordError,
                    onChanged: (_) => setState(() => _passwordError = null),
                    trailing: PasswordEyeButton(
                      shown: _showPassword,
                      onPressed: () => setState(() => _showPassword = !_showPassword),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 6),
                    child: Text(
                      L10n.authPasswordHelper,
                      style: AppTypography.label.copyWith(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
              AuthField(
                label: L10n.authReenterPassword,
                controller: _again,
                icon: Icons.lock_outline,
                obscure: true,
                enabled: !_busy,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                focusNode: _againFocus,
                error: _againError,
                onChanged: (_) => setState(() => _againError = null),
                onSubmitted: (_) => _submit(),
              ),
            ],
            actions: [AuthSubmitButton(label: L10n.authSavePassword, onPressed: _submit, loading: _busy)],
          ),
        ),
      ),
    );
  }
}
