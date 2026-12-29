import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/place_image.dart';
import '../data/rd08_data.dart';
import '../data/rd09_data.dart';
import '../data/rd50_models.dart';
import '../../../core/utils/format.dart' show money;
import 'rd08_profile_screen.dart';
import 'rd09_comment_list.dart';
import 'rd09_comments_sheet.dart';
import 'rd09_style.dart';
import 'rd06/rd06_screen.dart';
import 'rd50/rd50_widgets.dart';

class Rd09PostScreen extends StatefulWidget {
  const Rd09PostScreen({
    super.key,
    required this.postId,
    this.showStamp = false,
    required this.onChanged,
  });

  final String postId;
  final bool showStamp;
  final VoidCallback onChanged;

  @override
  State<Rd09PostScreen> createState() => _Rd09PostScreenState();
}

class _Rd09PostScreenState extends State<Rd09PostScreen> {
  final _focusNode = FocusNode();
  final _scroll = ScrollController();
  bool _past = false;
  int _photoIndex = 0;
  final _commentsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _focusNode.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final past = _scroll.offset > 196;
    if (past != _past) setState(() => _past = past);
  }

  void _refresh() {
    if (mounted) setState(() {});
    widget.onChanged();
  }

  void _openAuthor(String name) {
    if (name == Rd09Data.me.name) return;
    Rd08Flow.open(context: context, name: name, onChanged: _refresh);
  }

  void _openPlace(String name) {
    rd06OpenPlace(context, name);
  }

  void _syncFollow(String name) {
    final next = !Rd08Data.isFollowing(name);
    Rd08Data.setFollowing(name, next);
    final app = AppScope.read(context);
    if (app.me.following.contains(name) != next) app.toggleFollow(name);
    _refresh();
  }

  void _scrollToComments() {
    final context = _commentsKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: AppMotion.base,
        curve: AppMotion.easeStandard,
        alignment: 0,
      );
    }
    _focusNode.requestFocus();
  }

  Widget _roundButton({required IconData icon, required String tooltip, required VoidCallback onPressed}) =>
      Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onPressed,
            tooltip: tooltip,
            icon: Icon(icon, color: AppColors.textPrimary),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final post = Rd09Data.postOf(widget.postId);
    if (post == null) return const SizedBox.shrink();
    final draft = post.checkinDraft;
    final place = draft?.place;
    final distance = place == null ? '${post.km} km' : rd50FormatKm(place);
    final stampDate = Rd50Data.frameDate(draft?.dayOffset ?? 0);
    final marks = [
      for (var i = 0; i < Rd09Data.marks.length && i < post.scores.values.length; i++)
        if (post.scores.values[i] > 0) i,
    ];
    final comments = Rd09Data.commentsOf(widget.postId);
    final liked = Rd09Data.postLiked.contains(post.id);
    final saved = Rd09Data.saved.contains(post.id);
    final following = Rd08Data.isFollowing(post.author.name);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.only(bottom: AppSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            height: 420,
                            width: double.infinity,
                            child: post.shots.isNotEmpty
                                ? PageView.builder(
                                    key: ValueKey((post.id, post.shots.length)),
                                    itemCount: post.shots.length,
                                    onPageChanged: (i) => setState(() => _photoIndex = i),
                                    itemBuilder: (_, i) => Rd50PhotoView(
                                      shot: post.shots[i],
                                      placeName: post.place,
                                      date: stampDate,
                                      full: true,
                                      constrainFrame: false,
                                      showTag: post.shots[i].frame == 1,
                                    ),
                                  )
                                : PlacePhoto(name: post.photo),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: AppOverlay.photoScrim,
                                  stops: const [0.0, 0.35, 1.0],
                                ),
                              ),
                            )),
                          ),
                          if (post.shots.length > 1)
                            Positioned(
                              bottom: 124, left: 0, right: 0,
                              child: IgnorePointer(child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (var i = 0; i < post.shots.length; i++)
                                    Container(
                                      width: 8, height: 8,
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.onPrimary.withValues(alpha: i == (_photoIndex < post.shots.length ? _photoIndex : 0) ? 1 : 0.5),
                                      ),
                                    ),
                                ],
                              )),
                            ),
                          if (widget.showStamp && post.isMine)
                            Positioned(
                              right: 10, top: 104,
                              child: IgnorePointer(
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 1.8, end: 1.0),
                                  duration: const Duration(milliseconds: 620),
                                  curve: Curves.easeOutBack,
                                  builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                                  child: Transform.rotate(
                                    angle: -0.244,
                                    child: Container(
                                      width: 108, height: 108,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: AppColors.onPrimary, width: 2),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                                          Text(L10n.rd50ArrivedStamp, style: AppTypography.titleMd.copyWith(color: AppColors.onPrimary)),
                                          Text(stampDate, style: AppTypography.caption.copyWith(color: AppColors.onPrimary)),
                                        ]),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      Transform.translate(
                        offset: const Offset(0, -112),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.sheet),
                              boxShadow: AppShadows.card,
                            ),
                            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                GestureDetector(
                                  onTap: () => _openPlace(post.place),
                                  behavior: HitTestBehavior.opaque,
                                  child: Text(
                                    post.place,
                                    style: AppTypography.headlineXs.copyWith(color: AppColors.textPrimary),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: AppSpace.s1),
                                Row(
                                  children: [
                                    if (!post.isMine || marks.isNotEmpty) ...[
                                    Icon(Icons.star, size: 16, color: AppColors.warning),
                                    const SizedBox(width: 4),
                                    Text(post.rating, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        '(${post.reviews})',
                                        style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpace.s2),
                                    Container(
                                      width: 4,
                                      height: 4,
                                      decoration: BoxDecoration(color: AppColors.textMuted, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: AppSpace.s2),
                                    ],
                                    Text(distance, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                                  ],
                                ),
                                const SizedBox(height: AppSpace.s1),
                                Text(
                                  post.address,
                                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
                                  child: Semantics(
                                    label: L10n.rd09MarksLabel,
                                    child: Row(
                                      children: [
                                        for (final i in marks)
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  Rd09Data.marks[i],
                                                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: AppSpace.s1),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      '${post.scores.values[i]}',
                                                      style: AppTypography.numeralMd.copyWith(
                                                        color: AppColors.textPrimary,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Icon(Icons.star, size: 16, color: AppColors.warning),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpace.s4),
                                CustomPaint(
                                  size: Size(double.infinity, 2),
                                  painter: const _DashedLine(),
                                ),
                                SizedBox(
                                  height: 76,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Semantics(
                                          button: true,
                                          label: post.author.name,
                                          onTap: () => _openAuthor(post.author.name),
                                          child: GestureDetector(
                                            onTap: () => _openAuthor(post.author.name),
                                            behavior: HitTestBehavior.opaque,
                                            child: Row(
                                              children: [
                                                Rd09Style.avatar(post.author),
                                                const SizedBox(width: AppSpace.s3),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        post.author.name,
                                                        style: AppTypography.body.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                      Text(
                                                        post.when,
                                                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (!post.isMine) AppButton(
                                        label: following ? L10n.rd09Following : L10n.rd09Follow,
                                        variant: AppButtonVariant.tonal,
                                        onPressed: () => _syncFollow(post.author.name),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -86),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: AppSpace.s1, right: AppSpace.s2, top: AppSpace.s3),
                              child: Row(
                                children: [
                                  Rd09Style.actionButton(
                                    icon: liked ? Icons.favorite : Icons.favorite_border,
                                    label: L10n.rd09Like,
                                    semanticLabel: L10n.rd09Like,
                                    onPressed: () {
                                      if (!Rd09Data.postLiked.remove(post.id)) Rd09Data.postLiked.add(post.id);
                                      _refresh();
                                    },
                                    selected: liked,
                                    count: '${post.likes + (liked ? 1 : 0)}',
                                  ),
                                  Rd09Style.actionButton(
                                    icon: Icons.chat_bubble_outline,
                                    label: L10n.rd09Comment,
                                    semanticLabel: '${L10n.rd09Comment}, ${comments.length}',
                                    onPressed: _scrollToComments,
                                    count: '${comments.length}',
                                  ),
                                  Rd09Style.actionButton(
                                    icon: Icons.send_outlined,
                                    label: L10n.rd09SendFriend,
                                    semanticLabel: L10n.rd09SendFriend,
                                    onPressed: () => Rd09FlowExtra.openSend(context: context, postId: post.id),
                                  ),
                                  const Spacer(),
                                  Rd09Style.actionButton(
                                    icon: saved ? Icons.bookmark : Icons.bookmark_border,
                                    label: L10n.rd09Save,
                                    semanticLabel: L10n.rd09Save,
                                    onPressed: () {
                                      if (!Rd09Data.saved.remove(post.id)) Rd09Data.saved.add(post.id);
                                      _refresh();
                                    },
                                    selected: saved,
                                    selectedColorIsError: false,
                                  ),
                                ],
                              ),
                            ),
                            if (post.text.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, 0),
                                child: draft != null ? Rd50RichTextView(text: draft.text) : Text(post.text, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                              ),
                            if (post.isMine && post.cost != null && post.cost! > 0)
                              Padding(
                                padding: const EdgeInsets.all(AppSpace.s4),
                                child: Text(L10n.rd50SpentLabel(money(post.cost!)), style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                              ),
                            if (!post.isMine) Padding(
                              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, 0),
                              child: AppButton(
                                label: L10n.rd09AddTrip,
                                icon: Icons.add,
                                block: true,
                                onPressed: () => Rd09FlowExtra.openAddTrip(context: context, post: post),
                              ),
                            ),
                            Padding(
                              key: _commentsKey,
                              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s2),
                              child: Text(
                                L10n.rd09CommentsTitle,
                                style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (comments.isEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s4),
                                child: Text(
                                  L10n.rd09NoComments,
                                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s2, AppSpace.s4),
                                child: Rd09CommentList(
                                  comments: comments,
                                  onAuthor: _openAuthor,
                                  onReply: (c) {
                                    final d = Rd09Data.draftOf(post.id);
                                    Rd09Data.setDraft(
                                      post.id,
                                      text: d.text,
                                      replyTo: c.replyTo ?? c.key,
                                      replyName: c.mine ? 'bình luận của bạn' : c.author.name,
                                    );
                                    _refresh();
                                    _focusNode.requestFocus();
                                  },
                                  onDelete: (c) {
                                    Rd09Data.cut.add(c.key);
                                    Rd09Flow.hideRepliesOf(c.key);
                                    _refresh();
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd09DeletedToast)));
                                  },
                                  onReport: (c) => Rd09Flow.openReport(context: context, comment: c, onChanged: _refresh),
                                  onLike: (c) {
                                    if (!Rd09Data.liked.remove(c.key)) Rd09Data.liked.add(c.key);
                                    _refresh();
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Rd09CommentComposer(
                postId: post.id,
                onChanged: _refresh,
                focusNode: _focusNode,
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              decoration: BoxDecoration(
                color: _past ? AppColors.background : AppOverlay.transparent,
                border: _past ? Border(bottom: BorderSide(color: AppColors.border)) : null,
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s1, AppSpace.s1),
                  child: Row(
                    children: [
                      _roundButton(
                        icon: Icons.arrow_back,
                        tooltip: L10n.back,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: AnimatedOpacity(
                          duration: AppMotion.fast,
                          opacity: _past ? 1 : 0,
                          child: Text(
                            post.place,
                            style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      _roundButton(
                        icon: Icons.more_horiz,
                        tooltip: L10n.rd09Options,
                        onPressed: () => Rd09Flow.openPostMenu(context: context, post: post, onChanged: _refresh),
                      ),
                    ],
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

class _DashedLine extends CustomPainter {
  const _DashedLine();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 16) {
      canvas.drawLine(Offset(x, 0), Offset(x + 8, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLine oldDelegate) => false;
}
