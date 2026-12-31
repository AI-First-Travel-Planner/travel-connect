import 'package:flutter/material.dart';

import '../../../app/account_scope.dart';
import '../../../app/app_state.dart';
import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/verify_email_banner.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
import '../../profile/presentation/offline_screen.dart';
import '../../share/presentation/share_trip_sheet.dart';
import '../../trip_create/presentation/trip_info_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/format/date_time_format.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../core/shared/trip_members/domain/trip_access.dart';
import '../../../core/shared/trip_members/domain/trip_members.dart';
import '../../../core/shared/trip_members/presentation/trip_member_actions.dart';
import '../../../core/shared/trip_members/state/my_join_requests_controller.dart';
import '../../../core/shared/trip_members/state/trip_members_providers.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/app_mascot.dart';
import 'reopen_options_screen.dart';
import 'trip_delete_flow.dart';
import 'trip_manage_screen.dart';

/// Dòng được chọn trong menu ba chấm của một chuyến.
enum _TripMenuAction { manage, share, deleteOrLeave }

class TripsScreen extends ConsumerStatefulWidget {
  const TripsScreen({super.key, this.today});
  final DateTime? today;
  @override
  ConsumerState<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends ConsumerState<TripsScreen> {
  late final AppTripSource source;
  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    source = widget.today == null ? AppTripSource.of(state) : AppTripSource(state, today: widget.today);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final provider = tripListControllerProvider(source);
    final value = ref.watch(provider);
    // Lỗi đọc yêu cầu thì ẩn dòng chờ, danh sách chuyến vẫn dùng được.
    final requests = ref.watch(myJoinRequestsProvider).value ?? const <MyJoinRequest>[];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l.tripsTitle)),
      floatingActionButton: value.hasError || value.value?.items.isNotEmpty != true
          ? null
          : FloatingActionButton(
              tooltip: l.tripsNewFab,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              shape: const CircleBorder(),
              onPressed: () => _showCreate(context),
              child: const Icon(Icons.add),
            ),
      body: Column(
        children: [
          _verifyBanner(),
          Expanded(
            child: AsyncStateView<TripListResult>(
              value: value,
              onRetry: () => ref.invalidate(provider),
              // RD-11b có thêm câu hướng dẫn và hành động phụ.
              isEmpty: (_) => false,
              data: (page) => page.items.isEmpty ? _empty(requests) : _list(page.items, requests),
            ),
          ),
        ],
      ),
    );
  }

  /// Dải nhắc xác minh (RD-72d) trên cùng thân màn, ở mọi nhánh danh sách. Chữ lớn thì cuộn trong
  /// phần trên màn, không đẩy danh sách ra ngoài.
  Widget _verifyBanner() {
    final account = AccountScope.maybeOf(context);
    if (account == null || !account.showVerifyBanner) return const SizedBox.shrink();
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.4),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s2),
        child: VerifyEmailBanner(busy: account.busy, onResend: () => account.resend(context)),
      ),
    );
  }

  /// Chuyến người khác tôi đã xin vào, chờ đồng ý.
  List<Widget> _waiting(List<MyJoinRequest> requests) => [
    for (final request in requests)
      Padding(
        key: ValueKey(request.id),
        padding: const EdgeInsets.only(bottom: AppSpace.s3),
        child: JoinRequestRow(request: request),
      ),
  ];

  Widget _empty(List<MyJoinRequest> requests) {
    final l = context.l10n;
    void create() => _push(const TripInfoScreen());
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ..._waiting(requests),
            const ExcludeSemantics(child: AppMascot(size: 132, mood: MascotMood.hi)),
            Text(l.tripsEmpty, style: AppTypography.titleMd, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(l.tripsEmptyHint, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            AppButton(label: l.tripsPlanWithAi, onPressed: create),
            AppButton(label: l.tripsFillManually, variant: AppButtonVariant.text, onPressed: create),
          ],
        ),
      ),
    );
  }

  Widget _list(List<TripSummary> items, List<MyJoinRequest> requests) {
    final l = context.l10n;
    final groups = <TripPhase, List<TripSummary>>{};
    final children = _waiting(requests);
    for (final item in items) {
      if (item.isPending) {
        final name = item.membership.ownerDisplayName ?? l.notDetermined;
        children.add(
          ListTile(title: Text(l.tripsPendingTitle(name)), subtitle: Text(l.tripsPendingSubtitle(name))),
        );
      } else {
        groups.putIfAbsent(item.phase ?? TripPhase.unknown, () => []).add(item);
      }
    }
    for (final phase in TripPhase.values) {
      final rows = groups[phase];
      if (rows == null) continue;
      final label = switch (phase) {
        TripPhase.ongoing => l.tripsGoing,
        TripPhase.upcoming => l.tripsNext,
        TripPhase.past => l.tripsPast,
        TripPhase.unknown => l.tripsGroupUnknown,
      };
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(label, style: AppTypography.titleMd),
        ),
      );
      for (final row in rows) {
        children.add(
          _TripCard(key: ValueKey(row.id), trip: row, onTap: () => _open(row), onMenu: () => _menu(row)),
        );
      }
    }
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), children: children);
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    // Hết phiên thì mọi màn cùng đóng: màn này còn trượt ra nhưng không phải người dùng quay lại (BUG-041).
    if (mounted && LaunchScope.maybeOf(context)?.store.signedIn != false) {
      ref.invalidate(tripListControllerProvider(source));
      ref.invalidate(myJoinRequestsProvider);
    }
  }

  void _open(TripSummary row) {
    final trip = source.resolve(row.id);
    final offline = LaunchScope.maybeOf(context)?.store.offline;
    if (offline != null && offline.on && (trip == null || !offline.isDownloaded(trip.id))) {
      showOfflineNeedsNetworkDialog(context, trip: row.title ?? context.l10n.notDetermined);
      return;
    }
    // Mọi dòng ở RD-11 là chuyến trên máy chủ (TASK-019): lượt AI đang chạy hoặc chờ chọn trong phiên vẫn mở
    // RD-61, RD-62; còn lại đọc lịch từ máy chủ, không dùng lịch của AppState (TASK-051 FR-T051-2).
    final state = source.state;
    if (trip != null && state.running?.trip.id == trip.id) {
      final job = state.running!;
      _push(PlanningScreen(draft: job.draft, existingJob: job));
    } else if (trip != null && state.results?.trip.id == trip.id) {
      _push(OptionsScreen(job: state.results!));
    } else if (row.scheduleStatus == ScheduleStatus.optionsReady && row.myRole.canManageTrip) {
      // Phiên không còn `results` nhưng máy chủ còn phương án chờ chọn: mở lại RD-62 theo `planning.jobId` (BUG-029).
      _push(ReopenOptionsScreen(tripId: row.id, title: row.title));
    } else if (_range(row) == null && row.myRole.canManageTrip) {
      _push(const TripInfoScreen());
    } else {
      _push(ItineraryScreen.summary(summary: row, localTrip: trip));
    }
  }

  Future<void> _menu(TripSummary row) async {
    final l = context.l10n;
    final action = await showModalBottomSheet<_TripMenuAction>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.tune),
            title: Text(l.tripsManage),
            onTap: () => Navigator.pop(ctx, _TripMenuAction.manage),
          ),
          // Chủ chuyến luôn có dòng này, kể cả khi cờ mức chia sẻ tắt, để luôn có lối về Riêng tư (TASK-049).
          if (row.canDelete)
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: Text(l.tripsShare),
              onTap: () => Navigator.pop(ctx, _TripMenuAction.share),
            ),
          ListTile(
            leading: Icon(row.canDelete ? Icons.delete_outline : Icons.logout, color: AppColors.error),
            title: Text(
              row.canDelete ? l.tripsDeleteAction : l.tripsLeaveAction,
              style: TextStyle(color: AppColors.error),
            ),
            onTap: () => Navigator.pop(ctx, _TripMenuAction.deleteOrLeave),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == _TripMenuAction.manage) {
      await _push(TripManageScreen(tripId: row.id, title: row.title));
      return;
    }
    if (action == _TripMenuAction.share) {
      final exit = await showShareTripSheet(context, row);
      if (!mounted || exit != ShareSheetExit.tripGone) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.tripNotFound)));
      ref.invalidate(tripListControllerProvider(source));
      return;
    }
    if (!row.canDelete) {
      final left = await confirmAndLeaveTrip(
        context,
        ref.read(tripMembersRepositoryProvider),
        tripId: row.id,
        title: row.title,
      );
      // Rời lỗi thì vai trò có thể vừa đổi ở máy khác.
      if (mounted && left != null) ref.invalidate(tripListControllerProvider(source));
      return;
    }
    await confirmAndDeleteTrip(context, ref, source: source, tripId: row.id, title: row.title);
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
              title: Text(context.l10n.tripsTellAi),
              subtitle: Text(context.l10n.tripsTellAiSubtitle),
              onTap: () {
                Navigator.pop(ctx);
                _push(const TripInfoScreen());
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_outlined, color: AppColors.primary),
              title: Text(context.l10n.tripsFillManually),
              onTap: () {
                Navigator.pop(ctx);
                _push(const TripInfoScreen());
              },
            ),
            ListTile(
              leading: Icon(Icons.key_outlined, color: AppColors.primary),
              title: Text(context.l10n.tripsJoinByCode),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(communityNavigatorProvider).openJoinTrip(this.context);
                if (mounted) ref.invalidate(myJoinRequestsProvider);
              },
            ),
          ],
        ),
      ),
    );
  }
}

