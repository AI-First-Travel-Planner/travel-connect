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
import 'widgets/checkin_trip_sheet.dart';

/// Mở màn sửa bài check-in của mình, xong thì báo ở màn đang gọi (RD-50p, TASK-193).
Future<void> editMyCheckin(BuildContext context, CheckinPost post, {required bool canPostPublicly}) async {
  final root = rootMessengerOf(context);
  final result = await Navigator.of(context).push(
    MaterialPageRoute<Result<void>>(
      builder: (_) => CheckinEditFlow(post: post, canPostPublicly: canPostPublicly),
    ),
  );
  switch (result) {
    case Ok():
      _showSaved(root);
    case Err(:final failure):
      _showFailure(root, failure);
    case null:
      break;
  }
}

/// Chọn mức khác với mức máy chủ đang giữ thì lưu ngay.
Future<void> changeMyCheckinAudience(BuildContext context, CheckinPost post, {required bool canPostPublicly}) async {
  final root = rootMessengerOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final current = post.visibility ?? PostVisibility.private;
  final chosen = await showCheckinAudienceSheet(
    context,
    selected: current,
    canPostPublicly: canPostPublicly || current == PostVisibility.public,
    isInTrip: post.tripId != null,
  );
  if (chosen == null) return;

  final session = container.read(communitySessionProvider);
  final posts = container.read(sharedPostRevisionProvider.notifier);
  final feed = container.read(feedRepositoryProvider);
  var version = post.version;
  Result<void> result = const Ok(null);
  if (chosen == current) {
    // [post] có thể là bản cũ (vừa đổi mức mà danh sách chưa đọc lại): hỏi máy chủ, đừng để bài ở mức khác mà không báo.
    switch (await feed.fetchPost(post.id)) {
      case Ok(value: CheckinPost(:final visibility)) when visibility == chosen:
        return;
      case Ok(:final value):
        if (value is CheckinPost) version = value.version;
      case Err(:final failure):
        result = Err(failure);
    }
    if (!identical(session, container.read(communitySessionProvider))) return;
  }
  if (result is Ok<void>) {
    result = await container
        .read(checkinRepositoryProvider)
        .updatePost(post.id, CheckinEdit(version: version, visibility: chosen));
  }
  if (result case Err(failure: ApiFailure(code: 'COMMUNITY_POST_VERSION_CONFLICT'))) {
    // Lần chọn trước có thể đã tới máy chủ mà app không nhận được trả lời: bài đang ở đúng mức vừa chọn thì là đã lưu.
    if (await feed.fetchPost(post.id) case Ok(value: CheckinPost(version: final latest, :final visibility))
        when latest == version + 1 && visibility == chosen) {
      result = const Ok(null);
    }
  }
  if (!identical(session, container.read(communitySessionProvider))) return;
  _report(root, posts, result, (context) => context.l10n.checkinEditSaved);
}

/// Chọn chuyến rồi gắn bài vào (RD-09, TASK-237).
Future<void> attachMyCheckin(BuildContext context, CheckinPost post) async {
  final root = rootMessengerOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final trip = (await showCheckinTripSheet(context, costVnd: post.costVnd))?.trip;
  if (trip == null) return;
  await _changeTrip(
    root,
    container,
    (repository) => repository.attachTrip(post.id, trip.id),
    (context) => context.l10n.checkinTripAttached(trip.title ?? context.l10n.notDetermined),
  );
}

/// Hỏi lại rồi gỡ bài khỏi chuyến: khoản chi do bài tạo mất theo, kể cả khi đã sửa tay (CQ-E07).
Future<void> detachMyCheckin(BuildContext context, CheckinPost post) async {
  final root = rootMessengerOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final l10n = context.l10n;
  final isSure = await showAppDialog(
    context: context,
    title: l10n.checkinTripDetachTitle,
    message: l10n.checkinTripDetachBody,
    cancel: l10n.checkinDeleteKeep,
    confirm: l10n.checkinTripDetach,
    destructive: true,
  );
  if (isSure != true) return;
  await _changeTrip(
    root,
    container,
    (repository) => repository.detachTrip(post.id),
    (context) => context.l10n.checkinTripDetached,
  );
}

Future<void> _changeTrip(
  ScaffoldMessengerState root,
  ProviderContainer container,
  Future<Result<void>> Function(CheckinRepository repository) send,
  String Function(BuildContext context) done,
) async {
  final session = container.read(communitySessionProvider);
  final posts = container.read(sharedPostRevisionProvider.notifier);
  final result = await send(container.read(checkinRepositoryProvider));
  if (!identical(session, container.read(communitySessionProvider))) return;
  _report(root, posts, result, done);
}

/// Báo kết quả ghi, rồi cho các danh sách đang mở đọc lại khi bài đã đổi hoặc không còn.
void _report(
  ScaffoldMessengerState root,
  SharedPostRevision posts,
  Result<void> result,
  String Function(BuildContext context) done,
) {
  switch (result) {
    case Ok():
      posts.bump();
      _show(root, done);
    case Err(failure: final ApiFailure failure) when failure.code == 'COMMUNITY_POST_VERSION_CONFLICT':
      _showFailure(root, failure, onReload: posts.bump);
    case Err(:final failure):
      if (failure case ApiFailure(code: 'COMMUNITY_POST_NOT_FOUND')) posts.bump();
      _showFailure(root, failure);
  }
}

/// Hỏi lại rồi xoá. `true` khi bài đã xoá; nơi gọi báo "Đã xoá bài".
Future<bool> deleteMyCheckin(BuildContext context, CheckinPost post) async {
  final root = rootMessengerOf(context);
  final result = await showDialog<Result<void>>(
    context: context,
    builder: (_) => _DeleteDialog(postId: post.id, isInTrip: post.tripId != null),
  );
  if (result case Err(:final failure)) _showFailure(root, failure);
  return result is Ok<void>;
}

void _showSaved(ScaffoldMessengerState root) => _show(root, (context) => context.l10n.checkinEditSaved);

void _showFailure(ScaffoldMessengerState root, Failure failure, {VoidCallback? onReload}) =>
    _show(root, (context) => communityFailureText(context, failure), onReload: onReload);

/// Báo ở màn đang xem: trong lúc chờ máy chủ, màn gọi có thể đã đóng hoặc bị che. [root] lấy từ [rootMessengerOf].
void _show(ScaffoldMessengerState root, String Function(BuildContext context) text, {VoidCallback? onReload}) {
  if (!root.mounted) return;
  final context = root.context;
  visibleMessengerOf(root)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text(context)),
        persist: false,
        action: onReload == null ? null : SnackBarAction(label: context.l10n.checkinReload, onPressed: onReload),
      ),
    );
}

/// Trả kết quả xoá; "Giữ lại" thì `null`. Đang xoá thì không đóng được.
class _DeleteDialog extends ConsumerStatefulWidget {
  const _DeleteDialog({required this.postId, required this.isInTrip});

  final String postId;
  final bool isInTrip;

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
        content: Text(
          widget.isInTrip ? l10n.checkinDeleteTripBody : l10n.checkinDeleteBody,
          style: AppTypography.bodySm,
        ),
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
