import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/models/notice.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../data/lock_reminder.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _tab = 0;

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

  Future<void> _askPermission() async {
    var allowed = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_active_outlined, size: 28, color: AppColors.primary),
            const SizedBox(height: AppSpace.s3),
            Text(
              L10n.noticePermissionAsk,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              label: L10n.noticePermissionAllow,
              variant: AppButtonVariant.tonal,
              block: true,
              onPressed: () {
                allowed = true;
                Navigator.of(ctx).pop();
              },
            ),
            const SizedBox(height: AppSpace.s1),
            AppButton(
              label: L10n.noticePermissionDeny,
              variant: AppButtonVariant.tonal,
              block: true,
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    _launch?.notificationsOn = allowed;
    _save();
    _refresh();
    _toast(allowed ? L10n.noticePermissionOnToast : L10n.noticePermissionOffToast);
  }

  void _readAll(AppState state) {
    final was = state.readAllNotices();
    _toast(L10n.noticeReadAllToast, undo: () => state.restoreUnread(was));
  }

  void _handle(AppState state, NoticeAction action) {
    final outcome = state.handleNoticeAction(action);
    if (outcome == null) return;
    _toast(outcome.message, undo: outcome.undo);
    final trip = outcome.trip;
    if (trip != null) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ItineraryScreen(trip: trip)));
    }
  }

  Future<void> _joinByCode(AppState state) async {
    final code = await showDialog<String>(context: context, builder: (_) => const _JoinByCodeDialog());
    if (code == null || code.isEmpty || !mounted) return;
    final known = state.sentRequests.any((x) => x.code == code);
    if (known) {
      _toast(L10n.noticeCodeAlreadySent);
      return;
    }
    // Contract chưa có nên chưa biết chủ chuyến của mã này (BUG-007).
    state.addSentRequest(SentRequest(code: code, owner: L10n.notDetermined));
    _toast('${L10n.noticeRequestSent}${state.sentRequests.last.owner}');
  }

  Future<void> _withdraw(AppState state, SentRequest request) async {
    final ok = await showAppDialog(
      context: context,
      title: L10n.tripOf(request.owner),
      message: L10n.noticeWaitingOwner(request.owner),
      confirm: L10n.noticeWithdraw,
      destructive: true,
    );
    if (ok != true || !mounted) return;
    state.withdrawRequest(request.code);
    _toast(L10n.noticeWithdrawn, undo: () => state.restoreSentRequest(request));
  }

  void _openLockReminder(Trip? trip) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LockReminderScreen(trip: trip)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final unread = state.unreadNotices;
    final counts = [0, state.shownInvites.length, state.shownRequests.length];
    // Thẻ Lời mời, Yêu cầu chưa có contract: bản thật chỉ còn một danh sách (BUG-007).
    final tabs = state.uncontractedNotices;
    final tab = tabs ? _tab : 0;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: L10n.noticeTitle,
              onBack: () => Navigator.of(context).maybePop(),
              trailing: tab == 0 && unread > 0
                  ? AppButton(
                      label: L10n.noticeReadAll,
                      variant: AppButtonVariant.text,
                      onPressed: () => _readAll(state),
                    )
                  : null,
            ),
            if (tabs)
              _Tabs(
                index: _tab,
                counts: counts,
                onSelect: (i) => setState(() => _tab = i),
              ),
            Expanded(
              child: switch (tab) {
                1 => _InvitesPane(
                    invites: state.shownInvites,
                    onAccept: (x) => _handle(state, NoticeAcceptInvite(x.id)),
                    onDecline: (x) => _handle(state, NoticeDeclineInvite(x.id)),
                  ),
                2 => _RequestsPane(
                    requests: state.shownRequests,
                    sent: state.sentRequests,
                    onAccept: (x) => _handle(state, NoticeAcceptRequest(x.id)),
                    onDecline: (x) => _handle(state, NoticeDeclineRequest(x.id)),
                    onWithdraw: (x) => _withdraw(state, x),
                    onJoin: () => _joinByCode(state),
                  ),
                _ => _AllPane(
                    state: state,
                    notificationsOn: _launch?.notificationsOn ?? false,
                    onEnable: _askPermission,
                    onOpen: (n) {
                      state.readNotice(n);
                      switch (n.kind) {
                        case NoticeKind.invite:
                          setState(() => _tab = 1);
                        case NoticeKind.request:
                          setState(() => _tab = 2);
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

/// Hộp nhập mã giữ controller của chính nó: hộp còn chạy hiệu ứng đóng sau khi
/// trả kết quả, nên không huỷ controller ở nơi gọi.
class _JoinByCodeDialog extends StatefulWidget {
  const _JoinByCodeDialog();

  @override
  State<_JoinByCodeDialog> createState() => _JoinByCodeDialogState();
}

class _JoinByCodeDialogState extends State<_JoinByCodeDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(L10n.noticeJoinByCode, style: AppTypography.titleMd),
      content: AppField(
        label: L10n.noticeCodeLabel,
        child: TextField(
          controller: _controller,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(border: InputBorder.none, hintText: L10n.noticeCodeHint),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actions: [
        AppButton(label: L10n.cancel, variant: AppButtonVariant.text, onPressed: () => Navigator.pop(context)),
        AppButton(
          label: L10n.noticeSendRequest,
          onPressed: () => Navigator.pop(context, _controller.text.trim().toUpperCase()),
        ),
      ],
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
    required this.notificationsOn,
    required this.onEnable,
    required this.onOpen,
  });

  final AppState state;
  final bool notificationsOn;
  final VoidCallback onEnable;
  final ValueChanged<Notice> onOpen;

  @override
  Widget build(BuildContext context) {
    final notices = [...state.feed];
    final now = DateTime.now();
    bool today(Notice n) => n.at.year == now.year && n.at.month == now.month && n.at.day == now.day;
    final todayList = notices.where(today).toList();
    final earlier = notices.where((n) => !today(n)).toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        if (!notificationsOn)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, 0),
            child: _PermissionCard(onEnable: onEnable),
          ),
        if (todayList.isNotEmpty) ...[
          _GroupTitle(L10n.noticeToday),
          for (final n in todayList) _NoticeRow(notice: n, onTap: () => onOpen(n)),
        ],
        if (earlier.isNotEmpty) ...[
          _GroupTitle(L10n.noticeEarlier),
          for (final n in earlier) _NoticeRow(notice: n, onTap: () => onOpen(n)),
        ],
        if (notices.isEmpty)
          _EmptyState(
            title: L10n.noticeEmpty,
            body: L10n.noticeEmptyBody,
            mascot: notificationsOn,
          ),
      ],
    );
  }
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
  const _NoticeRow({required this.notice, required this.onTap});

  final Notice notice;
  final VoidCallback onTap;

  IconData get _icon => switch (notice.kind) {
        NoticeKind.plan => Icons.auto_awesome,
        NoticeKind.clash => Icons.warning_amber_rounded,
        NoticeKind.expense => Icons.receipt_long,
        NoticeKind.rain => Icons.water_drop_outlined,
        NoticeKind.late => Icons.schedule,
        NoticeKind.reminder => Icons.alarm,
        NoticeKind.invite => Icons.mail_outline,
        NoticeKind.request => Icons.person_add_alt,
        NoticeKind.message => Icons.chat_bubble_outline,
        NoticeKind.follow => Icons.person_outline,
        NoticeKind.post => Icons.photo_camera_outlined,
      };

  bool get _warn => notice.kind == NoticeKind.clash || notice.kind == NoticeKind.late;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = notice.at.year == now.year && notice.at.month == now.month && notice.at.day == now.day;
    final yesterday = notice.at.year == now.subtract(const Duration(days: 1)).year &&
        notice.at.month == now.subtract(const Duration(days: 1)).month &&
        notice.at.day == now.subtract(const Duration(days: 1)).day;
    final when = today
        ? clock(notice.at.hour * 60 + notice.at.minute)
        : yesterday
            ? L10n.noticeYesterday
            : L10n.noticeDay(notice.at.day, notice.at.month);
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
                  color: _warn ? AppColors.warningContainer : AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _icon,
                  size: AppMetrics.icon,
                  color: _warn ? AppColors.onWarningContainer : AppColors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notice.title,
                      style: AppTypography.bodyLg.copyWith(
                        fontWeight: notice.unread ? FontWeight.w700 : FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      notice.detail,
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
                  if (notice.unread) ...[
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

class _InvitesPane extends StatelessWidget {
  const _InvitesPane({required this.invites, required this.onAccept, required this.onDecline});

  final List<TripInvite> invites;
  final ValueChanged<TripInvite> onAccept;
  final ValueChanged<TripInvite> onDecline;

  @override
  Widget build(BuildContext context) {
    if (invites.isEmpty) {
      return ListView(
        children: const [
          _EmptyState(title: L10n.noticeInvitesEmpty, body: L10n.noticeInvitesEmptyBody),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        for (final invite in invites)
          _InviteCard(invite: invite, onAccept: () => onAccept(invite), onDecline: () => onDecline(invite)),
      ],
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.invite, required this.onAccept, required this.onDecline});

  final TripInvite invite;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, 0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 190,
            width: double.infinity,
            child: PlaceImage(name: PlaceImage.keyFor(invite.city)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _Avatar(name: invite.from, size: 44),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invite.from,
                            style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            L10n.noticeInvitedYou(invite.from),
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                Text(invite.city, style: AppTypography.headlineXs.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text(
                  '${dateRange(invite.start, invite.end)}, ${L10n.noticeInvitePeople(invite.people)}',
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
                        onPressed: onDecline,
                      ),
                    ),
                    const SizedBox(width: AppSpace.s2),
                    Expanded(
                      child: AppButton(label: L10n.noticeJoin, block: true, onPressed: onAccept),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestsPane extends StatelessWidget {
  const _RequestsPane({
    required this.requests,
    required this.sent,
    required this.onAccept,
    required this.onDecline,
    required this.onWithdraw,
    required this.onJoin,
  });

  final List<JoinRequest> requests;
  final List<SentRequest> sent;
  final ValueChanged<JoinRequest> onAccept;
  final ValueChanged<JoinRequest> onDecline;
  final ValueChanged<SentRequest> onWithdraw;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty && sent.isEmpty) {
      return ListView(
        children: [
          _EmptyState(title: L10n.noticeRequestsEmpty, body: L10n.noticeRequestsEmptyBody),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, AppSpace.s6),
            child: AppButton(label: L10n.noticeJoinByCode, variant: AppButtonVariant.tonal, block: true, onPressed: onJoin),
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        if (requests.isNotEmpty) ...[
          _GroupTitle(L10n.noticeWaitingTitle),
          for (final request in requests)
            _RequestCard(
              request: request,
              onAccept: () => onAccept(request),
              onDecline: () => onDecline(request),
            ),
        ],
        if (sent.isNotEmpty) ...[
          _GroupTitle(L10n.noticeSentTitle),
          for (final request in sent)
            AppRowLayout(
              onTap: () => onWithdraw(request),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    L10n.tripOf(request.owner),
                    style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  Text(
                    L10n.noticeWaitingOwner(request.owner),
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
              trailing: [Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted)],
            ),
        ],
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.onAccept, required this.onDecline});

  final JoinRequest request;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s4),
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(name: request.from, size: 44),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.from,
                      style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.onPrimaryContainer),
                    ),
                    Text(
                      L10n.noticeWantsToJoin(request.from, request.tripTitle),
                      style: AppTypography.bodyMd.copyWith(color: AppColors.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: L10n.noticeDecline,
                  variant: AppButtonVariant.secondary,
                  block: true,
                  onPressed: onDecline,
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: AppButton(label: L10n.noticeAccept, block: true, onPressed: onAccept),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
      child: Text(
        name.trim().isEmpty ? '?' : name.trim().split(RegExp(r'\s+')).last.characters.first,
        style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
      ),
    );
  }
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