String? _range(TripSummary trip) {
  final start = trip.startDate, end = trip.endDate;
  if (start == null || end == null || start.compareTo(end) > 0) return null;
  try {
    final from = formatCalendarDate(start), to = formatCalendarDate(end);
    return '${from.substring(6) == to.substring(6) ? from.substring(0, 5) : from} – $to';
  } on FormatException {
    return null;
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({super.key, required this.trip, required this.onTap, required this.onMenu});
  final TripSummary trip;
  final VoidCallback onTap, onMenu;
  bool get ongoing => trip.phase == TripPhase.ongoing;
  Widget _cover() {
    final fallback = PlaceImage(name: PlaceImage.keyFor(trip.destinations?.firstOrNull?.name ?? ''));
    final url = Uri.tryParse(trip.coverImageUrl ?? '');
    return ExcludeSemantics(
      child: url?.scheme == 'https' && url!.host.isNotEmpty
          ? Image.network(url.toString(), fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback)
          : fallback,
    );
  }

  Widget _status(BuildContext context) {
    final l = context.l10n;
    final status = trip.scheduleStatus;
    final color = ongoing ? AppColors.onPrimary : AppColors.textSecondary;
    if (status == ScheduleStatus.saved) {
      var text = _range(trip) ?? l.notDetermined;
      if (ongoing) {
        final days = trip.calendarDays;
        final start = DateTime.tryParse(trip.startDate ?? '');
        final current = DateTime.tryParse(trip.nextActivity?.date ?? '') ?? vietnamTime();
        text = days == null || days <= 0 || start == null || _range(trip) == null
            ? l.notDetermined
            : l.tripsDayOf(
                DateTime.utc(
                      current.year,
                      current.month,
                      current.day,
                    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays.clamp(0, days - 1) +
                    1,
                days,
              );
      }
      return Text(text, style: AppTypography.bodySm.copyWith(color: color));
    }
    final (label, icon) = switch (status) {
      ScheduleStatus.none => (l.tripsStatusNone, Icons.event_note),
      ScheduleStatus.planning => (l.tripsStatusPlanning, Icons.hourglass_top),
      ScheduleStatus.optionsReady => (l.tripsStatusOptionsReady, Icons.compare_arrows),
      ScheduleStatus.failed => (l.tripsStatusFailed, Icons.error_outline),
      ScheduleStatus.mismatch => (l.tripsStatusMismatch, Icons.warning_amber),
      _ => (l.notDetermined, Icons.help_outline),
    };
    final ink = status == ScheduleStatus.mismatch
        ? AppColors.warning
        : ongoing
        ? AppColors.onPrimary
        : AppColors.primary;
    return Row(
      children: [
        Icon(icon, size: 18, color: ink),
        const SizedBox(width: 4),
        Expanded(
          child: Text(label, style: AppTypography.bodySm.copyWith(color: ink)),
        ),
      ],
    );
  }

  String _activity(BuildContext context) {
    final l = context.l10n;
    final next = trip.nextActivity;
    if (next == null) return l.tripsNoActivitiesToday;
    String time;
    try {
      time = formatLocalTime(next.startTime ?? '');
    } on FormatException {
      time = l.notDetermined;
    }
    return l.tripsNextActivity(time, next.placeName ?? l.notDetermined);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = trip.title ?? l.notDetermined;
    final menu = IconButton(
      tooltip: l.tripsOptions,
      onPressed: onMenu,
      icon: const Icon(Icons.more_vert),
      color: ongoing ? AppColors.onPrimary : AppColors.textPrimary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Stack(
          children: [
            if (ongoing) Positioned.fill(child: _cover()),
            if (ongoing)
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppOverlay.scrimShort,
                    ),
                  ),
                ),
              ),
            if (ongoing)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 190),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 52, 16, 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _status(context),
                      Text(title, style: AppTypography.titleLg.copyWith(color: AppColors.onPrimary)),
                      // Chưa biết việc kế tiếp (staging chưa có): ẩn dòng, không báo "hết việc" (rule 04).
                      if (trip.nextActivityKnown)
                        Text(
                          _activity(context),
                          style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                        ),
                    ],
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 40),
                            child: Text(title, style: AppTypography.titleMd),
                          ),
                          _status(context),
                          const SizedBox(height: 10),
                          Text(l.tripsDayLabel, style: AppTypography.captionSm),
                          Text(
                            trip.calendarDays?.toString() ?? l.notDetermined,
                            style: AppTypography.titleMd,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: SizedBox(width: 80, height: 92, child: _cover()),
                    ),
                  ],
                ),
              ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ),
            Positioned(right: ongoing ? 4 : 92, top: 0, child: menu),
          ],
        ),
      ),
    );
  }
}
