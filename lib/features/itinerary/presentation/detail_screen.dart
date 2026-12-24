import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import 'day_plan_view.dart';

/// Lịch từng ngày của phương án đang xem, trước khi chọn (RD-63, trạng thái detail).
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.job, required this.optionIndex, this.onChoose, this.choosing});

  final PlanningJob job;
  final int optionIndex;

  /// Đường chọn của màn mở RD-63e, chỉ có với lượt trên máy chủ (BUG-024): khi đó mọi thao tác sửa bị khoá vì
  /// lựa chọn gửi đi không mang theo chỉnh sửa. `null` là dữ liệu giả: lưu và sửa trên máy.
  final VoidCallback? onChoose;

  /// Khác `null` trong lúc đang gửi lựa chọn.
  final ValueListenable<int?>? choosing;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final PlanOption _option = widget.job.options[widget.optionIndex];

  void _choose() {
    showAppDialog(
      context: context,
      title: '${L10n.optionsPickTitle} “${_option.name}”?',
      message: L10n.optionsPickBody,
      cancel: L10n.optionsReview,
      confirm: L10n.optionsChoose,
    ).then((ok) {
      if (ok != true || !mounted) return;
      AppScope.read(context).savePlan(widget.job.trip, _option);
      Navigator.of(context).popUntil((r) => r.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.optionsSaved)));
    });
  }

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

  Widget _plan({required bool busy}) {
    final trip = widget.job.trip;
    return DayPlanView(
      days: _option.days,
      city: trip.destinations.isEmpty ? 'Chuyến mới' : trip.destinations.first.name,
      title: trip.title,
      planName: _option.name,
      start: trip.start,
      people: trip.people ?? widget.job.draft.people ?? 1,
      saved: false,
      serverBacked: widget.onChoose != null,
      onChoose: widget.onChoose ?? _choose,
      choosing: busy,
    );
  }
}
