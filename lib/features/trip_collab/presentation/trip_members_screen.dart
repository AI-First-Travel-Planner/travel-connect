import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../core/shared/trip_members/domain/trip_access.dart';
import '../../../core/shared/trip_members/domain/trip_members.dart';
import '../../../core/shared/trip_members/presentation/trip_member_actions.dart';
import '../../../core/shared/trip_members/state/deferred_rejections.dart';
import '../../../core/shared/trip_members/state/trip_members_providers.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/state_view.dart';
import '../state/trip_members_controller.dart';
import 'widgets/add_named_sheet.dart';
import 'widgets/invite_sheet.dart';
import 'widgets/join_code_sheet.dart';
import 'widgets/member_sheets.dart';

/// Chừa cho nút nổi ở cuối danh sách.
const double _fabSpace = 96;

/// Đi cùng nhau (RD-13): thành viên, người xin vào, lời mời đã gửi. Prototype: `man-13.js`.
/// Bình chọn, nhật ký chưa có ở máy chủ nên chưa có hàng tab.
class TripMembersScreen extends ConsumerStatefulWidget {
  const TripMembersScreen({super.key, required this.tripId, this.title});

  final String tripId;

  /// Tên chuyến ở nơi gọi; `null` thì dùng tên đọc từ máy chủ.
  final String? title;

  @override
  ConsumerState<TripMembersScreen> createState() => _TripMembersScreenState();
}

class _TripMembersScreenState extends ConsumerState<TripMembersScreen> {
  late final String _tripId = widget.tripId;

  // Hoàn tác và lỗi về muộn còn chạy sau khi màn đóng nên không đi qua `ref`, `context`.
  late final ProviderContainer _container;
  late final ScaffoldMessengerState _root;

  /// Dòng đang chờ máy chủ.
  final _busy = <String>{};

  static const _costKey = 'cost';
  static const _leaveKey = 'leave';

