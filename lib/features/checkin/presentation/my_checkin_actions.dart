import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/checkin_repository.dart';
import '../state/checkin_places_controller.dart';
import 'checkin_flow.dart';
import 'checkin_form_screen.dart';

/// Mở màn sửa bài check-in của mình, xong thì báo ở màn đang gọi (RD-50p, TASK-193).
Future<void> editMyCheckin(BuildContext context, CheckinPost post, {required bool canPostPublicly}) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await Navigator.of(context).push(
    MaterialPageRoute<Result<void>>(builder: (_) => CheckinEditFlow(post: post, canPostPublicly: canPostPublicly)),
  );
  switch (result) {
    case Ok():
      _showSaved(messenger);
    case Err(:final failure):
      _showFailure(messenger, failure);
    case null:
      break;
  }
}

/// Chọn mức khác thì lưu ngay.
Future<void> changeMyCheckinAudience(BuildContext context, CheckinPost post, {required bool canPostPublicly}) async {
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final current = post.visibility ?? PostVisibility.private;
  final chosen = await showCheckinAudienceSheet(
    context,
    selected: current,
    canPostPublicly: canPostPublicly || current == PostVisibility.public,
  );
  if (chosen == null || chosen == current) return;

  final session = container.read(communitySessionProvider);
  final posts = container.read(sharedPostRevisionProvider.notifier);
  final feed = container.read(feedRepositoryProvider);
  var result = await container
      .read(checkinRepositoryProvider)
      .updatePost(post.id, CheckinEdit(version: post.version, visibility: chosen));
  if (result case Err(failure: ApiFailure(code: 'COMMUNITY_POST_VERSION_CONFLICT'))) {
    // Lần chọn trước có thể đã tới máy chủ mà app không nhận được trả lời: bài đang ở đúng mức vừa chọn thì là đã lưu.
    if (await feed.fetchPost(post.id) case Ok(value: CheckinPost(:final version, :final visibility))
        when version == post.version + 1 && visibility == chosen) {
      result = const Ok(null);
    }
  }
  if (!identical(session, container.read(communitySessionProvider))) return;
  switch (result) {
    case Ok():
      posts.bump();
      _showSaved(messenger);
    case Err(failure: final ApiFailure failure) when failure.code == 'COMMUNITY_POST_VERSION_CONFLICT':
      _showFailure(messenger, failure, onReload: posts.bump);
    case Err(:final failure):
      if (failure case ApiFailure(code: 'COMMUNITY_POST_NOT_FOUND')) posts.bump();
      _showFailure(messenger, failure);
  }
}

/// Hỏi lại rồi xoá. `true` khi bài đã xoá; nơi gọi báo "Đã xoá bài".
Future<bool> deleteMyCheckin(BuildContext context, CheckinPost post) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await showDialog<Result<void>>(
    context: context,
    builder: (_) => _DeleteDialog(postId: post.id),
  );
  if (result case Err(:final failure)) _showFailure(messenger, failure);
  return result is Ok<void>;
}

void _showSaved(ScaffoldMessengerState messenger) {
  if (!messenger.mounted) return;
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(messenger.context.l10n.checkinEditSaved)));
}

void _showFailure(ScaffoldMessengerState messenger, Failure failure, {VoidCallback? onReload}) {
  if (!messenger.mounted) return;
  final context = messenger.context;
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(communityFailureText(context, failure)),
        persist: false,
        action: onReload == null ? null : SnackBarAction(label: context.l10n.checkinReload, onPressed: onReload),
      ),
    );
}

/// Trả kết quả xoá; "Giữ lại" thì `null`. Đang xoá thì không đóng được.
class _DeleteDialog extends ConsumerStatefulWidget {
  const _DeleteDialog({required this.postId});

  final String postId;

  @override
  ConsumerState<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends ConsumerState<_DeleteDialog> {
  bool _isDeleting = false;

  Future<void> _delete() async {
    setState(() => _isDeleting = true);
    final posts = ref.read(sharedPostRevisionProvider.notifier);
    final result = await ref.read(checkinRepositoryProvider).deletePost(widget.postId);
    if (result is Ok<void>) posts.bump();
    if (mounted) Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_isDeleting,
      child: AlertDialog(
        title: Text(l10n.checkinDeleteTitle, style: AppTypography.titleMd),
        content: Text(l10n.checkinDeleteBody, style: AppTypography.bodySm),
        actionsPadding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
        actions: [
          AppButton(
            label: l10n.checkinDeleteKeep,
            variant: AppButtonVariant.text,
            onPressed: _isDeleting ? null : () => Navigator.pop(context),
          ),
          AppButton(
            label: l10n.checkinDelete,
            variant: AppButtonVariant.destructive,
            busy: _isDeleting,
            onPressed: _delete,
          ),
        ],
      ),
    );
  }
}
