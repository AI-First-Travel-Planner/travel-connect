import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Screen 17 · Xác minh email — frame Figma 41:4617 (393x852).
///
/// Frontend với trạng thái giả lập cục bộ: chưa gọi API hay gửi thư thật.
/// Hiển thị email người dùng vừa đăng ký (đã trim) và cho gửi lại (mock).
class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bodyStyle = (textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: const Color(0xFF475569),
      fontSize: 14,
      height: 20 / 14,
    );
    final captionStyle = (textTheme.bodySmall ?? const TextStyle()).copyWith(
      color: const Color(0xFF64748B),
      fontSize: 12,
      height: 16 / 12,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon circle: 96dp nền xanh nhạt `#EFF6FF`, icon mail 40dp.
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.mail_outline,
                    size: 40,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Xác minh email của bạn',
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
                  'Chúng tôi đã gửi liên kết xác minh tới email bạn đăng ký. '
                  'Bạn cần xác minh email trước khi sử dụng tài khoản.',
                  textAlign: TextAlign.center,
                  style: bodyStyle,
                ),
                const SizedBox(height: 24),
                // Email chip: email người dùng vừa nhập (đã trim).
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.mail_outline,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          email,
                          style: bodyStyle.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Chưa nhận được? Kiểm tra thư mục spam hoặc gửi lại email.',
                  textAlign: TextAlign.center,
                  style: captionStyle,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      // Giữ chức năng riêng: gửi lại email (mô phỏng cục bộ).
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Đã gửi lại email xác minh tới $email (mock).',
                          ),
                        ),
                      );
                    },
                    child: const Text('Gửi lại email xác minh'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Text('Dùng email khác'),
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
