import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/format/date_time_format.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/models/notice.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/notifications/domain/notification_models.dart';
import '../../../core/shared/notifications/state/notification_inbox_controller.dart';
import '../../../core/shared/push_device/state/push_registration_controller.dart';
import '../../../core/shared/trip_members/domain/trip_members.dart';
import '../../../core/shared/trip_members/presentation/trip_member_actions.dart';
import '../../../core/shared/trip_members/state/deferred_rejections.dart';
import '../../../core/shared/trip_members/state/my_invitations_controller.dart';
import '../../../core/shared/trip_members/state/my_join_requests_controller.dart';
import '../../../core/shared/trip_members/state/trip_members_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/state_view.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../trips/presentation/reopen_options_screen.dart';
import '../data/lock_reminder.dart';

/// Hàng thẻ của RD-05, đúng thứ tự trên màn.
enum NotificationsTab { all, invites, requests }

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key, this.initialTab = NotificationsTab.all});

  final NotificationsTab initialTab;

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> with WidgetsBindingObserver {
  late int _tab = widget.initialTab.index;

  /// Dòng máy chủ đang chờ §2.2: chạm lần hai vào cùng dòng thì bỏ qua, để không mở màn hai lần.
  final _opening = <String>{};

  /// Đang chờ §2.3: bấm "Đọc hết" lần hai thì bỏ qua.
  var _readingAll = false;

  NotificationInboxController get _inbox => ref.read(notificationInboxControllerProvider.notifier);

  LaunchStore? _launch;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _launch = LaunchScope.maybeOf(context)?.store;
  }

  void _save() => LaunchScope.maybeOf(context)?.onChanged?.call();

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _toast(String text, {VoidCallback? undo}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        action: undo == null ? null : SnackBarAction(label: L10n.undo, onPressed: undo),
      ));
  }

  PushRegistrationController get _push => ref.read(pushRegistrationControllerProvider.notifier);

  /// Hộp xin quyền của hệ điều hành đang mở: bấm lần hai thì bỏ qua.
  var _asking = false;

  Future<void> _askPermission() async {
    if (_asking) return;
    _asking = true;
    final allowed = await _push.requestPermission();
    _asking = false;
    if (!mounted) return;
    _remember(allowed);
    _toast(allowed ? L10n.noticePermissionOnToast : L10n.noticePermissionOffToast);
  }

  Future<void> _readPermission() async {
    final allowed = await _push.readPermission();
    if (mounted) _remember(allowed);
  }

  /// Cờ đã lưu đi theo quyền thật của máy, cho chỗ khác còn đọc cờ này (TASK-153 FR-T153-3).
  void _remember(bool allowed) {
    final launch = _launch;
    if (launch == null || launch.notificationsOn == allowed) return;
    launch.notificationsOn = allowed;
    _save();
    _refresh();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _readPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Người dùng có thể vừa đổi quyền ở Cài đặt Android.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _readPermission();
  }

  /// Có dòng máy chủ chưa đọc thì gọi §2.3, không có Hoàn tác vì contract không có route đánh dấu chưa đọc
  /// (TASK-149 §6.5, Sang chốt 28/12). Chỉ có dòng tính trên máy thì đọc hết trên máy, giữ Hoàn tác.
  Future<void> _readAll(AppState state, {required bool serverUnread}) async {
    if (!serverUnread) {
      final was = state.readAllNotices();
      _toast(L10n.noticeReadAllToast, undo: () => state.restoreUnread(was));
      return;
    }
    if (_readingAll) return;
    _readingAll = true;
    final result = await _inbox.readAll();
    _readingAll = false;
    if (!mounted) return;
    switch (result) {
      case Ok():
        state.readAllNotices();
        _toast(L10n.noticeReadAllToast);
      case Err(:final failure):
        _toast(_failureText(failure));
    }
  }

  /// Chạm một dòng máy chủ: đọc (§2.2) rồi mở đích của phản hồi (FR-T149-4).
  Future<void> _openServer(AppNotification notification) async {
    if (!_opening.add(notification.id)) return;
    final inbox = _inbox;
    final result = await inbox.markRead(notification.id);
    _opening.remove(notification.id);
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        _openTarget(value.target);
      case Err(failure: final ApiFailure failure) when failure.code == 'NOTIFICATION_NOT_FOUND':
        _toast(_failureText(failure));
        inbox.reload();
      case Err(:final failure):
        _toast(_failureText(failure));
    }
  }

  /// Đích theo `notification-api.md` §3.2. `kind` lạ, hoặc thiếu field cần cho đích, thì không mở gì.
  void _openTarget(NotificationTarget target) {
    if (!target.available) {
      _toast(L10n.noticeTargetGone);
      return;
    }
    switch (target) {
      case NotificationTarget(kind: 'plan_options', tripId: final String tripId):
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReopenOptionsScreen(tripId: tripId)));
      case NotificationTarget(kind: 'profile', accountId: final String accountId):
        ref.read(communityNavigatorProvider).openPerson(context, accountId);
      // v0.1 chỉ có bài là chuyến chia sẻ: `postId` là `sharedTripId`. Chưa cuộn tới `commentId` (§11 A3).
      case NotificationTarget(kind: 'post', postId: final String postId):
        ref.read(communityNavigatorProvider).openSharedTrip(context, postId);
      case NotificationTarget(kind: 'trip_invitations'):
        // Danh sách đang giữ có thể đọc từ trước khi có lời mời này.
        ref.invalidate(myInvitationsProvider);
        setState(() => _tab = NotificationsTab.invites.index);
      case NotificationTarget(kind: 'trip_members', tripId: final String tripId):
        ref.read(communityNavigatorProvider).openTripMembers(context, tripId);
      case NotificationTarget(kind: 'trip', tripId: final String tripId):
        ref.read(communityNavigatorProvider).openMyTrip(context, tripId);
      default:
    }
  }

  /// Chữ snackbar khi chạm hoặc đọc hết lỗi (TASK-149 §7).
  String _failureText(Failure failure) => switch (failure) {
    OfflineFailure() => context.l10n.stateOfflineMessage,
    ApiFailure(displayMessage: final String message) => message,
    _ => context.l10n.stateErrorMessage,
  };

  /// Nhận lời mời: vào chuyến ngay. Lời mời hết hạn hoặc không còn thì danh sách tự đọc lại.
  Future<void> _accept(MyTripInvitation invitation) async {
    final root = rootMessengerOf(context);
    final joined = context.l10n.collabInvitationAccepted(invitation.tripTitle);
    switch (await ref.read(myInvitationsProvider.notifier).accept(invitation.id)) {
      case Ok(value: final tripId):
        if (!mounted) return;
        _toast(joined);
        await ref.read(communityNavigatorProvider).openMyTrip(context, tripId);
      case Err(:final failure):
        showCommunityFailure(root, failure);
      case null:
        break;
    }
  }

  void _decline(MyTripInvitation invitation) {
    final repository = ref.read(tripMembersRepositoryProvider);
    rejectWithUndo(
      context,
      ref.read(deferredRejectionsProvider.notifier),
      id: invitation.id,
      message: context.l10n.collabInvitationDeclined(invitation.inviter.displayName),
      send: () => repository.declineInvitation(invitation.id),
    );
  }

  Future<void> _joinByCode() async {
    await ref.read(communityNavigatorProvider).openJoinTrip(context);
    if (mounted) ref.invalidate(myJoinRequestsProvider);
  }

  void _openLockReminder(Trip? trip) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LockReminderScreen(trip: trip)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final inbox = ref.watch(notificationInboxControllerProvider);
    final serverUnread = inbox.value?.items.any((n) => n.isUnread) ?? false;
    // Đang tải hoặc lỗi lần đầu thì danh sách, kể cả dòng tính trên máy, nằm sau StateView: không có gì để đọc hết.
    final listShown = inbox.hasValue && !inbox.hasError;
    final unread = listShown && (state.unreadNotices > 0 || serverUnread) ? 1 : 0;
    final declined = ref.watch(deferredRejectionsProvider);
    final invitations = ref.watch(myInvitationsProvider).whenData(
      (rows) => [for (final row in rows) if (!declined.contains(row.id)) row],
    );
    final requests = ref.watch(myJoinRequestsProvider);
    final counts = [0, invitations.value?.length ?? 0, requests.value?.length ?? 0];
    // Quyền thật của máy; trước lần đọc đầu thì dùng cờ đã lưu để khối không nháy.
    final allowed = ref.watch(pushRegistrationControllerProvider) ?? _launch?.notificationsOn ?? false;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: L10n.noticeTitle,
              onBack: () => Navigator.of(context).maybePop(),
              trailing: _tab == 0 && unread > 0
                  ? AppButton(
                      label: L10n.noticeReadAll,
                      variant: AppButtonVariant.text,
                      onPressed: () => _readAll(state, serverUnread: serverUnread),
                    )
                  : null,
            ),
            _Tabs(
              index: _tab,
              counts: counts,
              onSelect: (i) => setState(() => _tab = i),
            ),
            Expanded(
              child: switch (_tab) {
                1 => _InvitesPane(
                    invitations: invitations,
                    onAccept: _accept,
                    onDecline: _decline,
                    onRetry: () => ref.invalidate(myInvitationsProvider),
                  ),
                2 => _RequestsPane(
                    requests: requests,
                    onJoin: _joinByCode,
                    onRetry: () => ref.invalidate(myJoinRequestsProvider),
                  ),
                _ => _AllPane(
                    state: state,
                    inbox: inbox,
                    notificationsOn: allowed,
                    onEnable: _askPermission,
                    onOpenServer: _openServer,
                    onRetry: () => _inbox.reload(),
                    onLoadMore: () => _inbox.loadMore(),
                    onOpen: (n) {
                      state.readNotice(n);
                      switch (n.kind) {
                        case NoticeKind.reminder:
                          _openLockReminder(state.ongoingTrip ?? (state.trips.isEmpty ? null : state.trips.first));
                        default:
                      }
                    },
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.index, required this.counts, required this.onSelect});

  final int index;
  final List<int> counts;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final labels = [L10n.noticeTabAll, L10n.noticeTabInvites, L10n.noticeTabRequests];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                selected: i == index,
                button: true,
                child: InkWell(
                  onTap: () => onSelect(i),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                    child: Center(
                      child: IntrinsicWidth(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: i == index
                                ? Border(bottom: BorderSide(color: AppColors.textPrimary, width: 3))
                                : null,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  labels[i],
                                  maxLines: 1,
                                  style: AppTypography.bodyLg.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: i == index ? AppColors.textPrimary : AppColors.textMuted,
                                  ),
                                ),
                                if (counts[i] > 0) ...[
                                  const SizedBox(width: 6),
                                  _Count(counts[i]),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.value);

  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        '$value',
        textAlign: TextAlign.center,
        style: AppTypography.captionSm.copyWith(color: AppColors.onPrimary),
      ),
    );
  }
}

