import 'package:flutter/material.dart';

import '../../../core/formatting/money_input_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/budget_status.dart';
import '../domain/itinerary_option.dart';
import '../domain/trip_request.dart';
import 'itinerary_detail_screen.dart';
import 'trip_save_flow.dart';

/// Screen 06 · So sánh phương án — frame Figma 13:459 (393x852).
///
/// Kết quả đầu tiên sau màn 05. Phần phương án là dữ liệu mẫu (sau này API
/// trả về); tóm tắt chuyến lấy đúng dữ liệu đã nhập ở màn 03/04. Chọn thẻ
/// bằng trạng thái cục bộ.
///
/// Screen 28 · Không đủ 3 phương án dùng chung màn hình này: khi hệ thống
/// chỉ trả về 1 hoặc 2 phương án hợp lệ thì hiện ô thông báo xanh dương nhạt
/// phía trên danh sách. Danh sách luôn render động theo dữ liệu trả về.
class TripOptionsResultScreen extends StatefulWidget {
  const TripOptionsResultScreen({
    super.key,
    required this.trip,
    this.travelers,
    this.options,
    this.onAdjustRequest,
  });

  final TripRequest trip;
  final int? travelers;
  final List<ItineraryOption>? options;
  final VoidCallback? onAdjustRequest;

  @override
  State<TripOptionsResultScreen> createState() => _TripOptionsResultScreenState();
}

class _TripOptionsResultScreenState extends State<TripOptionsResultScreen> {
  static const _successSubtle = Color(0xFFF0FDF4);
  static const _successText = Color(0xFF15803D);
  static const _errorSubtle = Color(0xFFFEF2F2);
  static const _errorText = Color(0xFFB91C1C);
  static const _selectedBackground = Color(0xFFF0FDFA);

  late final List<ItineraryOption> _options =
      widget.options ?? sampleItineraryOptionsFor(widget.trip);
  int _selected = 0;

  ItineraryOption get _current => _options[_selected];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trip = widget.trip;
    final days = trip.dayCount;
    final options = _options;
    final limited = options.length < 3;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          'Chọn lịch trình',
          style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Badge(text: trip.destinations.join(', ')),
                      _Badge(text: tripDateRange(trip)),
                      _Badge(text: tripBudgetLabel(trip)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (limited) ...[
                    _LimitedNotice(count: options.length),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    '${options.length} phương án gợi ý · giá là ước tính, '
                    'chỉ để tham khảo',
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: const Color(0xFF64748B),
                      fontSize: 12,
                      height: 16 / 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < options.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    _OptionCard(
                      option: options[i],
                      days: days == null ? null : '$days ngày',
                      status: budgetStatusFor(
                        estimate: options[i].estimate,
                        budget: trip.budget,
                      ),
                      selected: _selected == i,
                      successSubtle: _successSubtle,
                      successText: _successText,
                      errorSubtle: _errorSubtle,
                      errorText: _errorText,
                      selectedBackground: _selectedBackground,
                      onTap: () => setState(() => _selected = i),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ItineraryDetailScreen(
                                  trip: trip,
                                  optionName: _current.name,
                                  travelers: widget.travelers,
                                  estimate: _current.estimate,
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Xem chi tiết'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: FilledButton(
                            onPressed: () => saveTripAndOpen(
                              context,
                              trip: trip,
                              optionName: _current.name,
                              estimate: _current.estimate,
                              travelers: widget.travelers,
                            ),
                            child: const Text('Lưu phương án đã chọn'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (limited) ...[
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: TextButton(
                        onPressed: widget.onAdjustRequest,
                        child: const Text('Điều chỉnh yêu cầu'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LimitedNotice extends StatelessWidget {
  const _LimitedNotice({required this.count});

  final int count;

  static const _infoSubtle = Color(0xFFEFF6FF);
  static const _infoBorder = Color(0xFFBFDBFE);
  static const _infoIcon = Color(0xFF2563EB);
  static const _infoText = Color(0xFF1E3A8A);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _infoSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _infoBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline, size: 20, color: _infoIcon),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chúng tôi tìm được $count phương án phù hợp với yêu cầu '
                  'của bạn.',
                  style: const TextStyle(
                    color: _infoText,
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Bạn có thể điều chỉnh thông tin chuyến đi để có thêm '
                  'lựa chọn.',
                  style: TextStyle(
                    color: _infoText,
                    fontSize: 12,
                    height: 16 / 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF475569),
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.days,
    required this.status,
    required this.selected,
    required this.successSubtle,
    required this.successText,
    required this.errorSubtle,
    required this.errorText,
    required this.selectedBackground,
    required this.onTap,
  });

  final ItineraryOption option;
  final String? days;
  final BudgetStatus status;
  final bool selected;
  final Color successSubtle;
  final Color successText;
  final Color errorSubtle;
  final Color errorText;
  final Color selectedBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleStyle = const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w600,
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? selectedBackground : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFE2E8F0),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(option.name, style: titleStyle)),
                if (selected)
                  const Icon(
                    Icons.check_circle,
                    size: 20,
                    color: AppColors.primary,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              days == null ? option.detail : '$days · ${option.detail}',
              style: const TextStyle(
                color: Color(0xFF475569),
                fontSize: 14,
                height: 20 / 14,
              ),
            ),
            const SizedBox(height: 8),
            Text('≈ ${formatThousands(option.estimate)} ₫', style: titleStyle),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: status.withinBudget ? successSubtle : errorSubtle,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    status.withinBudget
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    size: 16,
                    color: status.withinBudget ? successText : errorText,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      status.label,
                      style: TextStyle(
                        color: status.withinBudget ? successText : errorText,
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
