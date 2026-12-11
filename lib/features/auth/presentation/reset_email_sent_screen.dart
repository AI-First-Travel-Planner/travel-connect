import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class ResetEmailSentScreen extends StatelessWidget {
  const ResetEmailSentScreen({super.key, required this.email});

  final String email;

  void _backToLogin(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0FDF4),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.check_circle_outline,
                    size: 40,
                    color: Color(0xFF16A34A),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Đã gửi email đặt lại mật khẩu',
                  textAlign: TextAlign.center,
                  style: (textTheme.headlineSmall ?? const TextStyle())
                      .copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        height: 28 / 22,
                        letterSpacing: -0.25,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mở liên kết trong email để tạo mật khẩu mới. Liên kết chỉ '
                  'dùng cho tài khoản email đã đăng ký.',
                  textAlign: TextAlign.center,
                  style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 20 / 14,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () => _backToLogin(context),
                    child: const Text('Quay lại đăng nhập'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Đã gửi lại email đặt lại tới $email (mock).',
                          ),
                        ),
                      );
                    },
                    child: const Text('Gửi lại email'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
