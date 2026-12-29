import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../trip_create/presentation/trip_info_screen.dart';
import '../../trips/presentation/rd11_memory_tab.dart';
import '../../trips/presentation/rd11_notes_tab.dart';
import '../../trips/presentation/rd13_shell.dart';
import '../../trips/presentation/rd14_sheets.dart';
import '../../assistant/presentation/assistant_screen.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
import 'day_plan_view.dart';
import '../../community/presentation/rd10_shared_trip_screen.dart';
import 'rd65/rd65_screen.dart';
import '../../community/data/rd10_data.dart';
import '../../expenses/presentation/rd22/rd22_spend_tab.dart';

/// Lịch trình đã lưu của một chuyến (RD-63, trạng thái itinerary) kèm các tab
/// Chi tiêu, Kỷ niệm, Ghi chú của chuyến (RD-22, RD-11).
class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key, required this.trip});

  final Trip trip;

  static Widget spend({required Trip trip}) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(title: Text(trip.title)),
    body: SafeArea(child: Rd22SpendTab(trip: trip)),
  );

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  String _tab = 'itinerary';

  void _redo(Trip trip) {
    final state = AppScope.read(context);
    if (state.running != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      return;
    }
    final pending = state.pendingFor(trip);
    if (pending != null) {
      if (pending.done) {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => OptionsScreen(job: pending)));
      } else {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: pending.draft, existingJob: pending)));
      }
      return;
    }
    final job = PlanningJob(draft: trip.toDraft(), trip: trip);
    state.startPlanning(job);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: job.draft, existingJob: job)));
  }

  @override
  Widget build(BuildContext context) {
    final trips = AppScope.of(context).trips;
    final trip = trips.firstWhere((t) => t.id == widget.trip.id, orElse: () => widget.trip);
    final origin = Rd10Data.copyOf(trip.id.toString());

    if (!trip.hasPlan) {
      return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(trip.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.event_note, size: 48, color: AppColors.textMuted),
                const SizedBox(height: 12),
                Text(L10n.tripIdle, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TripInfoScreen(existingTrip: trip)),
                  ),
                  child: const Text(L10n.infoTripInfo),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: switch (_tab) {
        'spend' => Rd22SpendTab(trip: trip),
        'memory' => Rd11MemoryTab(trip: trip),
        'notes' => Rd11NotesTab(trip: trip),
        _ => DayPlanView(
            expenseTrip: trip,
            days: trip.days,
            city: trip.destinations.isEmpty ? 'Chuyến mới' : trip.destinations.first.name,
            planName: trip.planName ?? '',
            start: trip.start,
            people: trip.people ?? 1,
            saved: true,
            bleed: true,
            mismatch: trip.planMismatch,
            originLabel: origin == null ? null : L10n.rd10FromAuthorName(Rd10Data.of(origin)?.author ?? ''),
            onOrigin: origin == null ? null : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => Rd10SharedTripScreen(tripId: origin, onChanged: () => setState(() {})))),
            onRedo: () => _redo(trip),
            onBack: () => Navigator.of(context).maybePop(),
            onBarAction: (value) {
              if (value == 'manage') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TripInfoScreen(existingTrip: trip)),
                );
              } else if (value == 'members') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => Rd13Shell(trip: trip, initialTab: 'members', onChanged: () => setState(() {}))),
                );
              } else if (value == 'share') {
                Rd14Flow.openShare(context: context, trip: trip, onChanged: () => setState(() {}));
              }
            },
            onAssistant: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AssistantScreen(trip: trip)),
            ),
            onTabs: (t) => setState(() => _tab = t),
            onOptimize: () => Rd65Screen.openGoal(
              context,
              args: Rd65OpenArgs(
                days: trip.days,
                city: trip.destinations.isEmpty ? 'Chuyến mới' : trip.destinations.first.name,
                people: trip.people ?? 1,
                stayIndex: trip.stayIndex,
                budget: trip.budget,
                onApplied: (result) {
                  setState(() {
                    for (var i = 0; i < trip.days.length && i < result.days.length; i++) {
                      trip.days[i].stops
                        ..clear()
                        ..addAll(result.days[i].stops);
                      trip.days[i].moves
                        ..clear()
                        ..addAll(result.days[i].moves);
                    }
                    trip.stayIndex = result.stayIndex;
                  });
                },
              ),
            ),
          ),
      },
    );
  }
}
