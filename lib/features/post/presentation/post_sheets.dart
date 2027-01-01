import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/comment_thread.dart';
import '../../../core/shared/community/presentation/community_sheets.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/presentation/post_sheet_frame.dart';
import '../../../core/shared/community/state/comments_controller.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';

export '../../../core/shared/community/presentation/post_sheet_frame.dart';

/// Chiều cao phần trên ô viết của tấm bình luận so với màn.
const double _commentsHeightFactor = 0.62;

/// Lỗi tải trong tấm; việc máy chủ chưa có thì nói rõ, không mời thử lại.
Widget postSheetFailure(BuildContext context, Object error, VoidCallback onRetry) => error is UnsupportedFailure
    ? StateView.empty(message: context.l10n.communityUnsupported)
    : StateView.failure(error, onRetry: onRetry);

/// Tấm bình luận trên bảng tin (RD-09).
Future<void> showCommentsSheet(BuildContext context, FeedPost post) =>
    showPostSheet<void>(context, builder: (_) => _CommentsSheet(post: post));

class _CommentsSheet extends ConsumerStatefulWidget {
  const _CommentsSheet({required this.post});

  final FeedPost post;

  @override
  ConsumerState<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<_CommentsSheet> {
  final _composerFocus = FocusNode();

  @override
  void dispose() {
    _composerFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PostSheetFrame(
        footer: CommentComposer(post: widget.post, focusNode: _composerFocus),
        builder: (context, maxHeight) => SizedBox(
          height: math.min(maxHeight, MediaQuery.sizeOf(context).height * _commentsHeightFactor),
          child: Column(
            children: [
              const _SheetHandle(),
              _CommentsHeader(post: widget.post),
              Divider(height: 1, color: AppColors.surfaceVariant),
              Expanded(child: _body(context)),
            ],
          ),
        ),
      );

  Widget _body(BuildContext context) {
    final post = widget.post;
    final isEmpty = ref.watch(commentsProvider(post.id).select((s) => s.list.hasValue && s.threads.isEmpty));
    if (isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ExcludeSemantics(child: AppMascot()),
              const SizedBox(height: AppSpace.s4),
              Text(
                context.l10n.commentEmptyTitle,
                textAlign: TextAlign.center,
                style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s1, AppSpace.s4, AppSpace.s4),
      child: CommentThread(post: post, composerFocus: _composerFocus),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) => Semantics(
        key: const ValueKey('sheet-handle'),
        button: true,
        label: context.l10n.postClose,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(),
          child: SizedBox(
            width: AppSize.touchMin * 2,
            height: AppSize.touchMin,
            child: Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(AppRadius.sm)),
              ),
            ),
          ),
        ),
      );
}

class _CommentsHeader extends ConsumerWidget {
  const _CommentsHeader({required this.post});

  final FeedPost post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final interactions = ref.watch(communityInteractionsProvider);
    final liked = interactions.isLiked(post);
    final count = interactions.commentCount(post);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
      child: Row(
        children: [
          Semantics(
            button: true,
            toggled: liked,
            label: l10n.postLikeLabel,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () async {
                final failure = await ref.read(communityInteractionsProvider.notifier).toggleLike(post);
                if (failure != null && context.mounted) {
                  showCommunitySnack(context, communityFailureText(context, failure));
                }
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(liked ? AppIcons.heartFill : AppIcons.heart,
                          color: liked ? AppColors.error : AppColors.textPrimary),
                      const SizedBox(width: AppSpace.s2),
                      Text('${interactions.likeCount(post)}',
                          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              count > 0 ? l10n.commentCountTitle(count) : l10n.postTitle,
              textAlign: TextAlign.center,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
            ),
          ),
          if (post.isMine)
            const SizedBox(width: AppSize.touchMin)
          else
            AppIconButton(
              icon: AppIcons.flag,
              label: l10n.postReportLabel,
              onPressed: () => reportPost(context, ref, post),
            ),
        ],
      ),
    );
  }
}

/// Hỏi lý do rồi gửi báo cáo bài; [context] phải nằm dưới `ScaffoldMessenger` đang hiển thị.
Future<void> reportPost(BuildContext context, WidgetRef ref, FeedPost post) async {
  final interactions = ref.read(communityInteractionsProvider.notifier);
  final messenger = rootMessengerOf(context);
  final reason = await showReportPostSheet(context, post.author.displayName);
  if (reason == null) return;
  final failure = await interactions.report(ReportTarget.post, post.id, reason);
  if (failure != null) return showCommunityFailure(messenger, failure);
  if (!context.mounted) return;
  showCommunitySnack(context, context.l10n.communityReportSent);
}
