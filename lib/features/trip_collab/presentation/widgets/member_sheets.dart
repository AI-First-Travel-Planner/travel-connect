import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/presentation/community_sheets.dart';
import '../../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../../core/shared/trip_members/domain/trip_members.dart';
import '../../../../core/widgets/app_widgets.dart';

String tripRoleLabel(AppLocalizations l, TripRole role) => switch (role) {
      TripRole.owner => l.collabRoleOwner,
      TripRole.editor => l.collabRoleEditor,
      TripRole.viewer => l.collabRoleViewer,
      TripRole.namedOnly => l.collabNoAccount,
      TripRole.unknown => l.notDetermined,
    };

/// Hai vai trò trưởng nhóm đặt được cho người khác.
const assignableRoles = [TripRole.viewer, TripRole.editor];

/// Dòng phụ của một người: vai trò và tên người dùng.
String memberCaption(AppLocalizations l, TripMember member) {
  final role = tripRoleLabel(l, member.role);
  final username = member.isMe ? null : member.profile?.username;
  return username == null ? role : l.collabRoleAndHandle(role, username);
}

/// Cách thêm người (RD-13b).
enum AddPersonWay { named, username, code }

Future<AddPersonWay?> showAddPersonSheet(BuildContext context) => showAppSheet<AddPersonWay>(
      context: context,
      child: Builder(
        builder: (context) {
          final l = context.l10n;
          return CommunitySheet(
            title: l.collabAdd,
            child: Column(
              children: [
                for (final (way, label) in [
                  (AddPersonWay.named, l.collabAddNamed),
                  (AddPersonWay.username, l.collabInviteByUsername),
                  (AddPersonWay.code, l.collabInviteByCode),
                ])
                  CommunitySheetRow(title: label, onTap: () => Navigator.pop(context, way)),
              ],
            ),
          );
        },
      ),
    );

/// Việc chọn ở tấm một thành viên. Màn làm việc đó sau khi tấm đóng.
enum MemberAction { profile, makeViewer, makeEditor, transfer, invite, remove }

/// Tấm một thành viên. [canManage]: người xem là trưởng nhóm.
Future<MemberAction?> showMemberSheet(BuildContext context, TripMember member, {required bool canManage}) =>
    showAppSheet<MemberAction>(
      context: context,
      child: Builder(
        builder: (context) {
          final l = context.l10n;
          void pick(MemberAction action) => Navigator.pop(context, action);
          final username = member.profile?.username;
          final assignable = canManage && assignableRoles.contains(member.role);
          return CommunitySheet(
            title: member.name,
            subtitle: member.role == TripRole.namedOnly ? l.collabNoAccount : (username == null ? null : '@$username'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (member.profile != null)
                  SheetActionRow(
                    icon: AppIcons.navMe,
                    label: l.collabViewProfile,
                    onTap: () => pick(MemberAction.profile),
                  ),
                if (assignable) ...[
                  AppSection(title: l.collabRoleTitle),
                  for (final role in assignableRoles)
                    _RoleRow(
                      role: role,
                      selected: role == member.role,
                      onTap: () => pick(role == TripRole.editor ? MemberAction.makeEditor : MemberAction.makeViewer),
                    ),
                  const SizedBox(height: AppSpace.s3),
                  SheetActionRow(
                    icon: AppIcons.usersThree,
                    label: l.collabTransfer,
                    onTap: () => pick(MemberAction.transfer),
                  ),
                ],
                if (canManage && member.role == TripRole.namedOnly)
                  SheetActionRow(
                    icon: AppIcons.userPlus,
                    label: l.collabInviteNamed,
                    onTap: () => pick(MemberAction.invite),
                  ),
                if (canManage && member.role != TripRole.owner)
                  SheetActionRow(
                    icon: AppIcons.userMinus,
                    label: member.role == TripRole.namedOnly ? l.collabRemoveNamed : l.collabRemove,
                    danger: true,
                    onTap: () => pick(MemberAction.remove),
                  ),
              ],
            ),
          );
        },
      ),
    );

enum InvitationAction { again, revoke }

/// Tấm một lời mời đã gửi. Đang chờ thì nhắc hoặc thu hồi; còn lại thì mời lại hoặc xoá dòng.
Future<InvitationAction?> showInvitationSheet(BuildContext context, TripInvitation invitation) =>
    showAppSheet<InvitationAction>(
      context: context,
      child: Builder(
        builder: (context) {
          final l = context.l10n;
          final pending = invitation.status == InvitationStatus.pending;
          final username = invitation.invitee.username;
          return CommunitySheet(
            title: invitation.invitee.displayName,
            subtitle: username == null ? null : '@$username',
            child: Column(
              children: [
                SheetActionRow(
                  icon: AppIcons.paperPlaneTilt,
                  label: pending ? l.collabRemind : l.collabInviteAgain,
                  onTap: () => Navigator.pop(context, InvitationAction.again),
                ),
                SheetActionRow(
                  icon: AppIcons.trash,
                  label: pending ? l.collabRevoke : l.collabForget,
                  danger: true,
                  onTap: () => Navigator.pop(context, InvitationAction.revoke),
                ),
              ],
            ),
          );
        },
      ),
    );

/// Một việc trong tấm; việc nguy hiểm chữ đỏ.
class SheetActionRow extends StatelessWidget {
  const SheetActionRow({super.key, required this.icon, required this.label, required this.onTap, this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          button: true,
          child: AppRowLayout(
            icon: icon,
            iconColor: danger ? AppColors.error : AppColors.primary,
            title: Text(
              label,
              style: AppTypography.body.copyWith(color: danger ? AppColors.error : AppColors.textPrimary),
            ),
            onTap: onTap,
          ),
        ),
      );
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({required this.role, required this.selected, required this.onTap});

  final TripRole role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: AppRowLayout(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tripRoleLabel(l, role), style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
              Text(
                role == TripRole.editor ? l.collabEditorHint : l.collabViewerHint,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          trailing: [if (selected) Icon(AppIcons.check, size: 20, color: AppColors.primary)],
          onTap: onTap,
        ),
      ),
    );
  }
}
