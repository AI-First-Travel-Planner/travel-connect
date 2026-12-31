import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_icons.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';
import '../../../l10n/strings.dart';
import '../../../result/result.dart';
import '../../../widgets/app_widgets.dart';
import '../../community/presentation/community_sheets.dart';
import '../../community/presentation/community_widgets.dart';
import '../domain/trip_members.dart';
import '../domain/trip_members_repository.dart';
import '../state/deferred_rejections.dart';
import '../state/my_join_requests_controller.dart';

// Việc với thành viên chuyến dùng ở nhiều màn: RD-05, RD-11, RD-11d, RD-13.

/// Hỏi rồi rời chuyến, tự báo kết quả. `null`: người dùng thôi. [onSending]: đã đồng ý, bắt đầu gửi.
Future<Result<void>?> confirmAndLeaveTrip(
  BuildContext context,
  TripMembersRepository repository, {
  required String tripId,
  required String? title,
  VoidCallback? onSending,
}) async {
  final l = context.l10n;
  final root = rootMessengerOf(context);
  final agreed = await showAppDialog(
    context: context,
    title: l.collabLeaveTitle(title ?? l.notDetermined),
    message: l.collabLeaveBody,
    confirm: l.collabLeaveConfirm,
    destructive: true,
  );
  if (agreed != true) return null;
  onSending?.call();
  final result = await repository.leave(tripId);
  switch (result) {
    case Ok():
      _say(root, l.collabLeft);
    case Err(:final failure):
      showCommunityFailure(root, failure);
  }
  return result;
}

/// Báo ở messenger ngoài cùng: màn hoặc dòng gọi có thể đã mất sau khi máy chủ trả lời.
void _say(ScaffoldMessengerState root, String text) {
  if (!root.mounted) return;
  root
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Từ chối có Hoàn tác: ẩn ngay, hết giờ mới [send]. Vẫn gửi khi màn gọi đã đóng.
void rejectWithUndo(
  BuildContext context,
  DeferredRejections rejections, {
  required String id,
  required String message,
  required Future<Result<void>> Function() send,
}) {
  final root = rootMessengerOf(context);
  final held = rejections.hold(id);
  // Bỏ hẳn thanh cũ, không để thanh này xếp hàng: `clearSnackBars` ở màn khác bỏ thanh đang xếp hàng mà không báo
  // `closed`, lời từ chối sẽ không bao giờ được gửi.
  root.removeCurrentSnackBar();
  final shown = root.showSnackBar(
    SnackBar(
      content: Text(message),
      persist: false,
      action: SnackBarAction(label: context.l10n.communityUndo, onPressed: () => rejections.restore(id)),
    ),
  );
  // Bấm Hoàn tác thì lần từ chối này không còn được giữ nên `commit` không gửi gì.
  shown.closed.then((_) async {
    final failure = await rejections.commit(held, send);
    if (failure != null) showCommunityFailure(root, failure);
  });
}

/// Tấm một yêu cầu của tôi đang chờ, có Thu hồi.
Future<void> showJoinRequestSheet(BuildContext context, WidgetRef ref, MyJoinRequest request) async {
  final l = context.l10n;
  final root = rootMessengerOf(context);
  final withdraw = await showAppSheet<bool>(
    context: context,
    child: Builder(
      builder: (context) => CommunitySheet(
        title: l.tripsPendingTitle(request.ownerName),
        subtitle: l.tripsPendingSubtitle(request.ownerName),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.collabWaitBody, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: AppSpace.s4),
              AppButton(
                label: L10n.noticeWithdraw,
                variant: AppButtonVariant.secondary,
                block: true,
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (withdraw != true || !context.mounted) return;
  switch (await ref.read(myJoinRequestsProvider.notifier).withdraw(request.id)) {
    case Ok():
      _say(root, L10n.noticeWithdrawn);
    case Err(:final failure):
      showCommunityFailure(root, failure);
    case null:
      break;
  }
}

/// Một yêu cầu của tôi đang chờ, ở RD-05h và RD-11.
class JoinRequestRow extends ConsumerWidget {
  const JoinRequestRow({super.key, required this.request});

  final MyJoinRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: AppRowLayout(
            icon: AppIcons.hourglass,
            iconColor: AppColors.primary,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.tripsPendingTitle(request.ownerName),
                  style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                ),
                Text(
                  l.tripsPendingSubtitle(request.ownerName),
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
            trailing: [Icon(AppIcons.caretRight, size: 20, color: AppColors.textMuted)],
            onTap: () => showJoinRequestSheet(context, ref, request),
          ),
        ),
      ),
    );
  }
}
