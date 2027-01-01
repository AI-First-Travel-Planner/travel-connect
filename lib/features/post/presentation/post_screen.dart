import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_navigator.dart';
import '../../../core/shared/community/presentation/comment_thread.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/presentation/story_text.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../state/post_controller.dart';
import 'add_place_sheet.dart';
import 'post_sheets.dart';

enum PostOption { hidePost, hideAuthor, report, edit, audience, attachTrip, detachTrip, delete }

const double _photoMaxHeight = 420;
const double _cardOverlap = 112;
const double _barHeight = AppSize.touchMin + AppSpace.s2 * 2;

/// Khoảng từ đáy thẻ tới đường đục lỗ, cũng là chiều cao hàng người đăng.
const double _stubHeight = 76;

/// Bài check-in đầy đủ (RD-09d).
class PostScreen extends ConsumerStatefulWidget {
  const PostScreen({super.key, required this.postId, this.notice});

  final String postId;

  /// Câu báo của nơi mở màn, hiện thành snackbar một lần khi vào (vd "Đã đăng check-in").
  final String? notice;

  @override
  ConsumerState<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends ConsumerState<PostScreen> {
  final _scroll = ScrollController();
  final _composerFocus = FocusNode();
  final _commentsKey = GlobalKey();
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  /// Đã cuộn qua ảnh: thanh trên có nền và tên nơi.
  bool _past = false;

  /// Đang sửa, đổi người xem hoặc xoá bài của mình.
  PostOption? _managing;

  @override
  void initState() {
    super.initState();
    final notice = widget.notice;
    if (notice == null) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _messenger.currentState?.showSnackBar(SnackBar(content: Text(notice))),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    _composerFocus.dispose();
    super.dispose();
  }

  double get _photoHeight => math.min(_photoMaxHeight, MediaQuery.sizeOf(context).height * 0.52);

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    // Bật khi tên nơi (cách mép thẻ một khoảng đệm) sắp chui xuống dưới thanh.
    final barBottom = MediaQuery.paddingOf(context).top + _barHeight;
    final past = notification.metrics.pixels > _photoHeight - _cardOverlap + AppSpace.s4 - barBottom;
    if (past != _past) setState(() => _past = past);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final provider = postProvider(widget.postId);
    final value = ref.watch(provider);
    // Đọc lại mà bài đã mất thì bỏ cả bản đang hiện.
    final isGone = switch (value.error) { ApiFailure(code: 'COMMUNITY_POST_NOT_FOUND') => true, _ => false };
    final post = switch (value.value) { final CheckinPost p when !isGone => p, _ => null };
    ref.listen(sharedPostRevisionProvider, (_, _) {
      // Đang tải lần đầu thì bản sắp về có thể đã cũ. Đang xoá thì màn sắp đóng, không đọc lại bài vừa mất.
      if ((post?.isMine ?? value.isLoading) && _managing != PostOption.delete) ref.invalidate(provider);
    });
    // Messenger riêng: snackbar của màn này đi theo màn, không sót lại màn trước.
    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: post == null ? null : CommentComposer(post: post, focusNode: _composerFocus),
        body: Builder(
          builder: (context) {
            if (post != null) return _content(context, post);
            final error = value.error;
            // Màn này chỉ dựng bài check-in; id của chuyến chia sẻ cũng coi là không còn bài.
            final gone = value.hasValue || isGone;
            return SafeArea(
              child: Column(
                children: [
                  Align(alignment: Alignment.centerLeft, child: _backButton(context)),
                  Expanded(
                    child: gone
                        ? StateView.empty(
                            message: (error is Failure ? error.displayMessage : null) ?? context.l10n.postGone,
                            actionLabel: context.l10n.postBack,
                            onAction: () => Navigator.of(context).maybePop(),
                          )
                        : error != null && !value.isLoading
                            ? postSheetFailure(context, error, () => ref.invalidate(provider))
                            : const StateView.loading(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _backButton(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpace.s2),
        child: AppIconButton(
          icon: AppIcons.arrowLeft,
          label: context.l10n.postBack,
          filled: true,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      );

  /// [context] nằm dưới messenger của màn.
  Widget _content(BuildContext context, CheckinPost post) {
    final l10n = context.l10n;
    final topInset = MediaQuery.paddingOf(context).top;
    final photoHeight = post.photos.isEmpty ? _cardOverlap + _barHeight + topInset : _photoHeight;
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: SingleChildScrollView(
            controller: _scroll,
            child: Stack(
              children: [
                if (post.photos.isNotEmpty)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: photoHeight,
                    child: _Photos(photos: post.photos, label: l10n.postPhotoLabel(post.place.name)),
                  ),
                Padding(
                  padding: EdgeInsets.only(top: photoHeight - _cardOverlap),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                        child: _PlaceCard(post: post),
                      ),
                      _Actions(post: post, onComments: _showComments),
                      _Facts(post: post),
                      if (post.caption?.trim().isNotEmpty ?? false)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                              AppSpace.s4 + AppSpace.s1, AppSpace.s1, AppSpace.s4 + AppSpace.s1, 0),
                          child: StoryText(post.caption!,
                              style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                        ),
                      if (!post.isMine)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                          child: AppButton(
                            label: l10n.postAddToTrip,
                            icon: AppIcons.plus,
                            block: true,
                            onPressed: () => showAddPlaceSheet(context, ref, post.place),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpace.s4 + AppSpace.s1, AppSpace.s6, AppSpace.s4, AppSpace.s5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              key: _commentsKey,
                              header: true,
                              child: Text(l10n.postTitle,
                                  style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                            ),
                            CommentThread(post: post, composerFocus: _composerFocus),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(top: 0, left: 0, right: 0, child: _bar(context, post)),
      ],
    );
  }

  Widget _bar(BuildContext context, CheckinPost post) => Material(
        color: _past ? AppColors.background : AppOverlay.transparent,
        elevation: _past ? AppElevation.card : 0,
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              _backButton(context),
              Expanded(
                child: _past
                    ? ExcludeSemantics(
                        child: Text(
                          post.place.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpace.s2),
                child: Builder(
                  builder: (button) => AppIconButton(
                    icon: AppIcons.dotsThree,
                    label: context.l10n.communityOptions,
                    filled: true,
                    onPressed: _managing != null ? null : () => _openMenu(context, button, post),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Future<void> _openMenu(BuildContext context, BuildContext button, CheckinPost post) async {
    final l10n = context.l10n;
    final box = button.findRenderObject()! as RenderBox;
    final overlay = Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final corner = box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay);
    PopupMenuItem<PostOption> item(PostOption value, IconData icon, String label, [Color? color]) => PopupMenuItem(
          value: value,
          child: Row(
            children: [
              Icon(icon, size: 20, color: color ?? AppColors.textSecondary),
              const SizedBox(width: AppSpace.s3),
              Flexible(child: Text(label, style: color == null ? null : TextStyle(color: color))),
            ],
          ),
        );
    final picked = await showMenu<PostOption>(
      context: context,
      position: RelativeRect.fromLTRB(corner.dx, corner.dy, overlay.size.width - corner.dx, 0),
      items: post.isMine
          ? [
              item(PostOption.edit, AppIcons.notePencil, l10n.checkinEditTitle),
              item(PostOption.audience, AppIcons.eye, L10n.shareAudience),
              if (post.tripId == null)
                item(PostOption.attachTrip, AppIcons.suitcase, l10n.checkinTripAttach)
              else
                item(PostOption.detachTrip, AppIcons.suitcase, l10n.checkinTripDetach),
              item(PostOption.delete, AppIcons.trash, l10n.checkinDelete, AppColors.error),
            ]
          : [
              item(PostOption.hidePost, AppIcons.eyeSlash, l10n.communityHidePost),
              item(PostOption.hideAuthor, AppIcons.userMinus, l10n.communityHideAuthor(post.author.displayName)),
              item(PostOption.report, AppIcons.flag, l10n.communityReport),
            ],
    );
    if (picked == null || !context.mounted) return;
    switch (picked) {
      case PostOption.report:
        await reportPost(context, ref, post);
      case PostOption.hidePost || PostOption.hideAuthor:
        await _hide(context, post, author: picked == PostOption.hideAuthor);
      case PostOption.edit ||
          PostOption.audience ||
          PostOption.attachTrip ||
          PostOption.detachTrip ||
          PostOption.delete:
        await _manage(context, post, picked);
    }
  }

  Future<void> _manage(BuildContext context, CheckinPost post, PostOption option) async {
    final actions = ref.read(communityNavigatorProvider);
    setState(() => _managing = option);
    switch (option) {
      case PostOption.edit:
        await actions.openCheckinEditor(context, post);
      case PostOption.audience:
        await actions.changeCheckinAudience(context, post);
      case PostOption.attachTrip:
        await actions.attachCheckinTrip(context, post);
      case PostOption.detachTrip:
        await actions.detachCheckinTrip(context, post);
      case _:
        await _delete(context, post, actions);
    }
    if (mounted) setState(() => _managing = null);
  }

  /// Xoá xong thì về màn trước và báo ở đó.
  Future<void> _delete(BuildContext context, CheckinPost post, CommunityNavigator actions) async {
    // `this.context` đứng trên messenger của màn, nên đây là messenger của màn trước.
    final outer = ScaffoldMessenger.of(this.context);
    final route = ModalRoute.of(this.context);
    final navigator = Navigator.of(context);
    final text = context.l10n.checkinDeleted;
    if (!await actions.deleteCheckin(context, post)) return;
    if (route?.isCurrent ?? false) navigator.pop();
    if (!outer.mounted) return;
    outer
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Ẩn xong thì về màn trước; Hoàn tác nằm ở màn đó.
  Future<void> _hide(BuildContext context, CheckinPost post, {required bool author}) async {
    final l10n = context.l10n;
    final interactions = ref.read(communityInteractionsProvider.notifier);
    // `this.context` đứng trên messenger của màn, nên đây là messenger của màn trước.
    final outer = ScaffoldMessenger.of(this.context);
    final route = ModalRoute.of(this.context);
    final navigator = Navigator.of(context);
    Future<Failure?> set(bool hidden) => author
        ? interactions.setAuthorHidden(post.author.accountId, hidden)
        : interactions.setPostHidden(post.id, hidden);
    final sameSession = interactions.sessionGuard();
    final failure = await set(true);
    if (failure != null) return showCommunityFailure(outer, failure);
    if (!sameSession()) return;
    // Đã bấm quay lại trong lúc chờ thì không đóng thêm màn dưới.
    if (route?.isCurrent ?? false) navigator.pop();
    if (!outer.mounted) return;
    showUndoSnack(
      outer,
      text: author ? l10n.communityAuthorHidden(post.author.displayName) : l10n.communityPostHidden,
      undoLabel: l10n.communityUndo,
      onUndo: () async {
        final failure = await set(false);
        if (failure != null) showCommunityFailure(outer, failure);
      },
    );
  }

  Future<void> _showComments() async {
    final target = _commentsKey.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 250),
      alignment: 0.15,
    );
    if (mounted) _composerFocus.requestFocus();
  }
}

class _Photos extends StatefulWidget {
  const _Photos({required this.photos, required this.label});

  final List<CommunityPhoto> photos;
  final String label;

  @override
  State<_Photos> createState() => _PhotosState();
}

class _PhotosState extends State<_Photos> {
  int _page = 0;

  /// Bài vừa sửa có thể bớt ảnh.
  @override
  void didUpdateWidget(_Photos oldWidget) {
    super.didUpdateWidget(oldWidget);
    _page = math.min(_page, widget.photos.length - 1);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: widget.label,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView(
              onPageChanged: (page) => setState(() => _page = page),
              children: [for (final photo in widget.photos) CommunityImage(photo: photo)],
            ),
            if (widget.photos.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: _cardOverlap + AppSpace.s2,
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < widget.photos.length; i++)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: AppSpace.s1 / 2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppOverlay.photoWhite.withValues(alpha: i == _page ? 1 : 0.5),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
}

/// Thẻ nơi kiểu vé: tên, điểm, điểm bốn mặt, người đăng. Field thiếu thì ẩn, riêng địa chỉ báo chưa xác định.
class _PlaceCard extends ConsumerWidget {
  const _PlaceCard({required this.post});

  final CheckinPost post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final place = post.place;
    final secondary = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final rating = place.rating;
    final ratingCount = place.ratingCount;
    final distance = place.distanceKm;
    final marks = [
      (l10n.postMarkFood, post.ratings?.food),
      (l10n.postMarkPrice, post.ratings?.price),
      (l10n.postMarkSpace, post.ratings?.space),
      (l10n.postMarkService, post.ratings?.service),
    ].where((m) => m.$2 != null).toList();

    return PhysicalShape(
      clipper: const _TicketClipper(),
      color: AppColors.surface,
      elevation: AppElevation.sheet,
      shadowColor: AppColors.textPrimary.withValues(alpha: 0.3),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s4, AppSpace.s4, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                child: InkWell(
                  onTap: () => ref
                      .read(communityNavigatorProvider)
                      .openPlace(context, placeId: place.placeId, name: place.name),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(place.name, style: AppTypography.headlineXs.copyWith(color: AppColors.textPrimary)),
                      if (rating != null || distance != null)
                        Wrap(
                          spacing: AppSpace.s1,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (rating != null) ...[
                              const Icon(AppIcons.starFill, size: 16, color: AppColors.ai),
                              Text(rating.toStringAsFixed(1),
                                  style: secondary.copyWith(fontWeight: FontWeight.w700)),
                              if (ratingCount != null)
                                Text(l10n.postRatingCount(_thousands(ratingCount)), style: secondary),
                            ],
                            if (rating != null && distance != null) Text('•', style: secondary),
                            if (distance != null) Text(l10n.postDistance(_km(distance)), style: secondary),
                          ],
                        ),
                      Text(place.address ?? l10n.postAddressUnknown, style: secondary),
                    ],
                  ),
                ),
              ),
              if (marks.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.s3),
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    label: l10n.postMarksLabel(post.author.displayName),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: AppSpace.s3,
                      runSpacing: AppSpace.s2,
                      children: [
                        for (final (name, mark) in marks)
                          MergeSemantics(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(name, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('$mark',
                                        style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                                    const SizedBox(width: AppSpace.s1),
                                    const Icon(AppIcons.starFill, size: 16, color: AppColors.ai),
                                  ],
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpace.s3),
              const _DashedLine(),
              _AuthorRow(post: post),
            ],
          ),
        ),
      ),
    );
  }

  static String _km(double km) =>
      km == km.roundToDouble() ? '${km.round()}' : km.toStringAsFixed(1);

  static String _thousands(int n) =>
      '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
}

class _AuthorRow extends ConsumerWidget {
  const _AuthorRow({required this.post});

  final CheckinPost post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final author = post.author;
    final following = ref.watch(communityInteractionsProvider
        .select((s) => s.isFollowing(author.accountId, fallback: author.isFollowing)));
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _stubHeight),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: () => ref
                    .read(communityNavigatorProvider)
                    .openPerson(context, author.accountId, isMe: post.isMine),
                child: Row(
                  children: [
                    CommunityAvatar(name: author.displayName, photo: author.avatar),
                    const SizedBox(width: AppSpace.s2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(author.displayName,
                              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                          Text(communityDateLabel(l10n, post.publishedAt),
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!post.isMine) ...[
            const SizedBox(width: AppSpace.s2),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: AppButton(
                label: following ? l10n.communityFollowing : l10n.communityFollow,
                variant: following ? AppButtonVariant.secondary : AppButtonVariant.tonal,
                onPressed: () async {
                  final failure = await ref
                      .read(communityInteractionsProvider.notifier)
                      .setFollowing(author.accountId, !following);
                  if (failure != null && context.mounted) {
                    showCommunitySnack(context, communityFailureText(context, failure));
                  }
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.post, required this.onComments});

  final CheckinPost post;
  final VoidCallback onComments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(communityInteractionsProvider);
    final interactions = ref.read(communityInteractionsProvider.notifier);
    final liked = state.isLiked(post);
    final saved = state.isSaved(post);
    final comments = state.commentCount(post);

    Future<void> run(Future<Failure?> action) async {
      final failure = await action;
      if (failure != null && context.mounted) showCommunitySnack(context, communityFailureText(context, failure));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, AppSpace.s2, 0),
      child: Row(
        children: [
          _Action(
            label: l10n.communityLike,
            icon: liked ? AppIcons.heartFill : AppIcons.heart,
            color: liked ? AppColors.error : null,
            toggled: liked,
            count: state.likeCount(post),
            onTap: () => run(interactions.toggleLike(post)),
          ),
          _Action(
            label: l10n.postCommentsButton(comments),
            icon: AppIcons.chatCircle,
            count: comments,
            countInLabel: true,
            onTap: onComments,
          ),
          _Action(
            label: l10n.communitySend,
            icon: AppIcons.paperPlaneTilt,
            onTap: () => ref.read(communityNavigatorProvider).openSend(context, post.id),
          ),
          const Spacer(),
          _Action(
            label: l10n.communitySave,
            icon: saved ? AppIcons.bookmarkSimpleFill : AppIcons.bookmarkSimple,
            color: saved ? AppColors.primary : null,
            toggled: saved,
            onTap: () => run(interactions.toggleSave(post)),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.icon,
    required this.onTap,
    this.count,
    this.countInLabel = false,
    this.color,
    this.toggled,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final int? count;

  /// Nhãn đã đọc số thì ẩn số khỏi trình đọc màn hình.
  final bool countInLabel;
  final Color? color;
  final bool? toggled;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        toggled: toggled,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 24, color: color ?? AppColors.textPrimary),
                  if (count != null) ...[
                    const SizedBox(width: AppSpace.s2),
                    ExcludeSemantics(
                      excluding: countInLabel,
                      child: Text('$count',
                          style: AppTypography.titleMd.copyWith(color: color ?? AppColors.textPrimary)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}

/// Vị trí đã xác thực hay chưa, ngày đi, chi phí, ai xem được (FR-T188-4). Thiếu thì bỏ dòng.
class _Facts extends StatelessWidget {
  const _Facts({required this.post});

  final CheckinPost post;

  /// Ngày đi, chỉ khi khác ngày đăng theo giờ Việt Nam.
  DateTime? get _visitedOn {
    final visited = post.visitedOn;
    final posted = post.publishedAt.toUtc().add(const Duration(hours: 7));
    return visited == null || DateUtils.isSameDay(visited, posted) ? null : visited;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visited = _visitedOn;
    final cost = post.costVnd;
    final facts = [
      post.isVerified ? (AppIcons.checkCircle, l10n.postCardVerified) : (AppIcons.info, l10n.postCardUnverified),
      if (visited != null) (AppIcons.calendar, l10n.postVisitedOn(dayMonth(visited))),
      if (cost != null) (AppIcons.coins, l10n.postSpent(money(cost))),
      if (post.isMine)
        ...switch (post.visibility) {
          PostVisibility.public => [(AppIcons.eye, l10n.postAudiencePublic)],
          PostVisibility.followers => [(AppIcons.eye, l10n.postAudienceFollowers)],
          PostVisibility.private => [(AppIcons.eye, l10n.postAudiencePrivate)],
          null => const <(IconData, String)>[],
        },
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s1, AppSpace.s4 + AppSpace.s1, AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.s1,
        children: [
          for (final (icon, text) in facts)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: AppColors.textSecondary),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size.fromHeight(2), painter: _DashPainter(AppColors.surfaceVariant));
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawRect(Rect.fromLTWH(x, 0, math.min(6, size.width - x), size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// Bo góc và hai khuyết tròn ở đường đục lỗ.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper();

  @override
  Path getClip(Size size) {
    final card = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(AppRadius.lg)));
    final y = size.height - _stubHeight - 1;
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: 10))
      ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: 10));
    return Path.combine(PathOperation.difference, card, notches);
  }

  @override
  bool shouldReclip(_TicketClipper old) => false;
}
