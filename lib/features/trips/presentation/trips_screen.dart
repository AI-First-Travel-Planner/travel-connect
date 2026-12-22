import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../app/launch_store.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../auth/presentation/widgets/verify_banner.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
import '../../profile/presentation/offline_screen.dart';
import '../../trip_create/presentation/story_screen.dart';
import '../../trip_create/presentation/trip_info_screen.dart';

/// Chuyến đi của tôi (RD-11): đang đi, sắp đi, đã đi; trạng thái chờ AI,
/// chờ chọn phương án; quản lý chuyến, đổi ảnh bìa, xoá chuyến.
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int todayIndex(Trip t) => today.difference(DateTime(t.start.year, t.start.month, t.start.day)).inDays;
    bool isGoing(Trip t) {
      final d = todayIndex(t);
      return t.hasPlan && d >= 0 && d < t.dayCount;
    }

    bool isPast(Trip t) => t.hasPlan && todayIndex(t) >= t.dayCount;

    final going = state.trips.where(isGoing).toList();
    final past = state.trips.where(isPast).toList();
    final next = state.trips.where((t) => !isGoing(t) && !isPast(t)).toList().reversed.toList();

    final pendingJobs = [if (state.running != null) state.running!, if (state.results != null) state.results!];
    final offline = LaunchScope.maybeOf(context)?.store.offline;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(L10n.myTrips)),
      floatingActionButton: state.trips.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _showCreate(context),
              tooltip: L10n.newTrip,
              child: const Icon(Icons.add),
            )
          : null,
      body: state.trips.isEmpty && pendingJobs.isEmpty
          ? Column(
              children: [
                const VerifyEmailBanner(),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.luggage_outlined, size: 56, color: AppColors.textSecondary),
                          const SizedBox(height: 12),
                          Text(L10n.tripsEmpty, style: AppTypography.titleMd),
                          const SizedBox(height: 4),
                          Text(L10n.tripsEmptyHint, textAlign: TextAlign.center, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                          const SizedBox(height: 16),
                          AppButton(
                            label: L10n.homePlan,
                            icon: Icons.auto_awesome,
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TripInfoScreen())),
                          ),
                          const SizedBox(height: 4),
                          AppButton(
                            label: L10n.tripsFillManually,
                            variant: AppButtonVariant.text,
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TripInfoScreen())),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                const VerifyEmailBanner(),
                if (offline?.on == true) ...[
                  AppBanner(text: L10n.offlineBadge, tone: AppBannerTone.info),
                  const SizedBox(height: 8),
                ],
                for (final job in pendingJobs) ...[
                  _JobTicket(job: job, onTap: () => _openJob(context, job)),
                ],
                if (going.isNotEmpty) ...[
                  _group(L10n.tripsGoing),
                  for (final t in going) _NowCard(trip: t, todayIndex: todayIndex(t), onTap: () => _open(context, t)),
                ],
                if (next.isNotEmpty) ...[
                  _group(L10n.tripsNext),
                  for (final t in next) _TripTicket(trip: t, onTap: () => _open(context, t), onMenu: () => _menu(context, t)),
                ],
                if (past.isNotEmpty) ...[
                  _group(L10n.tripsPast),
                  for (final t in past) _TripTicket(trip: t, onTap: () => _open(context, t), onMenu: () => _menu(context, t)),
                ],
              ],
            ),
    );
  }

  static Widget _group(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
        child: Text(title, style: AppTypography.titleMd),
      );

  void _open(BuildContext context, Trip trip) {
    final offline = LaunchScope.maybeOf(context)?.store.offline;
    if (offline != null && offline.on && !offline.isDownloaded(trip.id)) {
      showOfflineNeedsNetworkDialog(context, trip: trip.title);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)));
  }

  void _openJob(BuildContext context, PlanningJob job) {
    if (job.done) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => OptionsScreen(job: job)));
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlanningScreen(draft: job.draft, existingJob: job)));
    }
  }

  void _showCreate(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.auto_awesome, color: AppColors.primary),
              title: const Text(L10n.tellAi),
              subtitle: const Text('Kể một câu, AI gợi ý lịch'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StoryScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_outlined, color: AppColors.primary),
              title: const Text(L10n.fillInfo),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TripInfoScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.key_outlined, color: AppColors.primary),
              title: const Text(L10n.joinByCode),
              subtitle: const Text('Sẽ làm ở màn Đi cùng nhau (RD-13)'),
              enabled: false,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  void _menu(BuildContext context, Trip trip) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Quản lý chuyến đi'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => TripInfoScreen(existingTrip: trip)));
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: AppColors.error),
              title: Text('Xoá chuyến đi', style: TextStyle(color: AppColors.error)),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await showAppDialog(
                  context: context,
                  title: 'Xoá chuyến ${trip.title}?',
                  message: 'Chuyến đi, lịch trình và các phương án chờ chọn của chuyến đi này sẽ bị xoá và không khôi phục được.',
                  confirm: 'Xoá',
                  destructive: true,
                );
                if (ok == true && context.mounted) {
                  AppScope.read(context).deleteTrip(trip);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xoá chuyến đi.')));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _JobTicket extends StatelessWidget {
  const _JobTicket({required this.job, required this.onTap});

  final PlanningJob job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = !job.done ? L10n.tripWaitingAi : (job.trip.hasPlan ? 'Đã lưu lịch trình' : L10n.tripWaitingPick);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: AppColors.warningContainer, borderRadius: BorderRadius.circular(12)),
                  child: Icon(job.done ? Icons.auto_awesome : Icons.hourglass_top, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.trip.title, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TripTicket extends StatelessWidget {
  const _TripTicket({required this.trip, required this.onTap, required this.onMenu});

  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final cover = PlaceImage.keyFor(trip.destinations.isEmpty ? 'Đà Lạt' : trip.destinations.first.name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                PlaceImage(name: cover, width: 72, height: 72, borderRadius: AppRadius.sm),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.title, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(
                        trip.hasPlan ? dateRange(trip.start, trip.end) : L10n.tripIdle,
                        style: AppTypography.bodySm.copyWith(color: trip.hasPlan ? AppColors.textSecondary : AppColors.primary),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text('${L10n.dayN}: ${trip.dayCount}', style: AppTypography.captionSm),
                          if (trip.people != null) ...[
                            const SizedBox(width: 12),
                            Text('${trip.people} người', style: AppTypography.captionSm),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onMenu,
                  tooltip: 'Tuỳ chọn',
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NowCard extends StatelessWidget {
  const _NowCard({required this.trip, required this.todayIndex, required this.onTap});

  final Trip trip;
  final int todayIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cover = PlaceImage.keyFor(trip.destinations.isEmpty ? 'Đà Lạt' : trip.destinations.first.name);
    final today = trip.days[todayIndex.clamp(0, trip.days.length - 1)];
    final next = today.stops.where((s) => s.time > 9 * 60 + 30).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 176,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PlaceImage(name: cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppOverlay.scrimShort,
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${L10n.dayOf} ${todayIndex + 1}/${trip.days.length}',
                        style: AppTypography.captionSm.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(trip.title, style: AppTypography.titleLg.copyWith(color: AppColors.onPrimary)),
                      const SizedBox(height: 2),
                      Text(
                        next != null ? '${clock(next.time)} ${next.name}' : L10n.tripNoActivities,
                        style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                      ),
                    ],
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
