import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/domain/username_rule.dart';
import '../../../../core/shared/community/presentation/community_sheets.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../../core/shared/trip_members/domain/trip_members.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';
import '../../state/invite_candidates_provider.dart';
import '../../state/trip_members_controller.dart';
import 'member_sheets.dart';

const _typingPause = Duration(milliseconds: 400);

/// Tấm "Mời ai đi cùng?" (RD-13c). Mời xong vẫn ở lại để mời người khác.
Future<void> showInviteSheet(BuildContext context, String tripId) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
        child: _InviteSheet(tripId: tripId),
      ),
    );

class _InviteSheet extends ConsumerStatefulWidget {
  const _InviteSheet({required this.tripId});

  final String tripId;

  @override
  ConsumerState<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<_InviteSheet> {
  final _text = TextEditingController();
  Timer? _debounce;

  /// Chữ trong ô, đã chuẩn hoá.
  String _query = '';

  /// Tên người dùng đang hỏi máy chủ; `null` là chưa đủ để hỏi hoặc còn đang gõ.
  String? _username;
  TripRole _role = TripRole.viewer;
  final _busy = <String>{};
  Failure? _failure;

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final query = UsernameRule.normalize(text).replaceFirst(RegExp('^@+'), '');
    if (query == _query) return;
    _debounce?.cancel();
    setState(() {
      _query = query;
      _username = null;
    });
    if (UsernameRule.check(query) == null) {
      _debounce = Timer(_typingPause, () => setState(() => _username = query));
    }
  }

  Future<void> _invite(AuthorRef person) async {
    if (_busy.contains(person.accountId)) return;
    setState(() {
      _busy.add(person.accountId);
      _failure = null;
    });
    final result = await ref.read(tripMembersControllerProvider(widget.tripId).notifier).invite(person, _role);
    if (!mounted) return;
    setState(() {
      _busy.remove(person.accountId);
      if (result case Err(:final failure)) _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final members = ref.watch(tripMembersControllerProvider(widget.tripId)).value;
    return CommunitySheet(
      title: l.collabInviteTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
            child: AppField(
              label: l.collabInviteField,
              child: Semantics(
                label: l.collabInviteField,
                child: TextField(
                  controller: _text,
                  autocorrect: false,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(border: InputBorder.none),
                  onChanged: _onChanged,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s2),
            child: Wrap(
              spacing: AppSpace.s2,
              runSpacing: AppSpace.s2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l.collabRoleTitle, style: AppTypography.label.copyWith(color: AppColors.textPrimary)),
                for (final role in assignableRoles)
                  AppChip(
                    label: tripRoleLabel(l, role),
                    selected: role == _role,
                    onPressed: () => setState(() => _role = role),
                  ),
              ],
            ),
          ),
          if (_failure case final failure?)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s1),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  communityFailureText(context, failure),
                  style: AppTypography.bodySm.copyWith(color: AppColors.error),
                ),
              ),
            ),
          if (members != null) ..._people(members),
        ],
      ),
    );
  }

  List<Widget> _people(TripMembers members) {
    final l = context.l10n;
    final me = members.members.where((m) => m.isMe).firstOrNull?.profile?.accountId;
    final following = me == null ? null : ref.watch(inviteFollowingProvider(me));
    final username = _username;
    final found = username == null ? null : ref.watch(invitePersonProvider(username));

    final rows = [
      for (final p in following?.value ?? const <AuthorRef>[])
        if (_query.isEmpty || p.displayName.toLowerCase().contains(_query) || (p.username ?? '').contains(_query)) p,
    ];
    final person = found?.value;
    if (person != null && rows.every((p) => p.accountId != person.accountId)) rows.insert(0, person);

    if (rows.isNotEmpty) return [for (final p in rows) _personRow(p, members)];
    if (_query.isEmpty) {
      // Danh sách theo dõi chỉ là gợi ý: đọc lỗi thì vẫn tìm theo tên người dùng được.
      return [
        if (following?.isLoading ?? false) const _Loading() else _notice(l.collabInviteStart),
      ];
    }
    if ((found?.isLoading ?? false) || (_debounce?.isActive ?? false) || (following?.isLoading ?? false)) {
      return const [_Loading()];
    }
    // Chữ chưa phải tên người dùng thì chưa hỏi máy chủ: không được nói là không có người này.
    if (username == null) return [_notice(l.collabInviteStart)];
    if (found?.error case final error?) {
      return [StateView.failure(error, onRetry: () => ref.invalidate(invitePersonProvider(username)))];
    }
    return [_notice(l.personNotFound, l.collabInviteNotFoundBody)];
  }

  Widget _notice(String title, [String? body]) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s4),
        child: Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: AppColors.textPrimary),
              ),
              if (body != null)
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
            ],
          ),
        ),
      );

  Widget _personRow(AuthorRef person, TripMembers members) {
    final l = context.l10n;
    final joined = members.members.any((m) => m.profile?.accountId == person.accountId);
    final invited = members.invitations.any(
      (i) => i.invitee.accountId == person.accountId && i.status == InvitationStatus.pending,
    );
    final username = person.username;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
      child: Row(
        children: [
          CommunityAvatar(name: person.displayName, photo: person.avatar),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                ),
                if (username != null)
                  Text(
                    '@$username',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s2),
          if (joined || invited)
            Text(
              joined ? l.collabAlreadyIn : l.collabInvited,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            )
          else
            Semantics(
              label: l.collabInviteLabel(person.displayName),
              button: true,
              excludeSemantics: true,
              onTap: () => _invite(person),
              child: AppButton(
                label: l.collabInviteAction,
                variant: AppButtonVariant.tonal,
                busy: _busy.contains(person.accountId),
                onPressed: () => _invite(person),
              ),
            ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.l10n.stateLoading,
        child: const Padding(
          padding: EdgeInsets.all(AppSpace.s5),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
}