class _AllPane extends StatelessWidget {
  const _AllPane({
    required this.state,
    required this.inbox,
    required this.notificationsOn,
    required this.onEnable,
    required this.onOpen,
    required this.onOpenServer,
    required this.onRetry,
    required this.onLoadMore,
  });

  final AppState state;
  final AsyncValue<NotificationInboxState> inbox;
  final bool notificationsOn;
  final VoidCallback onEnable;
  final ValueChanged<Notice> onOpen;
  final ValueChanged<AppNotification> onOpenServer;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        if (!notificationsOn)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, 0),
            child: _PermissionCard(onEnable: onEnable),
          ),
        // Thử lại sau lỗi lần đầu thì hiện đang tải, không giữ màn lỗi; đọc lại khi đã có hộp thì giữ dòng cũ.
        ...inbox.when(
          skipLoadingOnRefresh: !inbox.hasError,
          loading: () => [const _InboxState(child: StateView.loading())],
          error: (error, _) => [_InboxState(child: StateView.failure(error, onRetry: onRetry))],
          data: (data) => _rows(context, data),
        ),
      ],
    );
  }

  /// Dòng máy chủ giữ đúng thứ tự máy chủ trả; dòng tính trên máy chen vào theo thời gian, mới trước.
  List<Widget> _rows(BuildContext context, NotificationInboxState data) {
    final local = state.feed;
    final entries = <({DateTime at, Widget row})>[];
    var next = 0;
    ({DateTime at, Widget row}) localEntry(Notice n) => (
      at: n.at,
      row: _NoticeRow(
        icon: _kindIcon(n.kind),
        title: n.title,
        detail: n.detail,
        at: n.at,
        unread: n.unread,
        warn: n.kind == NoticeKind.clash || n.kind == NoticeKind.late,
        onTap: () => onOpen(n),
      ),
    );
    for (final n in data.items) {
      final at = n.createdAt.toLocal();
      while (next < local.length && local[next].at.isAfter(at)) {
        entries.add(localEntry(local[next++]));
      }
      entries.add((
        at: at,
        row: _NoticeRow(
          icon: _typeIcon(n.type),
          photoUrl: n.actorPhotoUrl,
          title: n.title,
          detail: n.body,
          at: at,
          unread: n.isUnread,
          warn: false,
          onTap: () => onOpenServer(n),
        ),
      ));
    }
    while (next < local.length) {
      entries.add(localEntry(local[next++]));
    }
    final now = DateTime.now();
    bool today(DateTime at) => at.year == now.year && at.month == now.month && at.day == now.day;
    final todayList = [for (final e in entries) if (today(e.at)) e.row];
    final earlier = [for (final e in entries) if (!today(e.at)) e.row];
    return [
      if (todayList.isNotEmpty) ...[_GroupTitle(L10n.noticeToday), ...todayList],
      if (earlier.isNotEmpty) ...[_GroupTitle(L10n.noticeEarlier), ...earlier],
      if (entries.isEmpty)
        _EmptyState(
          title: L10n.noticeEmpty,
          body: L10n.noticeEmptyBody,
          mascot: notificationsOn,
        ),
      if (data.moreFailure != null)
        Padding(
          padding: const EdgeInsets.all(AppSpace.s3),
          child: Center(
            child: TextButton(
              onPressed: onLoadMore,
              style: TextButton.styleFrom(minimumSize: const Size(AppSize.touchMin, AppSize.touchMin)),
              child: Text(context.l10n.stateRetry),
            ),
          ),
        )
      else if (data.hasMore)
        // Dựng tới gần cuối danh sách thì tải trang tiếp; mỗi trang một khoá để lần sau dựng lại.
        _LoadMore(key: ValueKey((data.generation, data.received)), onVisible: onLoadMore),
    ];
  }

  static IconData _kindIcon(NoticeKind kind) => switch (kind) {
    NoticeKind.plan => Icons.auto_awesome,
    NoticeKind.clash => Icons.warning_amber_rounded,
    NoticeKind.expense => Icons.receipt_long,
    NoticeKind.rain => Icons.water_drop_outlined,
    NoticeKind.late => Icons.schedule,
    NoticeKind.reminder => Icons.alarm,
    NoticeKind.message => Icons.chat_bubble_outline,
    NoticeKind.follow => Icons.person_outline,
    NoticeKind.post => Icons.photo_camera_outlined,
  };

  /// Icon theo `type` của notification-api §1.1, như icon của `NoticeKind` tương ứng. Loại lạ dùng chuông.
  static IconData _typeIcon(String type) => switch (type) {
    'plan.job.completed' => Icons.auto_awesome,
    'profile.follower.new' => Icons.person_outline,
    'trip.invitation.received' => Icons.mail_outline,
    'trip.join_request.received' => Icons.person_add_alt,
    'trip.join_request.approved' => AppIcons.usersThree,
    _ when type.startsWith('feed.') => Icons.photo_camera_outlined,
    _ => Icons.notifications_none,
  };
}

