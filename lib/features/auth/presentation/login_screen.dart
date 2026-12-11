import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Screen 01 · Đăng nhập — frame Figma 13:107 (393x852).
///
/// Đợt này chỉ dựng giao diện + phản hồi mock, chưa nối REST API.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onLoginSuccess});

  /// Được gọi sau khi đăng nhập mẫu hợp lệ (đợt UI mock, chưa nối API).
  final VoidCallback? onLoginSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _errorBorder = Color(0xFFB91C1C);

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _loginFailed = false;
  String? _emailError;
  String? _passwordError;
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMockMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearErrors() {
    if (!_loginFailed && _emailError == null && _passwordError == null) return;
    setState(() {
      _loginFailed = false;
      _emailError = null;
      _passwordError = null;
    });
  }

  void _onLoginPressed() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final emailEmpty = email.isEmpty;
    final emailInvalid = !emailEmpty && !_emailPattern.hasMatch(email);
    final passwordEmpty = password.isEmpty;

    if (emailEmpty || emailInvalid || passwordEmpty) {
      setState(() {
        _loginFailed = false;
        _passwordError = null;
        _emailError = emailEmpty
            ? 'Vui lòng nhập email.'
            : (emailInvalid ? 'Vui lòng nhập đúng định dạng email.' : null);
        _passwordError = passwordEmpty ? 'Vui lòng nhập mật khẩu.' : null;
      });
      if (emailEmpty) {
        _emailFocus.requestFocus();
      } else if (emailInvalid) {
        _emailFocus.requestFocus();
      } else {
        _passwordFocus.requestFocus();
      }
      return;
    }

    // Bản debug: email/mật khẩu này giả lập đăng nhập thất bại (màn 20).
    if (kDebugMode && email == 'loi@example.com' && password == 'Test12345') {
      setState(() {
        _loginFailed = true;
        _emailError = null;
        _passwordError = null;
      });
      return;
    }
    _clearErrors();
    // Bản debug (mock UI): cho sang Trang chủ, không gọi API.
    if (kDebugMode && widget.onLoginSuccess != null) {
      widget.onLoginSuccess!();
      return;
    }
    if (widget.onLoginSuccess != null) {
      widget.onLoginSuccess!();
    } else {
      _showMockMessage('Đăng nhập mẫu: $email (chưa nối API)');
    }
  }

  OutlineInputBorder _inputBorder({required bool hasError}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: hasError ? _errorBorder : const Color(0xFFE2E8F0),
        width: hasError ? 2 : 1,
      ),
    );
  }

  Widget _fieldError(String message) {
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
      fontWeight: FontWeight.w600,
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 24 + keyboardInset),
              child: ConstrainedBox(
                // Đủ cao thì hàng đăng ký nằm sát đáy (Spacer bên dưới);
                // thiếu chiều cao (hoặc khi bàn phím mở) nội dung cuộn được.
                // minHeight trừ padding trên/dưới (24+24) và bàn phím đang mở.
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48 - keyboardInset)
                      .clamp(0.0, double.infinity),
                ),
                // SingleChildScrollView cấp chiều cao vô hạn cho con nên
                // Column+Spacer sẽ assertion (box.dart). IntrinsicHeight
                // chốt chiều cao hữu hạn = max(minHeight, chiều cao nội dung):
                // đủ chỗ -> Spacer đẩy hàng đăng ký xuống đáy;
                // thiếu chỗ -> nội dung cao hơn minHeight và cuộn được.
                child: IntrinsicHeight(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand: logo gốc 56x56 + tên app (Figma: Brand 361x116)
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/app_logo.png',
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'AI Travel Planner',
                            style: textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Lập lịch trình du lịch trong nước, so sánh phương án '
                      'và lưu lại để chỉnh sửa.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    if (_loginFailed) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 16,
                              color: _errorBorder,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Email hoặc mật khẩu không đúng. Vui lòng '
                                'thử lại.',
                                style: const TextStyle(
                                  color: _errorBorder,
                                  fontSize: 13,
                                  height: 18 / 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    // Nhãn phía trên từng ô; placeholder bên trong ô.
                    Text('Email', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) => _clearErrors(),
                      decoration: InputDecoration(
                        hintText: 'Nhập địa chỉ email',
                        prefixIcon: const Icon(Icons.mail_outline),
                        enabledBorder: _inputBorder(hasError: _emailError != null),
                        focusedBorder: _inputBorder(hasError: _emailError != null),
                        border: _inputBorder(hasError: _emailError != null),
                      ),
                    ),
                    if (_emailError != null) _fieldError(_emailError!),
                    const SizedBox(height: 16),
                    Text('Mật khẩu', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      obscureText: _obscurePassword,
                      onChanged: (_) => _clearErrors(),
                      decoration: InputDecoration(
                        hintText: 'Nhập mật khẩu',
                        prefixIcon: const Icon(Icons.lock_outline),
                        enabledBorder: _inputBorder(
                          hasError: _passwordError != null,
                        ),
                        focusedBorder: _inputBorder(
                          hasError: _passwordError != null,
                        ),
                        border: _inputBorder(hasError: _passwordError != null),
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
                      _fieldError(_passwordError!),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: const Text('Quên mật khẩu?'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _onLoginPressed,
                      child: const Text('Đăng nhập'),
                    ),
                    const SizedBox(height: 24),
                    // Or divider
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('hoặc', style: textTheme.bodySmall),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () =>
                          _showMockMessage('Đăng nhập Google (mock)'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _GoogleMark(),
                          SizedBox(width: 12),
                          Text(
                            'Tiếp tục với Google',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Chưa có tài khoản?',
                          style: textTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: const Text('Đăng ký'),
                        ),
                      ],
                    ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Logo Google nhiều màu gốc trong `assets/google_logo.png` (24x24 theo Figma).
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
