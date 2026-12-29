import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/shared/trip_cost/domain/cost_estimate.dart';
import 'cost_estimate_screen.dart';
import 'day_plan_view.dart';

/// Lịch từng ngày của phương án đang xem, trước khi chọn (RD-63, trạng thái detail).
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.job, required this.optionIndex, required this.onChoose, this.choosing});

  final PlanningJob job;
  final int optionIndex;

  /// Đường chọn của màn mở RD-63e (BUG-024). Lựa chọn gửi đi không mang theo chỉnh sửa nên mọi thao tác sửa bị khoá.
  final VoidCallback onChoose;

  /// Khác `null` trong lúc đang gửi lựa chọn.
  final ValueListenable<int?>? choosing;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final PlanOption _option = widget.job.options[widget.optionIndex];

  @override
  Widget build(BuildContext context) {
    final choosing = widget.choosing;
    // Không có AppBar: ảnh bìa có thanh trên riêng, không có tab, La Cà, ba chấm chuyến (TASK-052 FR-T052-1).
    return Scaffold(
      backgroundColor: AppColors.background,
      body: choosing == null
          ? _plan(busy: false)
          : ValueListenableBuilder(valueListenable: choosing, builder: (_, value, _) => _plan(busy: value != null)),
    );
  }

  void _openCost(CostEstimate estimate) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => OptionCostEstimateScreen(estimate: estimate, dayCount: _option.days.length)));

  Widget _plan({required bool busy}) {
    final trip = widget.job.trip;
    final cost = _option.costEstimate;
    return DayPlanView(
      days: _option.days,
      city: trip.destinations.isEmpty ? 'Chuyến mới' : trip.destinations.first.name,
      cityNames: trip.cityNames,
      title: trip.title,
      planName: _option.name,
      start: trip.start,
      people: trip.people ?? widget.job.draft.people ?? 1,
      saved: false,
      serverBacked: true,
      onChoose: widget.onChoose,
      choosing: busy,
      // Phương án không kèm chi phí chi tiết thì ẩn nút, không dựng màn rỗng.
      onCostEstimate: cost == null ? null : () => _openCost(cost),
    );
  }
}