/// Chỗ của đang tải và lỗi lần đầu trong danh sách cuộn, dưới khối "Bật thông báo".
class _InboxState extends StatelessWidget {
  const _InboxState({required this.child});

  final Widget child;

  @override
  // Cao tối thiểu theo màn, không cố định: chữ 130% thì khối tự dài ra, không tràn.
  Widget build(BuildContext context) =>
      ConstrainedBox(constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height / 2), child: child);
}

/// Cuối danh sách khi còn trang: dựng lần đầu thì xin trang tiếp.
class _LoadMore extends StatefulWidget {
  const _LoadMore({super.key, required this.onVisible});

  final VoidCallback onVisible;

  @override
  State<_LoadMore> createState() => _LoadMoreState();
}

class _LoadMoreState extends State<_LoadMore> {
  @override
  void initState() {
    super.initState();
    // Đang dựng cây nên không đổi provider ngay; đợi hết khung hình.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onVisible();
    });
  }

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(AppSpace.s3),
    child: Center(
      child: SizedBox.square(dimension: AppMetrics.icon, child: CircularProgressIndicator(strokeWidth: 2)),
    ),
  );
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s5, AppSize.layoutGutter, AppSpace.s1),
      child: Text(text, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({
    required this.icon,
    this.photoUrl,
    required this.title,
    required this.detail,
    required this.at,
    required this.unread,
    required this.warn,
    required this.onTap,
  });

  final IconData icon;

  /// Ảnh người gửi thay chỗ icon; `null`, đang tải hoặc tải lỗi thì hiện [icon] (TASK-171).
  final String? photoUrl;
  final String title;
  final String detail;

  /// Giờ máy.
  final DateTime at;
  final bool unread;

  /// Màu cảnh báo của dòng trùng giờ, trễ giờ tính trên máy. Dòng máy chủ luôn `false`.
  final bool warn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = at.year == now.year && at.month == now.month && at.day == now.day;
    final yesterday = at.year == now.subtract(const Duration(days: 1)).year &&
        at.month == now.subtract(const Duration(days: 1)).month &&
        at.day == now.subtract(const Duration(days: 1)).day;
    final when = today
        ? clock(at.hour * 60 + at.minute)
        : yesterday
            ? L10n.noticeYesterday
            : L10n.noticeDay(at.day, at.month);
    final kind = Icon(
      icon,
      size: AppMetrics.icon,
      color: warn ? AppColors.onWarningContainer : AppColors.onPrimaryContainer,
    );
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: warn ? AppColors.warningContainer : AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                clipBehavior: Clip.antiAlias,
                child: switch (photoUrl) {
                  null => kind,
                  final url => Image.network(
                    url,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    frameBuilder: (_, image, frame, _) => frame == null ? kind : image,
                    errorBuilder: (_, _, _) => kind,
                  ),
                },
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyLg.copyWith(
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      detail,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(when, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
                  if (unread) ...[
                    const SizedBox(height: 8),
                    Semantics(
                      container: true,
                      label: L10n.noticeUnread,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({required this.onEnable});

  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 18, 18),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppMascot(size: 92),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.noticePermissionTitle,
                      style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.onPrimaryContainer),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      L10n.noticePermissionBody,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          AppButton(label: L10n.noticePermissionTurnOn, onPressed: onEnable),
        ],
      ),
    );
  }
}

