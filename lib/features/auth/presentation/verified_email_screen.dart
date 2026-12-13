import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/presentation/home_screen.dart';
import '../../profile/presentation/travel_profile_screen.dart';

/// Screen 41 · Email đã xác minh — frame Figma 63:6425 (393x852).
///
/// Chỉ mô phỏng trong phiên test: chưa gọi API hay gửi mail thật.
/// Nút chính theo Figma mở màn 02 · Trang chủ (tab Trang chủ mặc định).
class VerifiedEmailScreen extends StatelessWidget {
  const VerifiedEmailScreen({super.key, required this.email});

  final String email;

  void _goHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: HomeScreen.routeName),
        builder: (_) => const HomeScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon circle: 96dp nền xanh lá rất nhạt `#F0FDF4`, check 40dp.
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
                  'Email đã được xác minh',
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
                  'Tài khoản của bạn đã sẵn sàng. Hồ sơ du lịch là tuỳ chọn, '
                  'bạn có thể thiết lập sau.',
                  textAlign: TextAlign.center,
                  style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: const Color(0xFF475569),
                    fontSize: 14,
                    height: 20 / 14,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => _goHome(context),
                    child: const Text('Bắt đầu lập kế hoạch'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TravelProfileScreen(),
                        ),
                      );
                    },
                    child: const Text('Thiết lập hồ sơ du lịch (tuỳ chọn)'),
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
