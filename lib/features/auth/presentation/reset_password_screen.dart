import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/password_rules.dart';
import 'reset_password_success_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  static const _errorBorder = Color(0xFFB91C1C);

  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    final passwordError = passwordRuleError(password);
    final confirmError = confirm.isEmpty
        ? 'Vui lòng nhập lại mật khẩu.'
        : (confirm != password ? 'Mật khẩu xác nhận chưa khớp.' : null);

    setState(() {
      _passwordError = passwordError;
      _confirmError = confirmError;
    });

    if (passwordError != null || confirmError != null) {
      (passwordError != null ? _passwordFocus : _confirmFocus).requestFocus();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ResetPasswordSuccessScreen(),
      ),
    );
  }

  OutlineInputBorder _border({required bool hasError}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: hasError ? _errorBorder : const Color(0xFFE2E8F0),
        width: hasError ? 2 : 1,
      ),
    );
  }

  Widget _errorText(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 16, color: _errorBorder),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: _errorBorder,
                fontSize: 12,
                height: 16 / 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = (textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: AppColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );
    final helperStyle = (textTheme.bodySmall ?? const TextStyle()).copyWith(
      color: const Color(0xFF64748B),
      fontSize: 12,
      height: 16 / 12,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          'Đặt mật khẩu mới',
          style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tạo mật khẩu mới cho tài khoản của bạn.',
                style: (textTheme.bodyLarge ?? const TextStyle()).copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                  height: 24 / 16,
                ),
              ),
              const SizedBox(height: 20),
              Text('Mật khẩu mới', style: labelStyle),
              const SizedBox(height: 4),
              TextField(
                controller: _passwordController,
                focusNode: _passwordFocus,
                obscureText: _obscurePassword,
                onChanged: (_) {
                  if (_passwordError != null) {
                    setState(() => _passwordError = null);
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Tối thiểu 8 ký tự',
                  prefixIcon: const Icon(Icons.lock_outline),
                  enabledBorder: _border(hasError: _passwordError != null),
                  focusedBorder: _border(hasError: _passwordError != null),
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                    ),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              if (_passwordError != null)
                _errorText(_passwordError!)
              else
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Ít nhất 8 ký tự, có 1 chữ hoa và 1 ký tự đặc biệt.',
                    style: helperStyle,
                  ),
                ),
              const SizedBox(height: 20),
              Text('Xác nhận mật khẩu mới', style: labelStyle),
              const SizedBox(height: 4),
              TextField(
                controller: _confirmController,
                focusNode: _confirmFocus,
                obscureText: _obscureConfirm,
                onChanged: (_) {
                  if (_confirmError != null) {
                    setState(() => _confirmError = null);
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Nhập lại mật khẩu mới',
                  prefixIcon: const Icon(Icons.lock_outline),
                  enabledBorder: _border(hasError: _confirmError != null),
                  focusedBorder: _border(hasError: _confirmError != null),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              if (_confirmError != null) _errorText(_confirmError!),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('Đặt lại mật khẩu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
