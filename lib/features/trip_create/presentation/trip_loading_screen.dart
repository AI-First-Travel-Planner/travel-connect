import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/formatting/money_input_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/itinerary_option.dart';
import '../domain/trip_request.dart';
import 'trip_create_error_screen.dart';
import 'trip_options_result_screen.dart';

enum _GenerateState { loading, success, failure }

/// Screen 05 · Đang tạo lịch trình — frame Figma 13:420 (393x852).
///
/// Màn chờ trước màn kết quả: hiển thị tóm tắt dữ liệu người dùng đã nhập
/// ở bước 1 (điểm đến, ngày, ngân sách) và skeleton cho các phương án.
/// Quá trình tạo tách rõ trạng thái loading/success/failure để sau này
/// nối API AI. Hiện dùng dữ liệu mock cục bộ, chưa gọi REST API.
/// "Huỷ" quay về màn 03 để chỉnh sửa, giữ nguyên dữ liệu bước 1 và 2.
class TripLoadingScreen extends StatefulWidget {
  const TripLoadingScreen({
    super.key,
    required this.destinations,
    required this.departDate,
    required this.returnDate,
    required this.budget,
    this.travelers,
    this.delay = const Duration(milliseconds: 1200),
    this.simulateFailure = false,
    this.options,
  });

  final List<String> destinations;
  final String departDate;
  final String returnDate;
  final int budget;
  final int? travelers;
  final Duration delay;
  final bool simulateFailure;
  final List<ItineraryOption>? options;

  @override
  State<TripLoadingScreen> createState() => _TripLoadingScreenState();
}

class _TripLoadingScreenState extends State<TripLoadingScreen> {
  Timer? _timer;
  _GenerateState _state = _GenerateState.loading;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, _finish);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _finish() {
    if (!mounted || _state != _GenerateState.loading) return;
    if (widget.simulateFailure) {
      setState(() => _state = _GenerateState.failure);
      _openError();
    } else {
      setState(() => _state = _GenerateState.success);
      _openResult();
    }
  }

  void _openError() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TripCreateErrorScreen(
          destinations: widget.destinations,
          departDate: widget.departDate,
          returnDate: widget.returnDate,
          budget: widget.budget,
          travelers: widget.travelers,
          simulateFailure: widget.simulateFailure,
        ),
      ),
    );
  }

  void _openResult() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TripOptionsResultScreen(
          trip: TripRequest(
            destinations: widget.destinations,
            departDate: widget.departDate,
            returnDate: widget.returnDate,
            budget: widget.budget,
          ),
          travelers: widget.travelers,
          options: widget.options,
        ),
      ),
    );
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  String get _dateRangeLabel {
    final trip = TripRequest(
      destinations: widget.destinations,
      departDate: widget.departDate,
      returnDate: widget.returnDate,
      budget: widget.budget,
    );
    final from = trip.depart;
    final to = trip.returns;
    if (from == null || to == null) {
      return '${widget.departDate} – ${widget.returnDate}';
    }
    final days = to.difference(from).inDays + 1;
    final range = from.year == to.year
        ? '${_two(from.day)}/${_two(from.month)} – '
              '${_two(to.day)}/${_two(to.month)}/${to.year}'
        : '${_two(from.day)}/${_two(from.month)}/${from.year} – '
              '${_two(to.day)}/${_two(to.month)}/${to.year}';
    return '$range · $days ngày';
  }

  void _cancel(BuildContext context) {
    _timer?.cancel();
    final nav = Navigator.of(context);
    // 05 -> 04 -> 03, để chỉnh sửa mà không mất dữ liệu đã nhập.
    if (nav.canPop()) nav.pop();
    if (nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bodyStyle = (textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: AppColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Loading indicator (Figma 88dp, nền xanh rất nhạt).
                    Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF0FDFA),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Text tiêu đề + mô tả.
                    Text(
                      'Đang tạo lịch trình',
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
                      'Chúng tôi đang chuẩn bị tối đa 3 phương án để bạn '
                      'so sánh. Việc này có thể mất một lúc.',
                      textAlign: TextAlign.center,
                      style: bodyStyle.copyWith(
                        color: const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Trip summary: dữ liệu người dùng đã nhập.
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SummaryRow(
                            icon: Icons.place_outlined,
                            text: widget.destinations.join(', '),
                            style: bodyStyle,
                          ),
                          const SizedBox(height: 8),
                          _SummaryRow(
                            icon: Icons.calendar_month_outlined,
                            text: _dateRangeLabel,
                            style: bodyStyle,
                          ),
                          const SizedBox(height: 8),
                          _SummaryRow(
                            icon: Icons.account_balance_wallet_outlined,
                            text:
                                'Ngân sách tham khảo: '
                                '${formatThousands(widget.budget)} ₫',
                            style: bodyStyle,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Skeleton options (3 thẻ chờ).
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      const _SkeletonCard(),
                    ],
                  ],
                ),
              ),
            ),
            // Nút "Huỷ" (Ghost) ở cuối màn.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () => _cancel(context),
                  child: const Text('Huỷ'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.text,
    required this.style,
  });

  final IconData icon;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 140,
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
