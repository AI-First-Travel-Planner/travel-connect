import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../app/launch_store.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../auth/presentation/widgets/verify_banner.dart';
import '../../../core/widgets/place_image.dart';

import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
import '../../profile/presentation/offline_screen.dart';
import '../../trip_create/presentation/story_screen.dart';
import '../../trip_create/presentation/trip_info_screen.dart';
import '../data/rd11_data.dart';
import 'rd11_memory_tab.dart';
import 'rd11_notes_tab.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  int _todayIndex(Trip t) => DateTime.now().difference(DateTime(t.start.year, t.start.month, t.start.day)).inDays;

  bool _isGoing(Trip t) => t.hasPlan && _todayIndex(t) >= 0 && _todayIndex(t) < t.dayCount;
  bool _isPast(Trip t) => t.hasPlan && _todayIndex(t) >= t.dayCount;

  @override
  void initState() {
    super.initState();
    for (final t in AppScope.read(context).trips) {
      Rd11Data.seed(t);
    }
  }

  void _open(BuildContext context, Trip trip) async {
    final offline = LaunchScope.maybeOf(context)?.store.offline;
    if (offline != null && offline.on && !offline.isDownloaded(trip.id)) {
      showOfflineNeedsNetworkDialog(context, trip: trip.title);
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ItineraryScreen(trip: trip)));
    if (mounted) setState(() {});
  }

  void _openJob(BuildContext context, PlanningJob job) {
    if (job.done) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OptionsScreen(job: job)));
    } else {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PlanningScreen(draft: job.draft, existingJob: job)));
    }
  }

  void _openTab(BuildContext context, Trip trip, String tab) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => switch (tab) {
      'notes' => Rd11NotesTab(trip: trip),
      'memory' => Rd11MemoryTab(trip: trip),
      _ => ItineraryScreen(trip: trip),
    }));
  }

  Future<void> _showCreate(BuildContext context) {
    return showModalBottomSheet<void>(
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
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StoryScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_outlined, color: AppColors.primary),
              title: const Text(L10n.fillInfo),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TripInfoScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.key_outlined, color: AppColors.primary),
              title: const Text(L10n.joinByCode),
              subtitle: const Text('Sẽ làm ở màn Đi cùng nhau'),
              enabled: false,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _menu(BuildContext context, Trip trip, Offset anchor) {
    final screen = MediaQuery.sizeOf(context);
    final menuHeight = 3 * AppSize.touchMin + 40;
    final right = (screen.width - anchor.dx + 8).clamp(8.0, screen.width - 16.0);
    final below = anchor.dy + 8;
    final above = anchor.dy - menuHeight - 8;
    final top = below + menuHeight > screen.height - 8 && above >= 8 ? above : below;
    return showDialog<void>(
      context: context,
      barrierColor: AppOverlay.transparent,
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.pop(ctx),
              behavior: HitTestBehavior.opaque,
            ),
          ),
          Positioned(
            right: right,
            top: top,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: screen.width - 16),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                elevation: AppElevation.dialog,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MenuAction(
                      icon: Icons.tune,
                      label: L10n.rd11ManageTrip,
                      onTap: () async {
                        if (ctx.mounted) Navigator.pop(ctx);
                        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _ManageScreen(trip: trip)));
                        if (mounted) setState(() {});
                      },
                    ),
                    Divider(height: 1, color: AppColors.surfaceVariant),
                    _MenuAction(
                      icon: Icons.image_outlined,
                      label: L10n.rd11ChangeCover,
                      onTap: () {
                        if (ctx.mounted) Navigator.pop(ctx);
                        _openCoverRoll(context, trip, forCover: true);
                      },
                    ),
                    Divider(height: 1, color: AppColors.surfaceVariant),
                    _MenuAction(
                      icon: Icons.delete_outline,
                      label: L10n.rd11DeleteTrip,
                      destructive: true,
                      onTap: () {
                        if (ctx.mounted) Navigator.pop(ctx);
                        _confirmDelete(context, trip);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCoverRoll(BuildContext context, Trip trip, {required bool forCover}) {
    return showAppSheet<void>(
      context: context,
      child: _CoverRollSheet(
        photo: forCover ? Rd11Data.coverOf(trip) : '',
        title: forCover ? L10n.rd11CoverTitle : L10n.rd11ChoosePhoto,
        onPick: (p) {
          if (forCover) {
            setState(() => Rd11Data.covers[trip.id] = p);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd11CoverDone)));
          } else {
            Navigator.pop(context, p);
          }
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Trip trip) async {
    final ok = await showAppDialog(
      context: context,
      title: '${L10n.rd11DeleteTitle} ${trip.title}?',
      message: L10n.rd11DeleteBody,
      cancel: L10n.cancel,
      confirm: L10n.rd11DeleteConfirm,
      destructive: true,
    );
    if (ok == true && context.mounted) {
      final app = AppScope.read(context);
      app.deleteTrip(trip);
    }
  }

  @override
  Widget build(BuildContext context) {
    for (final t in AppScope.of(context).trips) {
      Rd11Data.seed(t);
    }
    final state = AppScope.of(context);
    final offline = LaunchScope.maybeOf(context)?.store.offline;

    final going = state.trips.where(_isGoing).toList();
    final past = state.trips.where(_isPast).toList();
    final next = state.trips.where((t) => !_isGoing(t) && !_isPast(t)).toList().reversed.toList();

    final pendingJobs = [if (state.running != null) state.running!, if (state.results != null) state.results!];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
        title: const Text(L10n.myTrips, style: AppTypography.titleLg),
        actions: [
          if (state.trips.any((t) => t.hasPlan))
            AppIconButton(
              icon: Icons.wallet_outlined,
              label: L10n.tabsSpend,
              onPressed: () {
                final first = state.trips.firstWhere((t) => t.hasPlan);
                _openTab(context, first, 'spend');
              },
            ),
        ],
      ),
      floatingActionButton: state.trips.isNotEmpty
          ? FloatingActionButton(
              key: const ValueKey('rd11Fab'),
              onPressed: () => _showCreate(context),
              tooltip: L10n.rd11NewTrip,
              child: const Icon(Icons.add),
            )
          : null,
      body: state.trips.isEmpty && pendingJobs.isEmpty
          ? _EmptyTrips(onPlan: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TripInfoScreen())))
          : ListView(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 110),
              children: [
                const VerifyEmailBanner(),
                if (offline?.on == true) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    child: AppBanner(text: L10n.offlineBadge, tone: AppBannerTone.info),
                  ),
                  const SizedBox(height: AppSpace.s2),
                ],
                for (final job in pendingJobs) ...[
                  _JobTicket(job: job, onTap: () => _openJob(context, job)),
                ],
                if (going.isNotEmpty) ...[
                  _group(L10n.tripsGoing),
                  for (final t in going)
                    _NowCard(
                      trip: t,
                      todayIndex: _todayIndex(t),
                      onTap: () => _open(context, t),
                      onMenu: (anchor) => _menu(context, t, anchor),
                    ),
                ],
                if (next.isNotEmpty) ...[
                  _group(L10n.tripsNext),
                  for (final t in next)
                    _TripTicket(
                      trip: t,
                      offline: offline?.on == true && !(offline?.isDownloaded(t.id) ?? false),
                      onTap: () => _open(context, t),
                      onMenu: (anchor) => _menu(context, t, anchor),
                    ),
                ],
                if (past.isNotEmpty) ...[
                  _group(L10n.tripsPast),
                  for (final t in past)
                    _TripTicket(
                      trip: t,
                      offline: offline?.on == true && !(offline?.isDownloaded(t.id) ?? false),
                      onTap: () => _open(context, t),
                      onMenu: (anchor) => _menu(context, t, anchor),
                    ),
                ],
              ],
            ),
    );
  }

  static Widget _group(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, AppSpace.s2),
        child: Text(title, style: AppTypography.titleLg),
      );
}