  TripMembersController get _controller => _container.read(tripMembersControllerProvider(_tripId).notifier);

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    _root = rootMessengerOf(context);
  }

  void _reload() => ref.invalidate(tripMembersControllerProvider(_tripId));

  /// Gửi một việc của dòng [key]; dòng đang gửi thì bỏ lần bấm sau. Lỗi thì báo, xong thì gọi [done] nếu còn ở màn.
  Future<void> _send<T>(String key, Future<Result<T>?> Function() send, {void Function(T value)? done}) async {
    if (!_busy.add(key)) return;
    if (mounted) setState(() {});
    try {
      switch (await send()) {
        case Ok(:final value):
          if (mounted) done?.call(value);
        case Err(:final failure):
          showCommunityFailure(_root, failure);
        case null:
          break;
      }
    } finally {
      _busy.remove(key);
      if (mounted) setState(() {});
    }
  }

  void _snack(String text, {VoidCallback? onUndo}) => showCommunitySnack(context, text, onUndo: onUndo);

  Future<void> _approve(TripJoinRequest request) => _send(
        request.id,
        () => _controller.approve(request),
        done: (_) => _snack(context.l10n.collabJoined(request.applicant.displayName)),
      );

  void _reject(TripJoinRequest request) {
    final repository = ref.read(tripMembersRepositoryProvider);
    rejectWithUndo(
      context,
      ref.read(deferredRejectionsProvider.notifier),
      id: request.id,
      message: context.l10n.collabRejected(request.applicant.displayName),
      send: () async {
        final result = await repository.reject(_tripId, request.id);
        if (mounted) {
          if (result case Err(:final failure) when isStaleMembersFailure(failure)) _reload();
        }
        return result;
      },
    );
  }

  Future<void> _openMember(TripMember member, {required bool canManage}) async {
    final action = await showMemberSheet(context, member, canManage: canManage);
    if (!mounted) return;
    switch (action) {
      case null:
        break;
      case MemberAction.profile:
        await ref.read(communityNavigatorProvider).openPerson(context, member.profile!.accountId);
      case MemberAction.makeViewer:
        await _setRole(member, TripRole.viewer);
      case MemberAction.makeEditor:
        await _setRole(member, TripRole.editor);
      case MemberAction.transfer:
        await _transfer(member);
      case MemberAction.invite:
        await showInviteSheet(context, _tripId);
      case MemberAction.remove:
        await _remove(member);
    }
  }

  Future<void> _setRole(TripMember member, TripRole role) async {
    if (role == member.role) return;
    await _send(
      member.id,
      () => _controller.setRole(member.id, role),
      done: (_) => _snack(
        context.l10n.collabRoleChanged(member.name, tripRoleLabel(context.l10n, role)),
        onUndo: () => _send(member.id, () => _controller.setRole(member.id, member.role)),
      ),
    );
  }

  Future<void> _transfer(TripMember member) async {
    final l = context.l10n;
    final agreed = await showAppDialog(
      context: context,
      title: l.collabTransferTitle(member.name),
      message: l.collabTransferBody(member.name),
      confirm: l.collabTransferConfirm,
    );
    if (agreed != true || !mounted) return;
    await _send(
      member.id,
      () => _controller.transferOwnership(member.id),
      done: (_) => _snack(l.collabRoleChanged(member.name, l.collabRoleOwner)),
    );
  }

  Future<void> _remove(TripMember member) async {
    final l = context.l10n;
    final named = member.role == TripRole.namedOnly;
    final agreed = await showAppDialog(
      context: context,
      title: named ? l.collabRemoveNamedTitle(member.name) : l.collabRemoveTitle(member.name),
      message: named ? l.collabRemoveNamedBody : l.collabRemoveBody(member.name),
      confirm: named ? l.collabRemoveNamedConfirm : l.collabRemoveConfirm,
      destructive: true,
    );
    if (agreed != true || !mounted) return;
    await _send(
      member.id,
      () => _controller.remove(member.id),
      done: (_) => _snack(l.collabRemoved(member.name)),
    );
  }

  Future<void> _openInvitation(TripInvitation invitation) async {
    final action = await showInvitationSheet(context, invitation);
    if (action == null || !mounted) return;
    final l = context.l10n;
    final pending = invitation.status == InvitationStatus.pending;
    final name = invitation.invitee.displayName;
    await switch (action) {
      InvitationAction.again => _send(
          invitation.id,
          // Vai trò bản này chưa biết thì không gửi lại được: mời làm Người xem, quyền thấp nhất.
          () => _controller.invite(
            invitation.invitee,
            invitation.role == TripRole.unknown ? TripRole.viewer : invitation.role,
          ),
          done: (_) => _snack(pending ? l.collabReminded(name) : l.collabInvitedName(name)),
        ),
      InvitationAction.revoke => _send(
          invitation.id,
          () => _controller.revoke(invitation.id),
          done: (_) => _snack(pending ? l.collabRevoked : l.collabForgotten),
        ),
    };
  }

  Future<void> _add() async {
    final way = await showAddPersonSheet(context);
    if (way == null || !mounted) return;
    switch (way) {
      case AddPersonWay.named:
        final added = await showAddNamedSheet(context, _tripId);
        if (added != null && mounted) _snack(context.l10n.collabAdded(added.name));
      case AddPersonWay.username:
        await showInviteSheet(context, _tripId);
      case AddPersonWay.code:
        await showJoinCodeSheet(context, _tripId);
    }
  }

  Future<void> _countFor(TripParty party, int count) async {
    final l = context.l10n;
    if (party.planning) {
      final agreed = await showAppDialog(
        context: context,
        title: l.collabCostAskTitle(count),
        message: l.collabCostAskBody,
        confirm: l.collabCostAskConfirm,
      );
      if (agreed != true || !mounted) return;
    }
    TripPartyController controller() => _container.read(tripPartyControllerProvider(_tripId).notifier);
    await _send(
      _costKey,
      () => controller().setTravelerCount(count),
      done: (_) => _snack(
        l.collabCostDone(count),
        onUndo: () => _send(_costKey, () => controller().setTravelerCount(party.travelerCount)),
      ),
    );
  }

  Future<void> _leave(String? title) async {
    final navigator = ref.read(communityNavigatorProvider);
    final result = await confirmAndLeaveTrip(
      context,
      ref.read(tripMembersRepositoryProvider),
      tripId: _tripId,
      title: title,
      onSending: () {
        if (mounted) setState(() => _busy.add(_leaveKey));
      },
    );
    if (!mounted) return;
    setState(() => _busy.remove(_leaveKey));
    switch (result) {
      case Ok():
        // Lịch trình, RD-11d của chuyến này có thể đang nằm dưới: không còn quyền xem nên đóng hết.
        // Trang chủ còn giữ danh sách chuyến đã đọc: bỏ để RD-11 đọc lại, không còn chuyến vừa rời.
        _container.invalidate(tripListControllerProvider);
        final routes = Navigator.of(context);
        routes.popUntil((route) => route.isFirst);
        await navigator.openMyTrips(routes.context);
      case Err():
        _reload();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final provider = tripMembersControllerProvider(_tripId);
    ref.listen(provider, (_, next) {
      // Lần đọc đầu lỗi thì thân màn đã báo; chỉ báo thêm khi còn giữ nội dung cũ.
      if (next.isLoading || !next.hasValue || _isGone(next.error)) return;
      if (next.error case final Failure failure) _snack(communityFailureText(context, failure));
    });
    final value = ref.watch(provider);
    final party = ref.watch(tripPartyControllerProvider(_tripId)).value;
    final gone = _isGone(value.error);
    final members = gone ? null : value.value;
    final title = widget.title ?? party?.title;
    return PopScope(
      canPop: !_busy.contains(_leaveKey),
      child: Scaffold(
        backgroundColor: AppColors.background,
        floatingActionButton: members == null || !members.myRole.canManageTrip
            ? null
            : FloatingActionButton.extended(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                onPressed: _add,
                icon: Icon(AppIcons.userPlus),
                label: Text(l.collabAdd),
              ),
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(title: title ?? l.collabMembers, onBack: () => Navigator.of(context).maybePop()),
              Expanded(
                child: gone
                    ? StateView.empty(message: l.tripNotFound)
                    : members != null
                        ? _content(members, party, title)
                        : AsyncStateView<TripMembers>(
                            value: value,
                            isEmpty: (_) => false,
                            onRetry: _reload,
                            data: (members) => _content(members, party, title),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(TripMembers members, TripParty? party, String? title) {
    final l = context.l10n;
    final canManage = members.myRole.canManageTrip;
    final hidden = ref.watch(deferredRejectionsProvider);
    // Chỉ Trưởng nhóm thấy người xin vào và lời mời (`collab-api.md` §2.1).
    final requests = [for (final r in members.joinRequests) if (canManage && !hidden.contains(r.id)) r];
    final people = [...members.members.where((m) => m.isMe), ...members.members.where((m) => !m.isMe)];
    final alone = people.length == 1 && requests.isEmpty && members.invitations.isEmpty;
    final counted = party?.travelerCount ?? 1;
    return ListView(
      padding: const EdgeInsets.only(top: AppSpace.s2, bottom: _fabSpace),
      children: [
        for (final request in requests) _requestBlock(request),
        _box([
          for (final member in people)
            _PersonRow(
              name: member.isMe ? l.collabMe : member.name,
              photoName: member.name,
              photo: member.profile?.avatar,
              caption: memberCaption(l, member),
              busy: _busy.contains(member.id),
              onTap: member.isMe || (member.profile == null && !canManage)
                  ? null
                  : () => _openMember(member, canManage: canManage),
            ),
        ]),
        if (canManage && alone) const _Alone(),
        if (canManage && party != null && people.length > counted) _costBlock(l, party, counted, people.length),
        if (canManage && members.invitations.isNotEmpty) ...[
          AppSection(title: l.collabInvited, sub: l.collabInvitedHint),
          _box([
            for (final invitation in members.invitations)
              _PersonRow(
                name: invitation.invitee.displayName,
                photoName: invitation.invitee.displayName,
                photo: invitation.invitee.avatar,
                caption: switch (invitation.status) {
                  InvitationStatus.pending => l.collabStatusPending,
                  InvitationStatus.declined => l.collabStatusDeclined,
                  InvitationStatus.expired => l.collabStatusExpired,
                  InvitationStatus.unknown => l.notDetermined,
                },
                busy: _busy.contains(invitation.id),
                onTap: () => _openInvitation(invitation),
              ),
          ]),
        ],
        if (members.myRole.canLeaveTrip) ...[
          const SizedBox(height: AppSpace.s4),
          _box([
            SheetActionRow(
              icon: AppIcons.signOut,
              label: l.tripsLeaveAction,
              danger: true,
              onTap: _busy.contains(_leaveKey) ? null : () => _leave(title),
            ),
          ]),
        ],
      ],
    );
  }

  Widget _box(List<Widget> rows) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
        ),
      );

  Widget _block(List<Widget> children) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s3),
        child: DecoratedBox(
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.s4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      );

  Widget _requestBlock(TripJoinRequest request) {
    final busy = _busy.contains(request.id);
    final person = request.applicant;
    return KeyedSubtree(
      key: ValueKey(request.id),
      child: _block([
        Row(
          children: [
            CommunityAvatar(name: person.displayName, photo: person.avatar),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Text(
                context.l10n.collabWantsToJoin(person.displayName),
                style: AppTypography.body.copyWith(color: AppColors.textPrimary),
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
                onPressed: busy ? null : () => _reject(request),
              ),
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: AppButton(
                label: L10n.noticeAccept,
                block: true,
                busy: busy,
                onPressed: () => _approve(request),
              ),
            ),
          ],
        ),
      ]),
    );
  }

  Widget _costBlock(AppLocalizations l, TripParty party, int counted, int people) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s3),
        child: _block([
          Text(l.collabCostNow(counted), style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpace.s3),
          AppButton(
            label: l.collabCostFor(people),
            variant: AppButtonVariant.tonal,
            block: true,
            busy: _busy.contains(_costKey),
            onPressed: () => _countFor(party, people),
          ),
        ]),
      );
}

