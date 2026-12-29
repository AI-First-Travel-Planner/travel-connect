import 'dart:math' as math;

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
import '../../../core/shared/community/presentation/comment_thread.dart';
import '../../../core/shared/community/presentation/community_sheets.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/comments_controller.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../state/post_controller.dart';

/// Chiều cao phần trên ô viết của tấm bình luận so với màn.
const double _commentsHeightFactor = 0.62;

/// Mở một tấm có khung [PostSheetFrame]. Không dùng `showAppSheet`: nó đọc bàn phím theo context nơi gọi.
Future<T?> showPostSheet<T>(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppOverlay.transparent,
      elevation: 0,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        // Đã chừa chỗ cho bàn phím ở đây, bên trong không chừa thêm.
        child: MediaQuery.removeViewInsets(context: sheetContext, removeBottom: true, child: Builder(builder: builder)),
      ),
    );

/// Tấm có `ScaffoldMessenger` riêng, nếu không snackbar nằm ở màn dưới, sau lớp mờ, không bấm được.
/// [footer] dính đáy và snackbar hiện phía trên nó.
class PostSheetFrame extends StatelessWidget {
  const PostSheetFrame({super.key, required this.builder, this.footer});

  final Widget Function(BuildContext context, double maxHeight) builder;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: AppOverlay.transparent,
          resizeToAvoidBottomInset: false,
          bottomNavigationBar: footer,
          body: LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                // Khung phủ cả màn nên tự đóng khi chạm ra ngoài.
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
                    clipBehavior: Clip.antiAlias,
                    child: builder(context, constraints.maxHeight),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Hàng tiêu đề của tấm chọn: tên, dòng phụ, nút đóng.
class PostSheetHeader extends StatelessWidget {
  const PostSheetHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s3, AppSpace.s2, AppSpace.s1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                  if (subtitle != null)
                    Text(subtitle!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            AppIconButton(icon: AppIcons.x, label: context.l10n.postClose, onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      );
}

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
  final messenger = ScaffoldMessenger.of(context);
  final outer = context.findRootAncestorStateOfType<ScaffoldMessengerState>() ?? messenger;
  final route = ModalRoute.of(context);
  final reason = await showReportPostSheet(context, post.author.displayName);
  if (reason == null) return;
  final failure = await interactions.report(ReportTarget.post, post.id, reason);
  if (failure != null) {
    // Màn, tấm này có messenger riêng và đóng thì mất theo, nên báo ở messenger ngoài cùng.
    return showCommunityFailure(route?.isCurrent ?? false ? messenger : outer, failure);
  }
  if (!context.mounted) return;
  showCommunitySnack(context, context.l10n.communityReportSent);
}

/// Tấm "Gửi cho ai?" (RD-09f).
Future<void> showSendSheet(BuildContext context, String postId) async {
  final messenger = ScaffoldMessenger.of(context);
  final sent = await showPostSheet<String>(context, builder: (_) => _SendSheet(postId: postId, caller: messenger));
  if (sent != null && context.mounted) showCommunitySnack(context, sent);
}

class _SendSheet extends ConsumerStatefulWidget {
  const _SendSheet({required this.postId, required this.caller});

  final String postId;

  /// Messenger của màn mở tấm, dùng khi tấm đã đóng trước lúc gửi xong.
  final ScaffoldMessengerState caller;

  @override
  ConsumerState<_SendSheet> createState() => _SendSheetState();
}

class _SendSheetState extends ConsumerState<_SendSheet> {
  final _selected = <String>{};
  bool _sending = false;

  /// [context] nằm dưới messenger của tấm.
  Future<void> _send(BuildContext context, List<SendTarget> targets) async {
    final l10n = context.l10n;
    final route = ModalRoute.of(context);
    final caller = widget.caller;
    final picked = [for (final t in targets) if (_selected.contains(t.id)) t];
    final sent = picked.length == 1 ? l10n.postSentOne(picked.single.name) : l10n.postSentMany(picked.length);
    setState(() => _sending = true);
    final failure = await ref.read(postActionsProvider).send(widget.postId, [for (final t in picked) t.id]);
    // Tấm đã đóng thì không pop nữa (sẽ đóng nhầm màn dưới), báo ở màn đó.
    if (!context.mounted || !(route?.isCurrent ?? false)) {
      if (!caller.mounted) return;
      final text = failure == null ? sent : communityFailureText(caller.context, failure);
      caller.showSnackBar(SnackBar(content: Text(text)));
      return;
    }
    setState(() => _sending = false);
    if (failure != null) {
      showCommunitySnack(context, communityFailureText(context, failure));
      return;
    }
    Navigator.of(context).pop(sent);
  }

  @override
  Widget build(BuildContext context) {
    final targets = ref.watch(sendTargetsProvider);
    return PostSheetFrame(
      footer: Material(color: AppColors.surface, child: Builder(builder: (context) => _actions(context, targets.value))),
      builder: (context, maxHeight) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PostSheetHeader(title: context.l10n.postSendTitle),
            Flexible(
              child: targets.when(
                skipLoadingOnReload: true,
                loading: () => const StateView.loading(),
                error: (error, _) => postSheetFailure(context, error, () => ref.invalidate(sendTargetsProvider)),
                data: (list) => list.isEmpty
                    ? StateView.empty(message: context.l10n.postSendEmpty)
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: list.length,
                        itemBuilder: (context, i) => _row(context, list[i]),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, SendTarget target) {
    final checked = _selected.contains(target.id);
    final members = target.memberCount;
    return MergeSemantics(
      child: Semantics(
        checked: checked,
        child: InkWell(
          onTap: () => setState(() => checked ? _selected.remove(target.id) : _selected.add(target.id)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1, vertical: AppSpace.s2),
            child: Row(
              children: [
                CommunityAvatar(name: target.name, photo: target.photo, size: AppSize.touchMin),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(target.name, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                      Text(
                        members == null ? context.l10n.postSendFriend : context.l10n.postSendGroup(members),
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: checked ? AppColors.primary : null,
                    border: Border.all(color: checked ? AppColors.primary : AppColors.border, width: 2),
                  ),
                  child: checked ? Icon(AppIcons.check, size: 16, color: AppColors.onPrimary) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context, List<SendTarget>? targets) {
    final l10n = context.l10n;
    final count = _selected.length;
    void unsupported() => showCommunitySnack(context, l10n.communityUnsupported);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s4),
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.postCopyLink,
                icon: AppIcons.copy,
                variant: AppButtonVariant.tonal,
                block: true,
                onPressed: unsupported,
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            Expanded(
              child: AppButton(
                label: switch (count) {
                  0 => l10n.postSendOther,
                  1 => l10n.postSend,
                  _ => l10n.postSendMany(count),
                },
                icon: count == 0 ? AppIcons.shareNetwork : AppIcons.paperPlaneTilt,
                block: true,
                busy: _sending,
                onPressed: count == 0 ? unsupported : (targets == null ? null : () => _send(context, targets)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
