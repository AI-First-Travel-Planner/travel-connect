import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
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
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMockMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _onLoginPressed() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    // Bản debug (mock UI): cho sang Trang chủ kể cả khi để trống,
    // không gọi API. Release vẫn giữ kiểm tra ô trống như cũ.
    if (kDebugMode && widget.onLoginSuccess != null) {
      widget.onLoginSuccess!();
      return;
    }
    if (email.isEmpty || password.isEmpty) {
      _showMockMessage('Vui lòng nhập email và mật khẩu.');
      return;
    }
    if (widget.onLoginSuccess != null) {
      widget.onLoginSuccess!();
    } else {
      _showMockMessage('Đăng nhập mẫu: $email (chưa nối API)');
    }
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
                    // Nhãn phía trên từng ô; placeholder bên trong ô.
                    Text('Email', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Nhập địa chỉ email',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Mật khẩu', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'Nhập mật khẩu',
                        prefixIcon: const Icon(Icons.lock_outline),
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
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () =>
                            _showMockMessage('Mở màn quên mật khẩu (mock)'),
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
