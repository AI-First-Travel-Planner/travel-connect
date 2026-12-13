import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'trip_loading_screen.dart';

/// Screen 16 · Không thể tạo lịch trình.
///
/// Trạng thái lỗi của luồng tạo lịch trình (màn 05). Chưa gọi API thật:
/// lỗi được mô phỏng cục bộ. Không hiển thị mã lỗi kỹ thuật cho người dùng.
class TripCreateErrorScreen extends StatelessWidget {
  const TripCreateErrorScreen({
    super.key,
    required this.destinations,
    required this.departDate,
    required this.returnDate,
    required this.budget,
    this.travelers,
    this.simulateFailure = false,
  });

  final List<String> destinations;
  final String departDate;
  final String returnDate;
  final int budget;
  final int? travelers;
  final bool simulateFailure;

  void _retry(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TripLoadingScreen(
          destinations: destinations,
          departDate: departDate,
          returnDate: returnDate,
          budget: budget,
          travelers: travelers,
          simulateFailure: simulateFailure,
        ),
      ),
    );
  }

  void _editTrip(BuildContext context) {
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
    if (nav.canPop()) nav.pop();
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
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEF2F2),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.error_outline,
                    size: 40,
                    color: Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Không thể tạo lịch trình',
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
                  'Đã xảy ra lỗi khi tạo lịch trình. Vui lòng thử lại hoặc '
                  'điều chỉnh thông tin chuyến đi.',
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
                    onPressed: () => _retry(context),
                    child: const Text('Thử lại'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => _editTrip(context),
                    child: const Text('Chỉnh sửa thông tin'),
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
