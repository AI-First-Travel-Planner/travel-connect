import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import 'day_plan_view.dart';
import 'itinerary_screen.dart';
import 'rd64/rd64_screen.dart';

/// Lịch từng ngày của phương án đang xem, trước khi chọn (RD-63, trạng thái detail).
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.job, required this.optionIndex});

  final PlanningJob job;
  final int optionIndex;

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
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final trip = widget.job.trip;
      AppScope.read(context).savePlan(trip, _option);
      navigator.popUntil((r) => r.isFirst);
      navigator.push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)));
      messenger.showSnackBar(const SnackBar(content: Text(L10n.optionsSaved)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.job.trip;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(trip.title),
        actions: [
          IconButton(
            onPressed: () => Rd64Screen.open(
              context,
              args: Rd64OpenArgs(
                trip: trip,
                days: _option.days,
                people: trip.people ?? widget.job.draft.people ?? 1,
                city: trip.destinations.isEmpty ? 'Chuyến mới' : trip.destinations.first.name,
              ),
            ),
            tooltip: L10n.estimateCost,
            icon: const Icon(Icons.payments_outlined),
          ),
        ],
      ),
      body: DayPlanView(
        days: _option.days,
        city: trip.destinations.isEmpty ? 'Chuyến mới' : trip.destinations.first.name,
        planName: _option.name,
        start: trip.start,
        people: trip.people ?? widget.job.draft.people ?? 1,
        saved: false,
        onChoose: _choose,
      ),
    );
  }
}
