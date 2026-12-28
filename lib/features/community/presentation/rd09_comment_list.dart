import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../data/rd09_data.dart';
import 'rd09_style.dart';

class Rd09CommentList extends StatelessWidget {
  const Rd09CommentList({
    super.key,
    required this.comments,
    required this.onReply,
    required this.onDelete,
    required this.onReport,
    required this.onLike,
    required this.onAuthor,
  });

  final List<Rd09Comment> comments;
  final ValueChanged<Rd09Comment> onReply;
  final ValueChanged<Rd09Comment> onDelete;
  final ValueChanged<Rd09Comment> onReport;
  final ValueChanged<Rd09Comment> onLike;
  final ValueChanged<String> onAuthor;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final c in comments)
            _CommentItem(
              comment: c,
              onReply: onReply,
              onDelete: onDelete,
              onReport: onReport,
              onLike: onLike,
              onAuthor: onAuthor,
            ),
        ],
      );
}

class _CommentItem extends StatelessWidget {
  const _CommentItem({
    required this.comment,
    required this.onReply,
    required this.onDelete,
    required this.onReport,
    required this.onLike,
    required this.onAuthor,
  });

  final Rd09Comment comment;
  final ValueChanged<Rd09Comment> onReply;
  final ValueChanged<Rd09Comment> onDelete;
  final ValueChanged<Rd09Comment> onReport;
  final ValueChanged<Rd09Comment> onLike;
  final ValueChanged<String> onAuthor;

  @override
  Widget build(BuildContext context) {
    final isReply = comment.replyTo != null;
    final liked = Rd09Data.liked.contains(comment.key);
    final count = comment.likes + (liked ? 1 : 0);
    final canDelete = comment.mine;
    return Padding(
      padding: EdgeInsets.only(top: AppSpace.s4, left: isReply ? AppSpace.s5 + 32 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: comment.author.name,
            onTap: () => onAuthor(comment.author.name),
            child: GestureDetector(
              onTap: () => onAuthor(comment.author.name),
              behavior: HitTestBehavior.opaque,
              child: Rd09Style.avatar(comment.author, size: isReply ? 32 : 44, isMe: comment.mine),
            ),
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  button: true,
                  label: comment.author.name,
                  onTap: () => onAuthor(comment.author.name),
                  child: GestureDetector(
                    onTap: () => onAuthor(comment.author.name),
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      comment.author.name,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  comment.text,
                  style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                ),
                Row(
                  children: [
                    _TextAction(
                      label: L10n.rd09Reply,
                      onTap: () => onReply(comment),
                    ),
                    if (canDelete)
                      _TextAction(
                        label: L10n.rd09Delete,
                        onTap: () => onDelete(comment),
                      )
                    else
                      _TextAction(
                        label: L10n.rd09Report,
                        onTap: () => onReport(comment),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s1),
          Semantics(
            button: true,
            selected: liked,
            label: L10n.rd09LikeComment(comment.author.name),
            child: Material(
              color: AppOverlay.transparent,
              child: InkWell(
                onTap: () => onLike(comment),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: SizedBox(
                  width: AppSize.touchMin,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          liked ? Icons.favorite : Icons.favorite_border,
                          size: 20,
                          color: liked ? AppColors.error : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          count > 0 ? '$count' : '',
                          style: AppTypography.captionSm.copyWith(
                            color: liked ? AppColors.error : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin),
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpace.s3),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class Rd09CommentComposer extends StatefulWidget {
  const Rd09CommentComposer({
    super.key,
    required this.postId,
    required this.onChanged,
    required this.focusNode,
  });

  final String postId;
  final VoidCallback onChanged;
  final FocusNode focusNode;

  @override
  State<Rd09CommentComposer> createState() => _Rd09CommentComposerState();
}

class _Rd09CommentComposerState extends State<Rd09CommentComposer> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: Rd09Data.draftOf(widget.postId).text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final draft = Rd09Data.draftOf(widget.postId);
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final id = '${widget.postId}.m${DateTime.now().microsecondsSinceEpoch}';
    final list = Rd09Data.added.putIfAbsent(widget.postId, () => []);
    list.add(Rd09Comment(
      key: id,
      author: Rd09Data.me,
      at: L10n.rd09JustNow,
      text: text,
      replyTo: draft.replyTo,
      mine: true,
    ));
    Rd09Data.setDraft(widget.postId, text: '', replyTo: null, replyName: null);
    _controller.clear();
    widget.onChanged();
  }

  void _cancelReply() {
    final draft = Rd09Data.draftOf(widget.postId);
    Rd09Data.setDraft(widget.postId, text: _controller.text, replyTo: null, replyName: null);
    if (draft.replyName != null) {
      setState(() {});
      widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = Rd09Data.draftOf(widget.postId);
    final canSend = _controller.text.trim().isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppShadows.sheet,
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (draft.replyName != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s2, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      L10n.rd09ReplyingTo(draft.replyName!),
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: _cancelReply,
                    tooltip: L10n.rd09CancelReply,
                    icon: Icon(Icons.close, size: 20, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s2, AppSpace.s3),
            child: Row(
              children: [
                Rd09Style.avatar(Rd09Data.me, isMe: true),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Container(
                    height: AppSize.touchMin,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      controller: _controller,
                      focusNode: widget.focusNode,
                      onChanged: (_) {
                        Rd09Data.setDraft(
                          widget.postId,
                          text: _controller.text,
                          replyTo: draft.replyTo,
                          replyName: draft.replyName,
                        );
                        setState(() {});
                      },
                      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: L10n.rd09WriteComment,
                        hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: canSend ? _send : null,
                  tooltip: L10n.rd09Send,
                  icon: Icon(
                    Icons.send,
                    color: canSend ? AppColors.primary : AppColors.textMuted.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
