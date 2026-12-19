import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../app/launch_store.dart';
import '../../../app/offline_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../trips/presentation/trips_screen.dart';

/// Dùng khi mất mạng (RD-39 f): tải chuyến, sửa khi không có mạng, gửi lên khi
/// có lại. Chỉ mô phỏng trạng thái theo prototype `man-39.js` (`SCREEN.off39`).
class OfflineScreen extends StatefulWidget {
  const OfflineScreen({super.key});

  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends State<OfflineScreen> {
  LaunchStore? _launch;
  final _fallback = OfflineState();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _launch = LaunchScope.maybeOf(context)?.store;
  }

  OfflineState get _offline => _launch?.offline ?? _fallback;

  void _save() => LaunchScope.maybeOf(context)?.onChanged?.call();

  void _refresh() {
    if (mounted) setState(() {});
    _save();
  }

  void _notice(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _toggleNetwork() {
    final offline = _offline;
    if (offline.on) {
      offline.goOnline();
      final hasConflict = offline.queue.any((c) => c.status == SyncStatus.conflict);
      _notice(hasConflict
          ? L10n.offlineConflictToast
          : offline.queue.isEmpty
              ? L10n.offlineBackOnline
              : L10n.offlineSentChanges);
    } else {
      offline.goOffline();
      _notice(L10n.offlineGotNetwork);
    }
    _refresh();
  }

  /// Mô phỏng sửa một chuyến: khi mất mạng thì vào danh sách chờ gửi.
  void _editTrip(int tripId) {
    final offline = _offline;
    if (offline.on) {
      offline.markEdited(tripId);
      _notice(L10n.offlineEditDone);
      _refresh();
      return;
    }
    _notice(L10n.offlineEditSaving);
  }

  void _download(int tripId) {
    _offline.startDownload(tripId);
    _refresh();
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      if (!mounted || _offline.loading != tripId) return;
      _offline.finishDownload(tripId, DateTime.now());
      _notice(L10n.offlineDownloadedToast(_tripName(tripId)));
      _refresh();
    });
  }

  void _remove(int tripId) {
    if (!_offline.removeDownload(tripId)) {
      _notice(L10n.offlinePendingRemove);
      return;
    }
    _notice(L10n.offlineRemoved);
    _refresh();
  }

  String _tripName(int tripId) {
    for (final trip in AppScope.read(context).trips) {
      if (trip.id == tripId) return trip.title;
    }
    return L10n.tripsEmpty;
  }

  void _openTrip(int tripId) {
    final trips = AppScope.read(context).trips;
    final trip = trips.where((t) => t.id == tripId).firstOrNull;
    if (trip == null) return;
    if (!_offline.isDownloaded(tripId)) {
      showOfflineNeedsNetworkDialog(context, trip: trip.title);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ItineraryScreen(trip: trip)));
  }

  void _openTrips() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TripsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final trips = AppScope.of(context).trips;
    final offline = _offline;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: L10n.offlineTitle, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpace.s6),
                children: [
                  _Group(children: [
                    _SwitchRow(
                      icon: Icons.wifi_off,
                      title: L10n.offlineToggle,
                      subtitle: L10n.offlineToggleSub,
                      value: offline.on,
                      onChanged: (_) => _toggleNetwork(),
                    ),
                  ]),
                  if (offline.pending.isNotEmpty) ...[
                    const AppSection(title: L10n.offlinePending),
                    _Group(children: [
                      for (final id in offline.pending)
                        _SyncRow(
                          icon: Icons.schedule,
                          title: _tripName(id),
                          subtitle: L10n.offlinePendingSub,
                        ),
                    ]),
                  ] else if (offline.queue.isNotEmpty) ...[
                    const AppSection(title: L10n.offlineChanges),
                    _Group(children: [
                      for (final change in offline.queue)
                        _SyncRow(
                          icon: change.status == SyncStatus.conflict ? Icons.warning_amber_rounded : Icons.check_circle,
                          tone: change.status == SyncStatus.conflict ? AppColors.warning : AppColors.success,
                          title: _tripName(change.tripId),
                          subtitle: switch (change.status) {
                            SyncStatus.sending => L10n.offlineSending,
                            SyncStatus.done => L10n.offlineSent,
                            SyncStatus.conflict => L10n.offlineConflict(offline.clashWho, _tripName(change.tripId)),
                          },
                          action: change.status == SyncStatus.conflict
                              ? AppButton(
                                  label: L10n.offlinePickVersion,
                                  variant: AppButtonVariant.tonal,
                                  onPressed: () {
                                    offline.keepOwnVersion(change);
                                    _refresh();
                                  },
                                )
                              : null,
                        ),
                    ]),
                  ],
                  const AppSection(title: L10n.offlineOnTrips),
                  if (trips.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
                      child: Text(
                        L10n.offlineTripsEmpty,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    )
                  else ...[
                    _Group(children: [
                      for (final trip in trips.reversed)
                        _TripRow(
                          trip: trip,
                          offline: offline,
                          onDownload: () => _download(trip.id),
                          onRemove: () => _remove(trip.id),
                          onOpen: () => _openTrip(trip.id),
                          onEdit: () => _editTrip(trip.id),
                        ),
                    ]),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, 0),
                      child: Text(
                        L10n.offlineTripsNote,
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                  const AppSection(title: L10n.offlineNeedNetwork),
                  _Group(children: [
                    _Row(
                      icon: Icons.explore_outlined,
                      title: L10n.navExplore,
                      onTap: () => _needNetwork(L10n.navExplore),
                    ),
                    _Row(
                      icon: Icons.group_outlined,
                      title: L10n.navSocial,
                      onTap: () => _needNetwork(L10n.navSocial),
                    ),
                    _Row(
                      icon: Icons.luggage_outlined,
                      title: L10n.myTrips,
                      onTap: _openTrips,
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _needNetwork(String part) {
    if (!_offline.on) {
      _notice(L10n.meNotBuilt);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => OfflineNeedsNetworkScreen(
        part: part,
        onUseNetwork: () {
          _offline.goOnline();
          _refresh();
          Navigator.of(context).pop();
        },
        onViewTrips: () {
          Navigator.of(context).pop();
          _openTrips();
        },
      ),
    ));
  }
}

/// Phần cần có mạng (RD-39 k) khi đang tắt mạng.
class OfflineNeedsNetworkScreen extends StatelessWidget {
  const OfflineNeedsNetworkScreen({
    super.key,
    required this.part,
    required this.onUseNetwork,
    required this.onViewTrips,
  });

  final String part;
  final VoidCallback onUseNetwork;
  final VoidCallback onViewTrips;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: part, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpace.s5),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppMascot(size: 104),
                      const SizedBox(height: AppSpace.s3),
                      Text(L10n.offlineNeedNetwork, style: AppTypography.titleMd, textAlign: TextAlign.center),
                      const SizedBox(height: AppSpace.s1),
                      Text(
                        L10n.offlineNeedNetworkBody,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpace.s4),
                      AppButton(label: L10n.offlineUseNetwork, onPressed: onUseNetwork),
                      const SizedBox(height: AppSpace.s1),
                      AppButton(label: L10n.offlineViewTrips, variant: AppButtonVariant.text, onPressed: onViewTrips),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hộp thoại "chuyến chưa tải" khi mở chuyến trong lúc mất mạng.
Future<void> showOfflineNeedsNetworkDialog(BuildContext context, {required String trip}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(L10n.offlineNotDownloadedTitle, style: AppTypography.titleMd),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(L10n.offlineNotDownloadedBody(trip), style: AppTypography.bodySm),
          const SizedBox(height: AppSpace.s1),
          Text(
            L10n.offlineNotDownloadedHint,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actions: [
        AppButton(
          label: L10n.offlineClose,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.pop(ctx),
        ),
        AppButton(
          label: L10n.offlineUseNetwork,
          onPressed: () {
            LaunchScope.maybeOf(context)?.store.offline.goOnline();
            LaunchScope.maybeOf(context)?.onChanged?.call();
            Navigator.pop(ctx);
          },
        ),
      ],
    ),
  );
}

class _TripRow extends StatelessWidget {
  const _TripRow({
    required this.trip,
    required this.offline,
    required this.onDownload,
    required this.onRemove,
    required this.onOpen,
    required this.onEdit,
  });

  final Trip trip;
  final OfflineState offline;
  final VoidCallback onDownload;
  final VoidCallback onRemove;
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final at = offline.downloaded[trip.id];
    final loading = offline.loading == trip.id;
    final name = trip.title;
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
        child: Row(
          children: [
            Icon(Icons.luggage_outlined, size: AppMetrics.icon, color: AppColors.textSecondary),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                  Text(
                    loading
                        ? L10n.offlineDownloading
                        : at != null
                            ? L10n.offlineDownloaded(_time(at))
                            : L10n.offlineNotDownloaded,
                    style: AppTypography.caption.copyWith(
                      color: at != null ? AppColors.success : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            if (loading)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (at != null)
              AppIconButton(
                icon: Icons.delete_outline,
                label: L10n.offlineRemoveTrip(name),
                onPressed: onRemove,
              )
            else
              AppButton(
                label: L10n.offlineDownload,
                variant: AppButtonVariant.tonal,
                onPressed: onDownload,
              ),
            if (offline.on && at != null)
              AppIconButton(
                icon: Icons.edit_outlined,
                label: L10n.offlineEditDone,
                onPressed: onEdit,
              ),
          ],
        ),
      ),
    );
  }

  static String _time(DateTime at) {
    final h = at.hour.toString().padLeft(2, '0');
    final m = at.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: AppColors.border.withValues(alpha: 0.16)),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppMetrics.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
          child: Row(
            children: [
              Icon(icon, size: AppMetrics.icon, color: AppColors.textSecondary),
              const SizedBox(width: AppSpace.s3),
              Expanded(child: Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary))),
              Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
      child: Row(
        children: [
          Icon(icon, size: AppMetrics.icon, color: AppColors.textSecondary),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                Text(subtitle, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s2),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SyncRow extends StatelessWidget {
  const _SyncRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.tone,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color? tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
      child: Row(
        children: [
          Icon(icon, size: AppMetrics.icon, color: tone ?? AppColors.textSecondary),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                Text(subtitle, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (action != null) ...[const SizedBox(width: AppSpace.s2), action!],
        ],
      ),
    );
  }
}
