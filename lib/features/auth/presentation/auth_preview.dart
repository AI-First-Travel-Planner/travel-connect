import 'package:flutter/material.dart';

import '../../../core/design_system/app_theme.dart';
import 'auth_screen.dart';

void main() {
  final messenger = GlobalKey<ScaffoldMessengerState>();
  void notice(String text) => messenger.currentState?.showSnackBar(SnackBar(content: Text(text)));

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      scaffoldMessengerKey: messenger,
      home: AuthScreen(
        onGoogle: () => notice('Google: chưa nối dịch vụ.'),
        onLogin: () => notice('Đăng nhập thành công.'),
        onForgotPassword: () => notice('RD-72 quên mật khẩu (chưa xây).'),
        onVerifyEmail: (email) => notice('Đã gửi email xác minh tới $email'),
        onTerms: () => notice('Điều khoản sử dụng'),
        onPrivacy: () => notice('Chính sách quyền riêng tư'),
      ),
    ),
  );
}
