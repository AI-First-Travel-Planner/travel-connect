import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_sheets.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../state/person_controller.dart';

enum PersonMenuAction { invite, toggleHidden, block, report }

/// Menu bật ra dưới nút ba chấm; [anchor] là context của nút. Đang chặn thì chỉ còn Báo cáo.
Future<PersonMenuAction?> showPersonMenu(
  BuildContext anchor, {
  required String name,
  required bool blocked,
  required bool authorHidden,
}) {
  final l10n = anchor.l10n;
  final box = anchor.findRenderObject()! as RenderBox;
  final top = box.localToGlobal(Offset(0, box.size.height)).dy;
  final items = [
    if (!blocked) ...[
      (PersonMenuAction.invite, AppIcons.suitcase, l10n.personMenuInvite),
      authorHidden
          ? (PersonMenuAction.toggleHidden, AppIcons.eye, l10n.personMenuShow(name))
          : (PersonMenuAction.toggleHidden, AppIcons.eyeSlash, l10n.communityHideAuthor(name)),
      (PersonMenuAction.block, AppIcons.prohibit, l10n.personMenuBlock(name)),
    ],
    (PersonMenuAction.report, AppIcons.flag, l10n.communityReport),
  ];
  return showDialog<PersonMenuAction>(
    context: anchor,
    useSafeArea: false,
    barrierColor: AppOverlay.photoInk.withValues(alpha: 0.56),
    builder: (context) => Stack(
      children: [
        Positioned(
          top: top,
          left: AppSpace.s3,
          right: AppSpace.s3,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (action, icon, label) in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.s2),
                  child: _MenuPill(
                    icon: icon,
                    label: label,
                    danger: action == PersonMenuAction.report,
                    onTap: () => Navigator.pop(context, action),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MenuPill extends StatelessWidget {
  const _MenuPill({required this.icon, required this.label, required this.danger, required this.onTap});

  final IconData icon;
  final String label;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.textPrimary;
    return Material(
      color: AppColors.surface,
      elevation: AppElevation.dialog,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s4, AppSpace.s1),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: AppSpace.s2),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: color),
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

/// Tấm "Mời … đi cùng". Trả `null` khi đóng; `trip` là `null` khi người dùng chọn lên lịch mới.
Future<({TripPick? trip})?> showPersonInviteSheet(BuildContext context, {required String accountId, required String name}) =>
    showAppSheet<({TripPick? trip})>(
      context: context,
      child: _InviteSheet(accountId: accountId, name: name),
    );

class _InviteSheet extends ConsumerWidget {
  const _InviteSheet({required this.accountId, required this.name});

  final String accountId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trips = ref.watch(personInviteTripsProvider(accountId));
    final Widget body;
    if (trips.hasValue) {
      body = trips.requireValue.isEmpty ? _empty(context) : _rows(context, trips.requireValue);
    } else if (trips.error case final error? when !trips.isLoading) {
      // Máy chủ chưa có route thì thử lại cũng vô ích.
      body = error is UnsupportedFailure
          ? Padding(
              padding: const EdgeInsets.all(AppSpace.s5),
              child: Text(communityFailureText(context, error), textAlign: TextAlign.center, style: AppTypography.bodyMd),
            )
          : StateView.failure(error, onRetry: () => ref.invalidate(personInviteTripsProvider(accountId)));
    } else {
      body = const StateView.loading();
    }
    return CommunitySheet(title: l10n.personInviteTitle(name), subtitle: l10n.personInviteSubtitle, child: body);
  }

  Widget _rows(BuildContext context, List<TripPick> trips) {
    final l10n = context.l10n;
    return Column(
      children: [
        for (final trip in trips)
          CommunitySheetRow(
            title: trip.title,
            subtitle: switch (trip.state) {
              TripPickState.joined => l10n.personInviteJoined,
              TripPickState.invited => l10n.personInvitePending,
              _ => _dates(trip),
            },
            locked: trip.state == TripPickState.joined || trip.state == TripPickState.invited,
            onTap: () => Navigator.pop(context, (trip: trip)),
          ),
      ],
    );
  }

  static String? _dates(TripPick trip) {
    final start = DateTime.tryParse(trip.startDate ?? '');
    final end = DateTime.tryParse(trip.endDate ?? '');
    return start == null || end == null ? null : dateRange(start, end);
  }

  Widget _empty(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.personInviteEmpty,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              label: context.l10n.personInvitePlan,
              icon: AppIcons.sparkleFill,
              block: true,
              onPressed: () => Navigator.pop(context, (trip: null)),
            ),
          ],
        ),
      );
}