/// Thân của hai thẻ đọc riêng từ máy chủ: đang tải, lỗi, mất mạng thì hiện StateView; đọc lại thì giữ danh sách cũ.
Widget _paneOf<T>(AsyncValue<T> value, {required VoidCallback onRetry, required Widget Function(T data) data}) =>
    value.when(
      skipLoadingOnRefresh: !value.hasError,
      loading: () => const StateView.loading(),
      error: (error, _) => StateView.failure(error, onRetry: onRetry),
      data: data,
    );

class _InvitesPane extends StatelessWidget {
  const _InvitesPane({
    required this.invitations,
    required this.onAccept,
    required this.onDecline,
    required this.onRetry,
  });

  final AsyncValue<List<MyTripInvitation>> invitations;
  final Future<void> Function(MyTripInvitation) onAccept;
  final ValueChanged<MyTripInvitation> onDecline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _paneOf(
    invitations,
    onRetry: onRetry,
    data: (rows) => ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        if (rows.isEmpty) const _EmptyState(title: L10n.noticeInvitesEmpty, body: L10n.noticeInvitesEmptyBody),
        for (final row in rows)
          _InviteCard(
            key: ValueKey(row.id),
            invitation: row,
            onAccept: () => onAccept(row),
            onDecline: () => onDecline(row),
          ),
      ],
    ),
  );
}

