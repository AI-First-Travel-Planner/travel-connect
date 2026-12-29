import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_mascot.dart';
import '../data/rd08_data.dart';
import '../data/rd09_data.dart';
import 'rd09_sheets.dart' show Rd09AddTripSheet, Rd09SendSheet;

import 'rd08_profile_screen.dart';
import 'rd09_comment_list.dart';
import 'rd09_post_screen.dart';
import 'rd09_style.dart';
import 'rd50/rd50_flow.dart';

class Rd09CommentsSheet extends StatefulWidget {
  const Rd09CommentsSheet({
    super.key,
    required this.postId,
    required this.onChanged,
    required this.onReport,
  });

  final String postId;
  final VoidCallback onChanged;
  final ValueChanged<Rd09Comment> onReport;

  @override
  State<Rd09CommentsSheet> createState() => _Rd09CommentsSheetState();
}

class _Rd09CommentsSheetState extends State<Rd09CommentsSheet> {
  final _focusNode = FocusNode();
  late final TextEditingController _controller;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: Rd09Data.draftOf(widget.postId).text);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {});
    widget.onChanged();
  }

  void _reply(Rd09Comment c) {
    final target = c.mine ? L10n.rd09YourComment : c.author.name;
    Rd09Data.setDraft(
      widget.postId,
      text: _controller.text,
      replyTo: c.replyTo ?? c.key,
      replyName: target,
    );
    setState(() {});
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    Rd09Data.setDraft(widget.postId, text: _controller.text, replyTo: null, replyName: null);
    setState(() {});
    _focusNode.requestFocus();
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
    _refresh();
    _focusNode.requestFocus();
  }

  void _delete(Rd09Comment c) {
    final draft = Rd09Data.draftOf(widget.postId);
    Rd09Data.cut.add(c.key);
    Rd09Flow.hideRepliesOf(c.key);
    if (draft.replyTo == c.key) {
      Rd09Data.setDraft(widget.postId, text: _controller.text, replyTo: null, replyName: null);
    }
    _refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(L10n.rd09DeletedToast)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = Rd09Data.postOf(widget.postId)!;
    final comments = Rd09Data.commentsOf(widget.postId);
    final draft = Rd09Data.draftOf(widget.postId);
    final liked = Rd09Data.postLiked.contains(post.id);
    final canSend = _controller.text.trim().isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        boxShadow: AppShadows.sheet,
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 36, height: 4, margin: const EdgeInsets.only(top: AppSpace.s2), decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.pill))), Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s2, 0),
              child: Row(
                children: [
                  Rd09Style.actionButton(
                    icon: liked ? Icons.favorite : Icons.favorite_border,
                    label: L10n.rd09LikePost,
                    semanticLabel: L10n.rd09LikePost,
                    onPressed: () {
                      if (!Rd09Data.postLiked.remove(post.id)) Rd09Data.postLiked.add(post.id);
                      _refresh();
                    },
                    selected: liked,
                    count: '${post.likes + (liked ? 1 : 0)}',
                  ),
                  Expanded(
                    child: Text(
                      L10n.rd09CommentCount(comments.length),
                      textAlign: TextAlign.center,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Rd09Flow.openReportPost(context: context, post: post, onChanged: widget.onChanged),
                    tooltip: L10n.rd09ReportPost,
                    icon: Icon(Icons.flag_outlined, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.surfaceVariant),
            Flexible(
              child: comments.isEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpace.s5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/mascot/la_ca_hi.png',
                            width: 132,
                            height: 132,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const AppMascot(size: 112),
                          ),
                          const SizedBox(height: AppSpace.s3),
                          Text(
                            L10n.rd09NoComments,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s2, AppSpace.s4),
                      child: Rd09CommentList(
                        comments: comments,
                        onAuthor: (name) {
                          if (name == Rd09Data.me.name) return;
                          final navigator = Navigator.of(context);
                          navigator.pop();
                          Rd08Flow.open(context: navigator.context, name: name, onChanged: widget.onChanged);
                        },
                        onReply: _reply,
                        onDelete: _delete,
                        onReport: widget.onReport,
                        onLike: (c) {
                          if (!Rd09Data.liked.remove(c.key)) Rd09Data.liked.add(c.key);
                          _refresh();
                        },
                      ),
                    ),
            ),
            if (draft.replyName != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s2, 0),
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
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s2, AppSpace.s3),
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
                        focusNode: _focusNode,
                        onChanged: (_) {
                          final d = Rd09Data.draftOf(widget.postId);
                          Rd09Data.setDraft(widget.postId, text: _controller.text, replyTo: d.replyTo, replyName: d.replyName);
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
        ),
      ),
    );
  }
}

