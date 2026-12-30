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
import '../../../core/widgets/place_image.dart';
import '../../auth/presentation/widgets/verify_banner.dart';

import '../../expenses/presentation/rd22/rd22_wallet_screen.dart';
import '../../community/presentation/rd03_chat_screen.dart';
import '../../itinerary/presentation/rd15/rd15_screen.dart';
import '../../itinerary/presentation/rd66/rd66_screen.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
import '../../profile/presentation/offline_screen.dart';
import '../../trip_create/presentation/story_screen.dart';
import '../../trip_create/presentation/trip_info_screen.dart';
import '../data/rd11_data.dart';
import '../data/rd13_data.dart';
import '../data/rd14_data.dart';
import 'rd13_log_tab.dart';
import 'rd13_members_tab.dart';
import 'rd13_polls_tab.dart';
import 'rd13_style.dart';
import 'rd14_sheets.dart';
import 'rd16_table_screen.dart';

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
      Rd13Data.seed(t);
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

  Future<void> _showCreate(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: AppOverlay.bar,
      barrierDismissible: true,
      builder: (ctx) => Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, AppSpace.s5 + AppSpace.s1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _MenuPill(
                icon: Icons.auto_awesome,
                label: L10n.tellAi,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StoryScreen()));
                  if (mounted) setState(() {});
                },
              ),
              const SizedBox(height: AppSpace.s1),
              _MenuPill(
                icon: Icons.edit_outlined,
                label: L10n.fillInfo,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TripInfoScreen()));
                  if (mounted) setState(() {});
                },
              ),
              const SizedBox(height: AppSpace.s1),
              _MenuPill(
                icon: Icons.key_outlined,
                label: L10n.joinByCode,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Rd13JoinScreen()));
                  if (mounted) setState(() {});
                },
              ),
              const SizedBox(height: AppSpace.s2),
              Semantics(
                button: true,
                label: L10n.close,
                child: Material(
                  color: AppColors.primary,
                  shape: const CircleBorder(),
                  elevation: AppElevation.dialog,
                  child: InkWell(
                    onTap: () => Navigator.pop(ctx),
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.close, color: AppColors.onPrimary, size: 24),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _menu(BuildContext context, Trip trip, RenderBox buttonBox) {
    final scrimColor = AppColors.textPrimary.withValues(alpha: 0.56);
    showDialog<void>(
      context: context,
      barrierColor: scrimColor,
      barrierDismissible: true,
      builder: (ctx) {
        final overlay = Overlay.of(ctx).context;
        final overlayBox = overlay.findRenderObject() as RenderBox;
        final buttonTopLeft = buttonBox.localToGlobal(Offset.zero, ancestor: overlayBox);
        final buttonBottomRight = buttonBox.localToGlobal(
          Offset(buttonBox.size.width, buttonBox.size.height),
          ancestor: overlayBox,
        );
        final screen = overlayBox.size;
        const margin = 8.0;
        const gap = 4.0;
        return CustomSingleChildLayout(
          delegate: _MenuLayoutDelegate(
            anchor: Rect.fromPoints(buttonTopLeft, buttonBottomRight),
            screen: screen,
            margin: margin,
            gap: gap,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SizedBox(height: gap),
              _MenuPill(
                icon: Icons.tune,
                label: L10n.rd11ManageTrip,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _ManageScreen(trip: trip)));
                  if (mounted) setState(() {});
                },
              ),
              const SizedBox(height: gap),
              _MenuPill(
                icon: Icons.image_outlined,
                label: L10n.rd11ChangeCover,
                onTap: () {
                  Navigator.pop(ctx);
                  _openCoverRoll(context, trip, forCover: true);
                },
              ),
              const SizedBox(height: gap),
              _MenuPill(
                icon: Icons.delete_outline,
                label: L10n.rd11DeleteTrip,
                destructive: true,
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDelete(context, trip);
                },
              ),
            ],
          ),
        );
      },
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
          AppIconButton(
            icon: Icons.wallet_outlined,
            label: L10n.rd22WalletTitle,
            selected: true,
            onPressed: () => Rd22WalletScreen.open(context),
          ),
        ],
      ),
      floatingActionButton: state.trips.isNotEmpty
          ? FloatingActionButton(
              key: const ValueKey('rd11Fab'),
              onPressed: () => _showCreate(context),
              tooltip: L10n.rd11NewTrip,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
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
                      onTap: () => Rd66Screen.open(
                        context,
                        Rd66OpenArgs(
                          trip: t,
                          dayIndex: _todayIndex(t),
                          onChanged: () => setState(() {}),
                        ),
                      ),
                      onMenu: (box) => _menu(context, t, box),
                    ),
                ],
                if (next.isNotEmpty) ...[
                  _group(L10n.tripsNext),
                  for (final t in next)
                    _TripTicket(
                      trip: t,
                      offline: offline?.on == true && !(offline?.isDownloaded(t.id) ?? false),
                      onTap: () => _open(context, t),
                      onMenu: (box) => _menu(context, t, box),
                    ),
                ],
                if (past.isNotEmpty) ...[
                  _group(L10n.tripsPast),
                  for (final t in past)
                    _TripTicket(
                      trip: t,
                      offline: offline?.on == true && !(offline?.isDownloaded(t.id) ?? false),
                      onTap: () => _open(context, t),
                      onMenu: (box) => _menu(context, t, box),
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

class _MenuLayoutDelegate extends SingleChildLayoutDelegate {
  const _MenuLayoutDelegate({
    required this.anchor,
    required this.screen,
    required this.margin,
    required this.gap,
  });

  final Rect anchor;
  final Size screen;
  final double margin;
  final double gap;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => BoxConstraints(
        minWidth: 0,
        maxWidth: screen.width - 2 * margin,
        minHeight: 0,
        maxHeight: screen.height - 2 * margin,
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = size.width - margin - childSize.width;
    final maxTop = size.height - margin - childSize.height;
    final preferredRight = anchor.right + gap;
    final left = (preferredRight - childSize.width).clamp(margin, maxLeft);
    final below = anchor.bottom + gap;
    final above = anchor.top - gap - childSize.height;
    final top = below > maxTop && above >= margin ? above : below;
    return Offset(left, top.clamp(margin, maxTop));
  }

  @override
  bool shouldRelayout(covariant _MenuLayoutDelegate oldDelegate) =>
      anchor != oldDelegate.anchor || screen != oldDelegate.screen;
}

class _MenuPill extends StatelessWidget {
  const _MenuPill({required this.icon, required this.label, required this.onTap, this.destructive = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final fg = destructive ? AppColors.error : AppColors.textPrimary;
    return Semantics(
      button: true,
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSize.touchMin / 2),
          elevation: AppElevation.dialog,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSize.touchMin / 2),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s4, AppSpace.s1),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.surfaceVariant,
                    child: Icon(icon, size: 22, color: destructive ? AppColors.error : AppColors.primary),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Flexible(
                    child: Text(
                      label,
                      style: AppTypography.label.copyWith(color: fg, fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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

class _ManageScreen extends StatefulWidget {
  const _ManageScreen({required this.trip});

  final Trip trip;

  @override
  State<_ManageScreen> createState() => _ManageScreenState();
}

class _ManageScreenState extends State<_ManageScreen> {
  Trip get trip => widget.trip;

  late final List<String> _tabs = [
    'members',
    if (trip.hasPlan) 'polls',
    'log',
    'manage',
  ];
  late int _selectedTab = _tabs.length - 1;

  @override
  void initState() {
    super.initState();
    Rd13Data.seed(trip);
  }

  void _openTab(String tab) {
    final index = _tabs.indexOf(tab);
    if (index >= 0) setState(() => _selectedTab = index);
  }

  Future<void> _go(BuildContext context, Widget next) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => next));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rd13 = Rd13Data.stateOf(trip.id);
    final current = _tabs[_selectedTab];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
        title: Text(trip.title, style: AppTypography.titleLg, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Rd13Style.subNav(
            [
              (L10n.rd13TabMembers, 'members', current == 'members', false),
              if (trip.hasPlan) (L10n.rd13TabPolls, 'polls', current == 'polls', false),
              (L10n.rd13TabActivity, 'log', current == 'log', rd13.clash != null),
              (L10n.rd13TabManage, 'manage', current == 'manage', false),
            ],
            _openTab,
          ),
          const Divider(height: 1),
          Expanded(
            child: switch (current) {
              'members' => Rd13MembersTab(trip: trip, onChanged: () => setState(() {}), embedded: true),
              'polls' => Rd13PollsTab(trip: trip, onChanged: () => setState(() {}), embedded: true),
              'log' => Rd13LogTab(
                trip: trip,
                onChanged: () => setState(() {}),
                onOpenTab: _openTab,
                embedded: true,
              ),
              _ => _manageBody(context),
            },
          ),
        ],
      ),
    );
  }

  Widget _manageBody(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
      children: [
        
        _RowBox(
          children: [
            _ManageRow(
              icon: Icons.chat_bubble_outline,
              label: L10n.rd11Chat,
              onTap: () => Rd03Flow.openGroup(context, trip: trip, onChanged: () => setState(() {})),
            ),
            _ManageRow(
              icon: Icons.share_outlined,
              label: L10n.rd11ShareTrip,
              onTap: () => Rd14Flow.openShare(context: context, trip: trip, onChanged: () => setState(() {})),
              subtitle: Rd14Data.stateOf(trip).see == TripPrivacy.me ? null : Rd14Data.privacyLabel(Rd14Data.stateOf(trip).see),
            ),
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
              _ManageRow(icon: Icons.video_file_outlined, label: L10n.rd11Recap, onTap: () => Rd15Screen.open(context, Rd15OpenArgs(trip: trip))),
              _ManageRow(icon: Icons.file_download_outlined, label: L10n.rd11ExportItinerary, onTap: () => Rd16Flow.openChoice(context: context, trip: trip)),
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
  const _ManageRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                child: Row(
                  children: [
                    Icon(icon, size: 22, color: destructive ? AppColors.error : AppColors.primary),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: AppTypography.bodyMd.copyWith(
                              color: destructive ? AppColors.error : AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpace.s1),
                            Text(
                              subtitle!,
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (!destructive) Icon(Icons.chevron_right, size: 16, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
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
  final ValueChanged<RenderBox> onMenu;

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
                      onMenu(box);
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
  final ValueChanged<RenderBox> onMenu;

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
                      onMenu(box);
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
