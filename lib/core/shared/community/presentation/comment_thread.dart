import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_icons.dart';
import '../../../design_system/tokens/app_overlay.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../di/account_display_name.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../l10n/l10n_context.dart';
import '../../../result/failure.dart';
import '../../../widgets/app_widgets.dart';
import '../../../widgets/state_view.dart';
import '../domain/community_models.dart';
import '../state/comments_controller.dart';
import '../state/community_interactions.dart';
import 'community_sheets.dart';
import 'community_widgets.dart';

const double _avatarSize = 40;
const double _replyAvatarSize = 32;

/// Snackbar có Hoàn tác trên [messenger] lấy từ trước, dùng khi màn gọi có thể đã đóng; tự đóng khi hết giờ.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showUndoSnack(
  ScaffoldMessengerState messenger, {
  required String text,
  required String undoLabel,
  required VoidCallback onUndo,
}) {
  messenger.removeCurrentSnackBar();
  return messenger.showSnackBar(SnackBar(
    content: Text(text),
    persist: false,
    action: SnackBarAction(label: undoLabel, onPressed: onUndo),
  ));
}

/// Ngày kiểu "10 thg 12".
String communityDateLabel(AppLocalizations l10n, DateTime time) {
  final local = time.toLocal();
  return l10n.commentDate(local.day, local.month);
}

String _commentTimeLabel(AppLocalizations l10n, DateTime time) {
  final local = time.toLocal();
  final now = DateTime.now();
  if (now.difference(local).abs() < const Duration(minutes: 1)) return l10n.commentJustNow;
  final date = communityDateLabel(l10n, local);
  if (!DateUtils.isSameDay(local, now)) return date;
  String two(int n) => n.toString().padLeft(2, '0');
  return l10n.commentDateTime('${two(local.hour)}:${two(local.minute)}', date);
}

void _showPlain(ScaffoldMessengerState messenger, String text) {
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

void _showFailure(ScaffoldMessengerState messenger, Failure? failure) {
  if (failure == null || !messenger.mounted) return;
  _showPlain(messenger, communityFailureText(messenger.context, failure));
}

/// Danh sách bình luận của một bài, không tự cuộn: đặt trong tấm RD-09, bài đầy đủ hoặc RD-10.
class CommentThread extends ConsumerWidget {
  const CommentThread({super.key, required this.post, required this.composerFocus});

  final FeedPost post;

  /// Bấm "Trả lời" thì đưa con trỏ vào ô viết đang dùng focus này.
  final FocusNode composerFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = commentsProvider(post.id);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final error = state.list.error;
    if (error != null) {
      return error is UnsupportedFailure
          ? StateView.empty(message: context.l10n.communityUnsupported)
          : StateView.failure(error, onRetry: controller.reload);
    }
    if (!state.list.hasValue) return const StateView.loading();
    final threads = state.threads;
    if (threads.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpace.s2),
        child: Text(context.l10n.commentEmptyLine, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
      );
    }

    Widget row(PostComment comment, {required bool isReply}) {
      // Chủ bài xoá được mọi câu, nên trên bài mình phải xem người viết mới biết câu nào của mình.
      final isMine = post.isMine ? comment.author.accountId == post.author.accountId : comment.canDelete;
      return _CommentRow(
        key: ValueKey('comment-${comment.id}'),
        comment: comment,
        isReply: isReply,
        isMine: isMine,
        justAdded: comment.id == state.addedId,
        onReply: () {
          controller.replyTo(comment, isMine: isMine);
          composerFocus.requestFocus();
        },
        onDelete: comment.canDelete ? () => _delete(context, controller, comment) : null,
        onReport: isMine ? null : () => _report(context, ref, controller, comment),
        onLike: () async {
          final messenger = ScaffoldMessenger.of(context);
          _showFailure(messenger, await controller.toggleLike(comment));
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final root in threads) ...[
          row(root, isReply: false),
          for (final reply in root.replies) row(reply, isReply: true),
        ],
      ],
    );
  }

  void _delete(BuildContext context, CommentsController controller, PostComment comment) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    // Tấm đóng thì báo lỗi ở messenger ngoài cùng, cái còn sống.
    final rootMessenger = context.findRootAncestorStateOfType<ScaffoldMessengerState>() ?? messenger;
    var undoOpen = true;
    controller.remove(comment.id, onClosed: (result) {
      scheduleMicrotask(() async {
        if (undoOpen && messenger.mounted) messenger.hideCurrentSnackBar();
        _showFailure(rootMessenger, await result);
      });
    });
    showUndoSnack(
      messenger,
      text: l10n.commentDeleted,
      undoLabel: l10n.communityUndo,
      onUndo: () => controller.restore(comment.id),
    ).closed.then((reason) async {
      undoOpen = false;
      if (reason == SnackBarClosedReason.action) return;
      _showFailure(messenger, await controller.commitRemove(comment.id));
    });
  }

  Future<void> _report(BuildContext context, WidgetRef ref, CommentsController controller, PostComment comment) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final rootMessenger = rootMessengerOf(context);
    final sameSession = ref.read(communityInteractionsProvider.notifier).sessionGuard();
    final reason = await showReportSheet(context, title: l10n.commentReportTitle, subtitle: l10n.commentReportBody);
    if (reason == null) return;
    final failure = await controller.report(comment.id, reason);
    if (failure != null) return showCommunityFailure(rootMessenger, failure);
    if (sameSession()) _showPlain(messenger, l10n.communityReportSent);
  }
}

class _CommentRow extends StatefulWidget {
  const _CommentRow({
    super.key,
    required this.comment,
    required this.isReply,
    required this.isMine,
    required this.justAdded,
    required this.onReply,
    required this.onDelete,
    required this.onReport,
    required this.onLike,
  });