bool _isGone(Object? error) => error is ApiFailure && error.code == 'TRIP_NOT_FOUND';

/// Một người: ảnh, tên, dòng phụ. [onTap] `null` thì không phải nút.
class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.name,
    required this.photoName,
    required this.photo,
    required this.caption,
    required this.busy,
    required this.onTap,
  });

  final String name;

  /// Tên để lấy chữ tắt khi chưa có ảnh: dòng "Bạn" vẫn hiện chữ tắt tên thật.
  final String photoName;
  final CommunityPhoto? photo;
  final String caption;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          button: onTap != null,
          child: AppRowLayout(
            title: Row(
              children: [
                CommunityAvatar(name: photoName, photo: photo),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      ),
                      Text(caption, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            trailing: [
              if (busy)
                const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              else if (onTap != null)
                Icon(AppIcons.caretRight, size: 20, color: AppColors.textMuted),
            ],
            onTap: busy ? null : onTap,
          ),
        ),
      );
}

/// Chỉ có mình trong chuyến; nút thêm người là nút nổi.
class _Alone extends StatelessWidget {
  const _Alone();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpace.s5),
        child: Column(
          children: [
            const ExcludeSemantics(child: AppMascot(size: 132, mood: MascotMood.hi)),
            const SizedBox(height: AppSpace.s3),
            Text(
              context.l10n.collabAlone,
              textAlign: TextAlign.center,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpace.s1),
            Text(
              context.l10n.collabAloneBody,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
}