class _MenuAction extends StatelessWidget {
  const _MenuAction({required this.icon, required this.label, required this.onTap, this.destructive = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
            child: Row(
              children: [
                Icon(icon, size: 22, color: destructive ? AppColors.error : AppColors.primary),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.bodyMd.copyWith(
                      color: destructive ? AppColors.error : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _CoverRollSheet extends StatelessWidget {
  const _CoverRollSheet({required this.photo, required this.title, required this.onPick});

  final String photo;
  final String title;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary))),
              AppIconButton(icon: Icons.close, label: L10n.rd11Close, onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          SingleChildScrollView(
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 1,
              ),
              itemCount: Rd11Data.roll.length,
              itemBuilder: (_, i) {
                final p = Rd11Data.roll[i];
                final selected = p == photo;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: '${L10n.rd11PhotoLabel} ${i + 1}',
                  child: Material(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onPick(p),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          PlaceImage(name: p),
                          if (selected)
                            Positioned(
                              right: AppSpace.s2,
                              top: AppSpace.s2,
                              child: Container(
                                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surface),
                                child: Icon(Icons.check_circle, size: 24, color: AppColors.primary),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ManageScreen extends StatelessWidget {
  const _ManageScreen({required this.trip});

  final Trip trip;

  Future<void> _go(BuildContext context, Widget next) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
        title: Text(trip.title, style: AppTypography.titleLg, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
        children: [
          _RowBox(
            children: [
              _ManageRow(icon: Icons.chat_bubble_outline, label: L10n.rd11Chat, onTap: () => _go(context, ItineraryScreen(trip: trip))),
              _ManageRow(icon: Icons.share_outlined, label: L10n.rd11ShareTrip, onTap: () {}, connector: L10n.rd11PendingConnector),
              _ManageRow(
                icon: Icons.image_outlined,
                label: L10n.rd11ChangeCover,
                onTap: () => showAppSheet<void>(
                  context: context,
                  child: _CoverRollSheet(
                    photo: Rd11Data.coverOf(trip),
                    title: L10n.rd11CoverTitle,
                    onPick: (p) {
                      Rd11Data.covers[trip.id] = p;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd11CoverDone)));
                    },
                  ),
                ),
              ),
              _ManageRow(
                icon: Icons.calendar_month_outlined,
                label: L10n.rd11DestinationsAndDates,
                onTap: () => _go(context, TripInfoScreen(existingTrip: trip)),
              ),
            ],
          ),
          if (trip.hasPlan) ...[
            const SizedBox(height: AppSpace.s2),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s1, AppSpace.s2),
              child: Text(L10n.rd11TellTrip, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
            ),
            _RowBox(
              children: [
                _ManageRow(icon: Icons.video_file_outlined, label: L10n.rd11Recap, onTap: () {}, connector: L10n.rd11PendingConnector),
                _ManageRow(icon: Icons.file_download_outlined, label: L10n.rd11ExportItinerary, onTap: () {}, connector: L10n.rd11PendingConnector),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.s2),
          _RowBox(
            children: [
              _ManageRow(
                icon: Icons.delete_outline,
                label: L10n.rd11DeleteTrip,
                destructive: true,
                onTap: () async {
                  final ok = await showAppDialog(
                    context: context,
                    title: '${L10n.rd11DeleteTitle} ${trip.title}?',
                    message: L10n.rd11DeleteBody,
                    cancel: L10n.cancel,
                    confirm: L10n.rd11DeleteConfirm,
                    destructive: true,
                  );
                  if (ok == true && context.mounted) {
                    AppScope.read(context).deleteTrip(trip);
                    Navigator.of(context).pop();
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RowBox extends StatelessWidget {
  const _RowBox({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppShadows.card,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      );
}

class _ManageRow extends StatelessWidget {
  const _ManageRow({required this.icon, required this.label, required this.onTap, this.destructive = false, this.connector});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
  final String? connector;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          InkWell(
            onTap: connector != null
                ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label: $connector')))
                : onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                child: Row(
                  children: [
                    Icon(icon, size: 22, color: destructive ? AppColors.error : AppColors.primary),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Text(
                        label,
                        style: AppTypography.bodyMd.copyWith(
                          color: destructive ? AppColors.error : AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (!destructive) Icon(Icons.chevron_right, size: 16, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
          if (connector == null || true)
            Divider(height: 1, color: AppColors.surfaceVariant),
        ],
      );
}

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips({required this.onPlan});

  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const VerifyEmailBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, 72, AppSpace.s5, AppSpace.s6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppMascot(size: 132, mood: MascotMood.hi),
                  const SizedBox(height: AppSpace.s3),
                  Text(L10n.tripsEmpty, textAlign: TextAlign.center, style: AppTypography.titleLg),
                  const SizedBox(height: AppSpace.s1),
                  Text(L10n.tripsEmptyHint, textAlign: TextAlign.center, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: AppSpace.s3),
                  AppButton(label: L10n.homePlan, icon: Icons.auto_awesome, onPressed: onPlan),
                  const SizedBox(height: AppSpace.s1),
                  AppButton(label: L10n.tripsFillManually, variant: AppButtonVariant.text, onPressed: onPlan),
                ],
              ),
            ),
          ),
        ],
      );
}

class _JobTicket extends StatelessWidget {
  const _JobTicket({required this.job, required this.onTap});

  final PlanningJob job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = !job.done ? L10n.tripWaitingAi : (job.trip.hasPlan ? 'Đã lưu lịch trình' : L10n.tripWaitingPick);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s1),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.s3),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: AppColors.warningContainer, borderRadius: BorderRadius.circular(12)),
                  child: Icon(job.done ? Icons.auto_awesome : Icons.hourglass_top, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.trip.title, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.primary)),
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
  const _TripTicket({required this.trip, required this.offline, required this.onTap, required this.onMenu});

  final Trip trip;
  final bool offline;
  final VoidCallback onTap;
  final ValueChanged<Offset> onMenu;

  @override
  Widget build(BuildContext context) {
    final photo = Rd11Data.photoOf(trip);
    final status = Rd11Data.statusOf(trip, offline: offline);
    final statusColor = Rd11Data.statusColor(trip, offline: offline);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 136),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4 + 2, AppSpace.s4, 14, AppSpace.s4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(trip.title, style: AppTypography.titleLg, maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: AppSpace.s1),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (offline || !trip.hasPlan || trip.planMismatch)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 5),
                                    child: Icon(
                                      offline ? Icons.wifi_off : !trip.hasPlan ? Icons.calendar_today_outlined : Icons.warning_amber_rounded,
                                      size: 16,
                                      color: statusColor,
                                    ),
                                  ),
                                Flexible(
                                  child: Text(
                                    status,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodySm.copyWith(
                                      color: statusColor,
                                      fontWeight: (offline || !trip.hasPlan || trip.planMismatch) ? FontWeight.w600 : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpace.s3),
                            Row(
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: '${L10n.rd11DayCount} ', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                                      TextSpan(text: '${trip.dayCount}', style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpace.s5),
                                if (trip.people != null)
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(text: '${L10n.rd11PeopleCount} ', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                                        TextSpan(text: '${trip.people}', style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.s2),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: PlaceImage(name: photo, width: 104, height: 108),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 136,
            top: 4,
            child: Builder(
              builder: (buttonContext) => Semantics(
                button: true,
                label: 'Tuỳ chọn chuyến ${trip.title}',
                child: Material(
                  color: AppOverlay.transparent,
                  child: InkWell(
                    onTap: () {
                      final box = buttonContext.findRenderObject() as RenderBox;
                      onMenu(box.localToGlobal(Offset.zero));
                    },
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: AppSize.touchMin,
                      height: AppSize.touchMin,
                      child: Icon(Icons.more_vert, color: AppColors.textMuted),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NowCard extends StatelessWidget {
  const _NowCard({required this.trip, required this.todayIndex, required this.onTap, required this.onMenu});

  final Trip trip;
  final int todayIndex;
  final VoidCallback onTap;
  final ValueChanged<Offset> onMenu;

  @override
  Widget build(BuildContext context) {
    final photo = Rd11Data.photoOf(trip);
    final today = trip.days[todayIndex.clamp(0, trip.days.length - 1)];
    final next = today.stops.where((s) => s.time > 570).firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s2),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 224,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PlaceImage(name: photo),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: AppOverlay.scrim,
                          stops: [0, 0.6, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpace.s4,
                      right: AppSpace.s4,
                      bottom: AppSpace.s3 + 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                            child: Text(
                              '${L10n.dayOf} ${todayIndex + 1}/${trip.days.length}',
                              style: AppTypography.caption.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: AppSpace.s1),
                          Text(trip.title, style: AppTypography.titleXl.copyWith(color: AppColors.onPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text(
                            next != null ? '${clock(next.time)} ${next.name}' : L10n.tripNoActivities,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.onPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            top: 4,
            child: Builder(
              builder: (buttonContext) => Semantics(
                button: true,
                label: 'Tuỳ chọn chuyến ${trip.title}',
                child: Material(
                  color: AppOverlay.transparent,
                  child: InkWell(
                    onTap: () {
                      final box = buttonContext.findRenderObject() as RenderBox;
                      onMenu(box.localToGlobal(Offset.zero));
                    },
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: AppSize.touchMin,
                      height: AppSize.touchMin,
                      child: Icon(Icons.more_vert, color: AppColors.onPrimary),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
