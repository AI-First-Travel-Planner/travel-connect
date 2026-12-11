import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'reset_email_sent_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _errorBorder = Color(0xFFB91C1C);
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _emailController = TextEditingController();
  final _emailFocus = FocusNode();
  String? _emailError;

  @override
  void dispose() {
    _emailFocus.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _emailError = 'Vui lòng nhập email.');
      _emailFocus.requestFocus();
      return;
    }
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _emailError = 'Vui lòng nhập đúng định dạng email.');
      _emailFocus.requestFocus();
      return;
    }
    setState(() => _emailError = null);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResetEmailSentScreen(email: email),
      ),
    );
  }

  void _backToLogin() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = (textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: AppColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w500,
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
          'Quên mật khẩu',
          style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Nhập email đã đăng ký. Chúng tôi sẽ gửi liên kết để đặt lại '
                'mật khẩu.',
                style: (textTheme.bodyLarge ?? const TextStyle()).copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                  height: 24 / 16,
                ),
              ),
              const SizedBox(height: 20),
              Text('Email', style: labelStyle),
              const SizedBox(height: 4),
              TextField(
                controller: _emailController,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) {
                  if (_emailError != null) setState(() => _emailError = null);
                },
                decoration: InputDecoration(
                  hintText: 'Nhập địa chỉ email',
                  prefixIcon: const Icon(Icons.mail_outline),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: _emailError != null
                          ? _errorBorder
                          : const Color(0xFFE2E8F0),
                      width: _emailError != null ? 2 : 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: _emailError != null
                          ? _errorBorder
                          : AppColors.primary,
                      width: _emailError != null ? 2 : 1,
                    ),
                  ),
                ),
              ),
              if (_emailError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 16,
                        color: _errorBorder,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _emailError!,
                          style: const TextStyle(
                            color: _errorBorder,
                            fontSize: 12,
                            height: 16 / 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('Gửi liên kết đặt lại'),
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 48,
                child: TextButton(
                  onPressed: _backToLogin,
                  child: const Text('Quay lại đăng nhập'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