  final PostComment comment;
  final bool isReply;
  final bool isMine;
  final bool justAdded;
  final VoidCallback onReply;
  final VoidCallback? onDelete;
  final VoidCallback? onReport;
  final VoidCallback onLike;

  @override
  State<_CommentRow> createState() => _CommentRowState();
}

class _CommentRowState extends State<_CommentRow> {
  @override
  void initState() {
    super.initState();
    if (!widget.justAdded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final comment = widget.comment;
    final size = widget.isReply ? _replyAvatarSize : _avatarSize;
    return Padding(
      padding: EdgeInsets.only(top: AppSpace.s3, left: widget.isReply ? _avatarSize + AppSpace.s3 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommunityAvatar(name: comment.author.displayName, photo: comment.author.avatar, size: size),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpace.s2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(comment.author.displayName,
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                    Text(_commentTimeLabel(l10n, comment.createdAt),
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
                Text(comment.content, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                Wrap(
                  children: [
                    _TextAction(label: l10n.commentReply, onTap: widget.onReply),
                    if (widget.onDelete != null) _TextAction(label: l10n.commentDelete, onTap: widget.onDelete!),
                    if (widget.onReport != null) _TextAction(label: l10n.communityReport, onTap: widget.onReport!),
                  ],
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            toggled: comment.isLiked,
            label: l10n.commentLikeLabel(comment.author.displayName),
            child: InkWell(
              onTap: widget.onLike,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: AppSpace.s1),
                    Icon(
                      comment.isLiked ? AppIcons.heartFill : AppIcons.heart,
                      size: 20,
                      color: comment.isLiked ? AppColors.error : AppColors.textSecondary,
                    ),
                    if (comment.likeCount > 0)
                      Text('${comment.likeCount}',
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Nút chữ dưới bình luận: vùng chạm 48dp, chữ đặt sát lời.
class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpace.s3),
              child: Align(
                alignment: const Alignment(-1, -0.5),
                widthFactor: 1,
                heightFactor: 1,
                child: Text(label,
                    style: AppTypography.label.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ),
      );
}

/// Ô viết dính đáy, cùng [post] với [CommentThread] thì chung trạng thái đang trả lời.
class CommentComposer extends ConsumerStatefulWidget {
  const CommentComposer({super.key, required this.post, required this.focusNode});

  final FeedPost post;
  final FocusNode focusNode;

  @override
  ConsumerState<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends ConsumerState<CommentComposer> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final sent = _text.text.trim();
    final provider = commentsProvider(widget.post.id);
    // Phím gửi của bàn phím không bị khoá như nút: đang gửi mà đi tiếp sẽ tưởng là đã xong và xoá ô.
    if (sent.isEmpty || ref.read(provider).isSending) return;
    final failure = await ref.read(provider.notifier).send(sent);
    if (!mounted) return;
    if (failure != null) {
      showCommunitySnack(context, communityFailureText(context, failure));
    } else if (_text.text.trim() == sent) {
      // Đang gửi mà viết tiếp thì giữ phần viết thêm.
      _text.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = commentsProvider(widget.post.id);
    final (replyingTo, isSending) = ref.watch(provider.select((s) => (s.replyingTo, s.isSending)));
    final name = ref.watch(accountDisplayNameProvider);
    final photo = ref.watch(accountAvatarProvider);
    OutlineInputBorder border(BorderSide side) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: side);

    return Material(
      color: AppColors.surface,
      shape: Border(top: BorderSide(color: AppColors.surfaceVariant)),
      child: SafeArea(
        top: false,
        child: Padding(
          // `Scaffold` không đẩy `bottomNavigationBar` lên khỏi bàn phím nên ô tự chừa chỗ.
          // Đặt trong body đã co theo bàn phím thì inset bằng 0, không bị chừa hai lần.
          padding: EdgeInsets.fromLTRB(
              AppSpace.s4, AppSpace.s2, AppSpace.s2, AppSpace.s2 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (replyingTo != null)
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          replyingTo.isMine ? l10n.commentReplyingToMine : l10n.commentReplyingTo(replyingTo.authorName),
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                    AppIconButton(
                      icon: AppIcons.x,
                      label: l10n.commentStopReply,
                      onPressed: ref.read(provider.notifier).cancelReply,
                    ),
                  ],
                ),
              Row(
                children: [
                  if (name != null || photo != null)
                    CommunityAvatar(name: name ?? '', photo: photo)
                  else
                    ExcludeSemantics(
                      child: CircleAvatar(
                        radius: _avatarSize / 2,
                        backgroundColor: AppColors.surfaceVariant,
                        child: Icon(AppIcons.navMe, color: AppColors.primary),
                      ),
                    ),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(
                    child: TextField(
                      controller: _text,
                      focusNode: widget.focusNode,
                      maxLength: commentMaxLength,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: l10n.commentHint,
                        hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                        counterText: '',
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.surfaceVariant,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
                        enabledBorder: border(const BorderSide(color: AppOverlay.transparent)),
                        focusedBorder: border(BorderSide(color: AppColors.primary, width: 2)),
                      ),
                    ),
                  ),
                  ValueListenableBuilder(
                    valueListenable: _text,
                    builder: (context, value, _) => IconButton(
                      tooltip: l10n.commentSend,
                      color: AppColors.primary,
                      disabledColor: AppColors.primary.withValues(alpha: 0.4),
                      constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                      onPressed: value.text.trim().isEmpty || isSending ? null : _send,
                      icon: const Icon(AppIcons.paperPlaneTilt),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