abstract final class Rd09Flow {
  static void hideRepliesOf(String key) {
    for (final list in Rd09Data.added.values) {
      for (final c in list) {
        if (c.replyTo == key) {
          Rd09Data.cut.add(c.key);
          hideRepliesOf(c.key);
        }
      }
    }
  }

  static Future<void> openComments({
    required BuildContext context,
    required String postId,
    required VoidCallback onChanged,
  }) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: AppColors.surface,
        builder: (sheetCtx) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetCtx).bottom),
          child: Rd09CommentsSheet(
            postId: postId,
            onChanged: onChanged,
            onReport: (c) => openReport(sheetCtx: sheetCtx, context: sheetCtx, comment: c, onChanged: onChanged),
          ),
        ),
      );

  static Future<void> openReport({
    BuildContext? sheetCtx,
    required BuildContext context,
    required Rd09Comment comment,
    required VoidCallback onChanged,
  }) async {
    final ok = await showDialog<bool>(
      context: sheetCtx ?? context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(L10n.rd09ReportTitle, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Text(L10n.rd09ReportBody, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
        actionsPadding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
        actions: [
          AppButton(label: L10n.cancel, variant: AppButtonVariant.text, onPressed: () => Navigator.pop(ctx, false)),
          AppButton(label: L10n.rd09Report, variant: AppButtonVariant.destructive, onPressed: () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    if (ok == true && sheetCtx != null && sheetCtx.mounted) {
      final nav = Navigator.of(sheetCtx);
      Rd09Data.cut.add(comment.key);
      hideRepliesOf(comment.key);
      nav.pop();
      onChanged();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd09ReportedToast)));
      }
    } else if (ok == true) {
      Rd09Data.cut.add(comment.key);
      hideRepliesOf(comment.key);
      onChanged();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd09ReportedToast)));
      }
    }
  }

  static Future<void> openReportPost({
    required BuildContext context,
    required Rd09Post post,
    required VoidCallback onChanged,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(L10n.rd09ReportPostTitle, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Text(L10n.rd09ReportPostBody(post.author.name), style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
        actionsPadding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
        actions: [
          AppButton(label: L10n.cancel, variant: AppButtonVariant.text, onPressed: () => Navigator.pop(ctx, false)),
          AppButton(label: L10n.rd09Report, variant: AppButtonVariant.destructive, onPressed: () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.of(context).pop();
      Rd09Data.hidden.add(post.id);
      onChanged();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd09ReportedToast)));
    }
  }

  static Future<void> openPost({
    required BuildContext context,
    required String postId,
    required VoidCallback onChanged,
  }) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Rd09PostScreen(postId: postId, onChanged: onChanged),
      ));

  static Future<void> openPostMenu({
    required BuildContext context,
    required Rd09Post post,
    required VoidCallback onChanged,
  }) async {
    if (post.isMine) {
      await _openOwnMenu(context: context, post: post, onChanged: onChanged);
      return;
    }
    await _openOthersMenu(context: context, post: post, onChanged: onChanged);
  }

  static Future<void> _openOthersMenu({
    required BuildContext context,
    required Rd09Post post,
    required VoidCallback onChanged,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
          boxShadow: AppShadows.sheet,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s2),
                child: Text(
                  L10n.rd09Options,
                  style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                ),
              ),
              _menuRow(
                icon: Icons.visibility_off_outlined,
                label: L10n.rd09HidePost,
                onTap: () {
                  Rd09Data.hidden.add(post.id);
                  Navigator.pop(ctx);
                  onChanged();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(L10n.rd60HidePostToast),
                        action: SnackBarAction(
                          label: L10n.rd50Undo,
                          onPressed: () {
                            Rd09Data.hidden.remove(post.id);
                            onChanged();
                          },
                        ),
                      ),
                    );
                  }
                },
              ),
              _menuRow(
                icon: Rd08Data.isMuted(post.author.name) ? Icons.visibility_outlined : Icons.person_remove_outlined,
                label: Rd08Data.isMuted(post.author.name)
                    ? L10n.rd08ShowPosts(post.author.name)
                    : L10n.rd09HideAuthor(post.author.name),
                onTap: () {
                  final muted = !Rd08Data.isMuted(post.author.name);
                  Rd08Data.setMuted(post.author.name, muted: muted);
                  Navigator.pop(ctx);
                  onChanged();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(L10n.rd60HideAuthorToast(post.author.name)),
                        action: SnackBarAction(
                          label: L10n.rd50Undo,
                          onPressed: () {
                            Rd08Data.setMuted(post.author.name, muted: !muted);
                            onChanged();
                          },
                        ),
                      ),
                    );
                  }
                },
              ),
              _menuRow(
                icon: Icons.flag_outlined,
                label: L10n.rd09Report,
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd09ReportedToast)));
                },
              ),
              const SizedBox(height: AppSpace.s2),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _openOwnMenu({
    required BuildContext context,
    required Rd09Post post,
    required VoidCallback onChanged,
  }) async {
    final choice = await showGeneralDialog<int>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: AppOverlay.bar,
      transitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (ctx, _, _) => SafeArea(
        child: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 56, right: AppSpace.s3),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (id, icon, label) in [
                    (0, Icons.edit_outlined, L10n.rd50EditPost),
                    (1, Icons.visibility_outlined, L10n.rd50SeeLabel),
                    (2, Icons.delete_outline, L10n.rd50DeletePost),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.s2),
                      child: Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: id == 2 ? AppColors.error : AppColors.textPrimary,
                            minimumSize: const Size(48, 48),
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                          ),
                          icon: Icon(icon), label: Text(label),
                          onPressed: () => Navigator.of(ctx).pop(id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 0) {
      await Rd50Flow.openFromPost(context, post: post, trips: AppScope.read(context).trips, onChanged: onChanged);
    } else if (choice == 1) {
      await _openPrivacy(context: context, post: post, onChanged: onChanged);
    } else {
      Rd50Flow.deletePost(context: context, post: post, onChanged: onChanged);
    }
  }

  static Future<void> _openPrivacy({
    required BuildContext context,
    required Rd09Post post,
    required VoidCallback onChanged,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
          boxShadow: AppShadows.sheet,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s2),
                child: Text(
                  L10n.rd50SeeTitle,
                  style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                ),
              ),
              ..._privacyOptions.map((option) {
                return _menuRow(
                  icon: option.$3,
                  label: option.$2,
                  onTap: () {
                    final updated = post.copyWith(privacy: option.$1);
                    final index = Rd09Data.posts.indexWhere((p) => p.id == post.id);
                    if (index >= 0) Rd09Data.posts[index] = updated;
                    updated.checkinDraft?.see = option.$1;
                    Navigator.pop(ctx);
                    onChanged();
                  },
                );
              }),
              const SizedBox(height: AppSpace.s2),
            ],
          ),
        ),
      ),
    );
  }

  static const List<(String, String, IconData)> _privacyOptions = [
    ('all', 'Công khai', Icons.public),
    ('fr', 'Bạn bè', Icons.people_outline),
    ('me', 'Chỉ mình tôi', Icons.lock_outline),
  ];
  static Widget _menuRow({required IconData icon, required String label, required VoidCallback onTap}) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin + 12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpace.s4),
                    Expanded(
                      child: Text(
                        label,
                        style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

abstract final class Rd09FlowExtra {
  static Future<void> openSend({required BuildContext context, required String postId}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: AppColors.surface,
        builder: (sheetCtx) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetCtx).bottom),
          child: Rd09SendSheet(postId: postId),
        ),
      );

  static Future<void> openAddTrip({required BuildContext context, required Rd09Post post}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: AppColors.surface,
        builder: (_) => Rd09AddTripSheet(post: post),
      );
}