/// Một lời mời. Máy chủ chưa trả ảnh nơi đến và số người nên thẻ không có hai thứ đó.
class _InviteCard extends StatefulWidget {
  const _InviteCard({super.key, required this.invitation, required this.onAccept, required this.onDecline});

  final MyTripInvitation invitation;
  final Future<void> Function() onAccept;
  final VoidCallback onDecline;

  @override
  State<_InviteCard> createState() => _InviteCardState();
}

class _InviteCardState extends State<_InviteCard> {
  bool _accepting = false;

  Future<void> _accept() async {
    setState(() => _accepting = true);
    await widget.onAccept();
    if (mounted) setState(() => _accepting = false);
  }

  /// "01/02 – 03/02/2027", cùng cách ghi với danh sách chuyến (RD-11); ngày hỏng thì `null`.
  static String? _dates(MyTripInvitation invitation) {
    try {
      final start = formatCalendarDate(invitation.startDate), end = formatCalendarDate(invitation.endDate);
      if (start == end) return end;
      return '${start.substring(6) == end.substring(6) ? start.substring(0, 5) : start} – $end';
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final invitation = widget.invitation;
    final inviter = invitation.inviter;
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, 0),
      padding: const EdgeInsets.all(AppSpace.s5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CommunityAvatar(name: inviter.displayName, photo: inviter.avatar, size: 44),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Text(
                  L10n.noticeInvitedYou(inviter.displayName),
                  style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          Text(invitation.tripTitle, style: AppTypography.headlineXs.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpace.s1),
          Text(
            _dates(invitation) ?? context.l10n.notDetermined,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.s4),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: L10n.noticeDecline,
                  variant: AppButtonVariant.tonal,
                  block: true,
                  onPressed: _accepting ? null : widget.onDecline,
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: AppButton(label: L10n.noticeJoin, block: true, busy: _accepting, onPressed: _accept),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Yêu cầu của tôi đang chờ. Người xin vào chuyến của tôi nằm ở RD-13: máy chủ chưa có danh sách chung mọi chuyến.
class _RequestsPane extends StatelessWidget {
  const _RequestsPane({required this.requests, required this.onJoin, required this.onRetry});

  final AsyncValue<List<MyJoinRequest>> requests;
  final VoidCallback onJoin;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _paneOf(
    requests,
    onRetry: onRetry,
    data: (rows) => ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        if (rows.isEmpty) ...[
          const _EmptyState(title: L10n.noticeRequestsEmpty, body: L10n.noticeRequestsEmptyBody),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s6),
            child: AppButton(label: L10n.noticeJoinByCode, variant: AppButtonVariant.tonal, block: true, onPressed: onJoin),
          ),
        ] else
          _GroupTitle(L10n.noticeSentTitle),
        for (final row in rows)
          Padding(
            key: ValueKey(row.id),
            padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, 0),
            child: JoinRequestRow(request: row),
          ),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.body, this.mascot = true});

