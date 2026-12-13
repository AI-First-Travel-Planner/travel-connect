import 'package:flutter/material.dart';

import '../../../core/formatting/money_input_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/alternative_plan.dart';
import '../domain/budget_status.dart';
import '../domain/trip_request.dart';
import 'itinerary_detail_screen.dart';
import 'trip_save_flow.dart';

/// Screen 27 · Kết quả lịch trình thay thế.
///
/// Xuất hiện khi hệ thống tạo được phương án thay thế nhưng không có phương
/// án nào đáp ứng đầy đủ ràng buộc của người dùng. Khác với màn 16 (lỗi hệ
/// thống, không tạo được lịch trình). Dữ liệu mẫu ở domain, chưa gọi API AI.
class AlternativeResultScreen extends StatelessWidget {
  const AlternativeResultScreen({
    super.key,
    required this.plan,
    this.travelers,
    this.returnToCreate,
  });

  final AlternativePlan plan;
  final int? travelers;
  final VoidCallback? returnToCreate;

  static const _warningSubtle = Color(0xFFFFF7ED);
  static const _warningBorder = Color(0xFFFED7AA);
  static const _warningIcon = Color(0xFFEA580C);
  static const _warningText = Color(0xFF9A3412);

  void _openDetail(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItineraryDetailScreen(
          trip: plan.trip,
          optionName: plan.optionName,
          travelers: travelers,
          estimate: plan.estimate,
        ),
      ),
    );
  }

  void _save(BuildContext context) {
    saveTripAndOpen(
      context,
      trip: plan.trip,
      optionName: plan.optionName,
      estimate: plan.estimate,
      travelers: travelers,
    );
  }

  void _editTrip(BuildContext context) {
    if (returnToCreate != null) {
      returnToCreate!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          'Kết quả lịch trình',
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
                  _WarningBanner(
                    message: plan.notice,
                    background: _warningSubtle,
                    border: _warningBorder,
                    iconColor: _warningIcon,
                    textColor: _warningText,
                  ),
                  const SizedBox(height: 16),
                  _AlternativeCard(
                    plan: plan,
                    onViewDetail: () => _openDetail(context),
                  ),
                  const SizedBox(height: 16),
                  _AdjustmentsCard(adjustments: plan.adjustments),
                  const SizedBox(height: 8),
                  Text(
                    'Thông tin bạn yêu cầu được giữ nguyên. Các đề xuất '
                    'chỉ để tham khảo, bạn quyết định có áp dụng hay không.',
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: const Color(0xFF64748B),
                      fontSize: 12,
                      height: 16 / 12,
                    ),
                  ),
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
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: () => _save(context),
                      child: const Text('Lưu phương án này'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => _editTrip(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Chỉnh sửa thông tin chuyến đi'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WarningBanner extends StatelessWidget {
  const _WarningBanner({
    required this.message,
    required this.background,
    required this.border,
    required this.iconColor,
    required this.textColor,
  });

  final String message;
  final Color background;
  final Color border;
  final Color iconColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(Icons.warning_amber_rounded, size: 20, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                height: 18 / 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlternativeCard extends StatelessWidget {
  const _AlternativeCard({required this.plan, required this.onViewDetail});

  final AlternativePlan plan;
  final VoidCallback onViewDetail;

  static const _successSubtle = Color(0xFFF0FDF4);
  static const _successText = Color(0xFF15803D);
  static const _errorSubtle = Color(0xFFFEF2F2);
  static const _errorText = Color(0xFFB91C1C);

  @override
  Widget build(BuildContext context) {
    final status = plan.budgetStatus;
    final titleStyle = const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w600,
    );
    final bodyStyle = const TextStyle(
      color: Color(0xFF475569),
      fontSize: 14,
      height: 20 / 14,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(plan.optionName, style: titleStyle),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.place_outlined,
            text: plan.trip.destinations.join(', '),
            style: bodyStyle,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.calendar_month_outlined,
            text: '${tripDateRange(plan.trip)} · ${plan.durationLabel}',
            style: bodyStyle,
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.account_balance_wallet_outlined,
            text: 'Chi phí dự kiến: ≈ ${formatThousands(plan.estimate)} ₫',
            style: bodyStyle,
          ),
          const SizedBox(height: 12),
          _BudgetChip(
            status: status,
            successSubtle: _successSubtle,
            successText: _successText,
            errorSubtle: _errorSubtle,
            errorText: _errorText,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: onViewDetail,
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
        ],
      ),
    );
  }
}

class _BudgetChip extends StatelessWidget {
  const _BudgetChip({
    required this.status,
    required this.successSubtle,
    required this.successText,
    required this.errorSubtle,
    required this.errorText,
  });

  final BudgetStatus status;
  final Color successSubtle;
  final Color successText;
  final Color errorSubtle;
  final Color errorText;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              status.comparisonLabel,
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
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

class _AdjustmentsCard extends StatelessWidget {
  const _AdjustmentsCard({required this.adjustments});

  final List<RequestAdjustment> adjustments;

  @override
  Widget build(BuildContext context) {
    final titleStyle = const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w600,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.tune,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text('Những điều chỉnh đề xuất', style: titleStyle)),
            ],
          ),
          if (adjustments.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'Không có điều chỉnh cụ thể. Bạn có thể xem chi tiết '
                'phương án thay thế hoặc chỉnh sửa thông tin chuyến đi.',
                style: TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 13,
                  height: 18 / 13,
                ),
              ),
            ),
          for (final adjustment in adjustments) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 12),
            _AdjustmentItem(adjustment: adjustment),
          ],
        ],
      ),
    );
  }
}

class _AdjustmentItem extends StatelessWidget {
  const _AdjustmentItem({required this.adjustment});

  final RequestAdjustment adjustment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LabeledLine(
          icon: Icons.flag_outlined,
          label: 'Bạn yêu cầu',
          text: adjustment.request,
          labelColor: const Color(0xFF475569),
          textStyle: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        _LabeledLine(
          icon: Icons.info_outline,
          label: 'Nguyên nhân',
          text: adjustment.reason,
          labelColor: const Color(0xFF9A3412),
          textStyle: const TextStyle(
            color: Color(0xFF475569),
            fontSize: 13,
            height: 18 / 13,
          ),
        ),
        const SizedBox(height: 6),
        _LabeledLine(
          icon: Icons.auto_awesome_outlined,
          label: 'AI đề xuất',
          text: adjustment.suggestion,
          labelColor: AppColors.primary,
          textStyle: const TextStyle(
            color: Color(0xFF475569),
            fontSize: 13,
            height: 18 / 13,
          ),
        ),
      ],
    );
  }
}

class _LabeledLine extends StatelessWidget {
  const _LabeledLine({
    required this.icon,
    required this.label,
    required this.text,
    required this.labelColor,
    required this.textStyle,
  });

  final IconData icon;
  final String label;
  final String text;
  final Color labelColor;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: labelColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: labelColor,
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(text, style: textStyle),
            ],
          ),
        ),
      ],
    );
  }
}
