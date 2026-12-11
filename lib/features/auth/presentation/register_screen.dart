import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'verify_email_screen.dart';

/// Screen 10 · Tạo tài khoản (Đăng ký) — frame Figma 29:3073 (393x852).
///
/// Frontend + kiểm tra dữ liệu cục bộ, chưa gọi REST API hay gửi email thật.
/// Form mở lần đầu để trống; lỗi hiện ngay dưới ô tương ứng.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onRegister() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    setState(() {
      _nameError = name.isEmpty ? 'Vui lòng nhập họ và tên' : null;
      _emailError = email.isEmpty
          ? 'Vui lòng nhập email'
          : (!_emailPattern.hasMatch(email) ? 'Email không hợp lệ' : null);
      _passwordError = password.isEmpty
          ? 'Vui lòng nhập mật khẩu'
          : (password.length < 8 ? 'Mật khẩu tối thiểu 8 ký tự' : null);
      _confirmError = confirm.isEmpty
          ? 'Vui lòng nhập lại mật khẩu'
          : (confirm != password ? 'Mật khẩu nhập lại không khớp' : null);
    });

    final hasError = _nameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmError != null;
    if (hasError) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VerifyEmailScreen(email: email),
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
    final valueStyle = (textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: AppColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    );
    final helperStyle = (textTheme.bodySmall ?? const TextStyle()).copyWith(
      color: const Color(0xFF64748B),
      fontSize: 12,
      height: 16 / 12,
    );
    final errorStyle = helperStyle.copyWith(color: const Color(0xFFDC2626));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar (Figma 393x56): back về màn 01 + "Tạo tài khoản".
            Container(
              height: 56,
              color: AppColors.surface,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Quay lại',
                  ),
                  Expanded(
                    child: Text(
                      'Tạo tài khoản',
                      style: (textTheme.bodyMedium ?? const TextStyle())
                          .copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Field(
                      label: 'Họ và tên',
                      hint: 'Nhập họ và tên',
                      icon: Icons.person_outline,
                      controller: _nameController,
                      style: valueStyle,
                      labelStyle: labelStyle,
                      error: _nameError,
                      errorStyle: errorStyle,
                      onChanged: () {
                        if (_nameError != null) {
                          setState(() => _nameError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _Field(
                      label: 'Email',
                      hint: 'Nhập địa chỉ email',
                      icon: Icons.mail_outline,
                      controller: _emailController,
                      style: valueStyle,
                      labelStyle: labelStyle,
                      error: _emailError,
                      errorStyle: errorStyle,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: () {
                        if (_emailError != null) {
                          setState(() => _emailError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _Field(
                      label: 'Mật khẩu',
                      hint: 'Tối thiểu 8 ký tự',
                      icon: Icons.lock_outline,
                      controller: _passwordController,
                      style: valueStyle,
                      labelStyle: labelStyle,
                      error: _passwordError,
                      errorStyle: errorStyle,
                      obscure: _obscurePassword,
                      onToggleObscure: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                      onChanged: () {
                        if (_passwordError != null) {
                          setState(() => _passwordError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _Field(
                      label: 'Xác nhận mật khẩu',
                      hint: 'Nhập lại mật khẩu',
                      icon: Icons.lock_outline,
                      controller: _confirmController,
                      style: valueStyle,
                      labelStyle: labelStyle,
                      error: _confirmError,
                      errorStyle: errorStyle,
                      obscure: _obscureConfirm,
                      onToggleObscure: () => setState(
                        () => _obscureConfirm = !_obscureConfirm,
                      ),
                      onChanged: () {
                        if (_confirmError != null) {
                          setState(() => _confirmError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _onRegister,
                      child: const Text('Đăng ký'),
                    ),
                    const SizedBox(height: 12),
                    // Or divider: "hoặc".
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(color: Color(0xFFF1F5F9)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('hoặc', style: helperStyle),
                        ),
                        const Expanded(
                          child: Divider(color: Color(0xFFF1F5F9)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đăng ký với Google (mock).'),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _GoogleMark(),
                          SizedBox(width: 12),
                          Text('Tiếp tục với Google'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Đã có tài khoản?', style: textTheme.bodyMedium),
                        TextButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          child: const Text('Đăng nhập'),
                        ),
                      ],
                    ),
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

/// Logo Google nhiều màu gốc trong `assets/google_logo.png` (24x24 theo Figma),
/// dùng lại cách hiển thị của màn 01.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/google_logo.png',
      width: 24,
      height: 24,
      fit: BoxFit.contain,
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    required this.style,
    required this.labelStyle,
    required this.error,
    required this.errorStyle,
    required this.onChanged,
    this.keyboardType,
    this.obscure = false,
    this.onToggleObscure,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final TextStyle style;
  final TextStyle labelStyle;
  final String? error;
  final TextStyle errorStyle;
  final VoidCallback onChanged;
  final TextInputType? keyboardType;
  final bool obscure;
  final VoidCallback? onToggleObscure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: labelStyle),
        const SizedBox(height: 4),
        SizedBox(
          height: 52,
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            onChanged: (_) => onChanged(),
            style: style,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: style.copyWith(color: const Color(0xFF64748B)),
              prefixIcon: Icon(icon, size: 20, color: AppColors.textSecondary),
              suffixIcon: onToggleObscure == null
                  ? null
                  : IconButton(
                      onPressed: onToggleObscure,
                      icon: Icon(
                        obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: 4),
        if (error != null)
          Text(error!, style: errorStyle)
        else
          const SizedBox(height: 16),
      ],
    );
  }
}