  final String title;
  final String body;
  final bool mascot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, AppSpace.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mascot) ...[
            const AppMascot(size: 132),
            const SizedBox(height: AppSpace.s3),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpace.s1),
          Text(
            body,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class LockReminderScreen extends StatelessWidget {
  const LockReminderScreen({super.key, this.trip});

  final Trip? trip;

  @override
  Widget build(BuildContext context) {
    final reminder = LockReminder.from(trip);
    final now = DateTime.now();
    final label = L10n.noticeLockDay(weekdayLong(now), now.day, now.month);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          PlaceImage(name: reminder.photo),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: AppOverlay.scrim,
                stops: const [0, 0.6, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 96, 16, 16),
              child: Column(
                children: [
                  Text(
                    label,
                    style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w600, color: AppColors.onPrimary),
                  ),
                  if (reminder.hasStop) ...[
                    Text(
                      clock(reminder.time - 30),
                      style: AppTypography.lockClock.copyWith(color: AppColors.onPrimary),
                    ),
                    const SizedBox(height: AppSpace.s5),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        boxShadow: AppShadows.sheet,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.notifications_active, size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                L10n.noticeLockTitle,
                                style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary),
                              ),
                              const SizedBox(width: AppSpace.s2),
                              Expanded(
                                child: Text(
                                  L10n.noticeLockNow,
                                  textAlign: TextAlign.end,
                                  style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            L10n.noticeLockAhead(30, reminder.stopName),
                            style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            reminder.address,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          ),
                          Text(
                            reminder.way,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: () => ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(const SnackBar(content: Text(L10n.noticeLockMapLater))),
                                  child: const Text(L10n.noticeLockDirections),
                                ),
                              ),
                              Expanded(
                                child: TextButton(
                                  onPressed: () {
                                    final t = trip;
                                    if (t == null) {
                                      Navigator.of(context).maybePop();
                                    } else {
                                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ItineraryScreen(trip: t)));
                                    }
                                  },
                                  child: const Text(L10n.noticeLockToday),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ] else
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const AppMascot(size: 132, mood: MascotMood.sleep),
                          const SizedBox(height: AppSpace.s3),
                          Text(
                            L10n.noticeLockEmpty,
                            textAlign: TextAlign.center,
                            style: AppTypography.subtitle.copyWith(color: AppColors.onPrimary),
                          ),
                        ],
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
