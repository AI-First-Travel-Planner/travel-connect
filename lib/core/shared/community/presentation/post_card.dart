import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_icons.dart';
import '../../../design_system/tokens/app_overlay.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';
import '../../../l10n/strings.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../../../theme/app_spacing.dart';
import '../../../utils/format.dart';
import '../../../widgets/app_widgets.dart';
import '../../../widgets/place_image.dart';
import '../../destinations/presentation/destination_photo_loader.dart';
import '../../destinations/state/destination_photos_provider.dart';
import '../../photos/photo_info_sheet.dart';
import '../domain/community_models.dart';
import '../state/community_interactions.dart';
import '../state/community_providers.dart';
import 'community_sheets.dart';
import 'community_widgets.dart';
import 'story_text.dart';
import 'trip_photo_pages.dart';

const double _photoHeight = 340;
const double _avatarSize = 44;
const double _actionIcon = 25;

/// Thẻ bài của bảng tin, dùng ở RD-60, RD-36 và RD-08: người đăng, ảnh có tên nơi đè lên, hàng nút, lời kể.
/// Prototype: `spikes/design/man-60.js` (`card`).
class PostCard extends ConsumerStatefulWidget {
  const PostCard({super.key, required this.post, this.opensAuthor = true});

  final FeedPost post;

  /// `false` ở trang của chính người đăng: chạm tên không mở chồng thêm trang đó.
  final bool opensAuthor;

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> with AutomaticKeepAliveClientMixin {
  /// `keepPage: false`: nhiều thẻ trong một danh sách không được dùng chung chỗ nhớ trang.
  final _pages = PageController(keepPage: false);
  int _page = 0;
  String? _translation;
  bool _showTranslation = false;
  bool _translating = false;

  /// Đang sửa, đổi người xem hoặc xoá bài của mình.
  bool _isManaging = false;

  /// Cuộn khuất rồi quay lại vẫn giữ ảnh đang xem và bản dịch.
  @override
  bool get wantKeepAlive => _showTranslation || _page > 0;

  @override
  void didUpdateWidget(PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.id == widget.post.id) {
      // Bài vừa sửa có thể bớt ảnh.
      _page = math.min(_page, math.max(0, widget.post.photos.length - 1));
      return;
    }
    _page = 0;
    _translation = null;
    _showTranslation = false;
    if (_pages.hasClients) _pages.jumpToPage(0);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  FeedPost get _post => widget.post;

  void _openPerson() =>
      ref.read(communityNavigatorProvider).openPerson(context, _post.author.accountId, isMe: _post.isMine);

  void _openPost() => ref.read(communityNavigatorProvider).openPost(context, _post);

  void _openTitle() {
    final navigator = ref.read(communityNavigatorProvider);
    switch (_post) {
      case CheckinPost(:final place):
        navigator.openPlace(context, placeId: place.placeId, name: place.name);
      case SharedTripPost(:final id):
        navigator.openSharedTrip(context, id);
    }
  }

  /// Thẻ có thể đã cuộn khuất lúc máy chủ trả lời, nên báo qua context của `Navigator`.
  Future<void> _act(Future<Failure?> Function(CommunityInteractionsController) action) async {
    final host = Navigator.of(context).context;
    final failure = await action(ref.read(communityInteractionsProvider.notifier));
    if (failure != null && host.mounted) showCommunitySnack(host, communityFailureText(host, failure));
  }

  /// Ẩn xong thì thẻ đã rời cây, mọi thứ cần sau đó phải lấy trước.
  Future<void> _hide(Future<Failure?> Function(bool hidden) set, String done) async {
    final host = Navigator.of(context).context;
    final messenger = rootMessengerOf(context);
    final sameSession = ref.read(communityInteractionsProvider.notifier).sessionGuard();

    final failure = await set(true);
    if (failure != null) return showCommunityFailure(messenger, failure);
    if (!host.mounted || !sameSession()) return;
    showCommunitySnack(host, done, onUndo: () async {
      final undone = await set(false);
      if (undone != null) showCommunityFailure(messenger, undone);
    });
  }

  Future<void> _openOptions(BuildContext anchor) async {
    // Chạm hai lần liền thì lần sau rơi vào lúc menu đã mở.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final l10n = context.l10n;
    final name = _post.author.displayName;
    final navigator = ref.read(communityNavigatorProvider);
    final items = switch (_post) {
      CheckinPost(isMine: true) => [
            (AppIcons.notePencil, l10n.checkinEditTitle, _PostAction.edit),
            (AppIcons.eye, L10n.shareAudience, _PostAction.audience),
            (AppIcons.trash, l10n.checkinDelete, _PostAction.delete),
          ],
      SharedTripPost(isMine: true) => [
            if (navigator.canEditSharedTrip(context)) (AppIcons.notePencil, L10n.sharePostEditTitle, _PostAction.edit),
            (AppIcons.eye, L10n.shareAudience, _PostAction.audience),
          ],
      _ => [
            (AppIcons.eyeSlash, l10n.communityHidePost, _PostAction.hidePost),
            (AppIcons.userMinus, l10n.communityHideAuthor(name), _PostAction.hideAuthor),
            (AppIcons.flag, l10n.communityReport, _PostAction.report),
          ],
    };
    final action = await _showAnchored<_PostAction>(
      anchor,
      barrier: AppOverlay.photoInk.withValues(alpha: 0.5),
      builder: (_) => _OptionsMenu(items: items),
    );
    if (action == null || !mounted) return;
    if (_post case final CheckinPost post when post.isMine) return _manage(post, action);
    final interactions = ref.read(communityInteractionsProvider.notifier);
    final id = _post.id;
    final authorId = _post.author.accountId;
    switch (action) {
      case _PostAction.edit:
        await navigator.openSharedTripEditor(context, id);
      case _PostAction.audience:
        await navigator.openSharedTripAudience(context, id);
      case _PostAction.hidePost:
        await _hide((hidden) => interactions.setPostHidden(id, hidden), l10n.communityPostHidden);
      case _PostAction.hideAuthor:
        await _hide((hidden) => interactions.setAuthorHidden(authorId, hidden), l10n.communityAuthorHidden(name));
      case _PostAction.report:
        final host = Navigator.of(context).context;
        final messenger = rootMessengerOf(context);
        final reason = await showReportPostSheet(context, name);
        if (reason == null || !mounted) return;
        final sameSession = interactions.sessionGuard();
        final failure = await interactions.report(ReportTarget.post, id, reason);
        if (failure != null) return showCommunityFailure(messenger, failure);
        if (host.mounted && sameSession()) showCommunitySnack(host, l10n.communityReportSent);
      case _PostAction.delete:
        break;
    }
  }

  /// Bài check-in của mình. Xoá xong thì thẻ có thể đã rời cây nên lấy trước mọi thứ cần để báo.
  Future<void> _manage(CheckinPost post, _PostAction action) async {
    final navigator = ref.read(communityNavigatorProvider);
    final host = Navigator.of(context).context;
    final l10n = context.l10n;
    setState(() => _isManaging = true);
    try {
      switch (action) {
        case _PostAction.edit:
          await navigator.openCheckinEditor(context, post);
        case _PostAction.audience:
          await navigator.changeCheckinAudience(context, post);
        case _PostAction.delete:
          final isDeleted = await navigator.deleteCheckin(context, post);
          if (isDeleted && host.mounted) showCommunitySnack(host, l10n.checkinDeleted);
        case _PostAction.hidePost || _PostAction.hideAuthor || _PostAction.report:
          break;
      }
    } finally {
      if (mounted) setState(() => _isManaging = false);
    }
  }

  Future<void> _showLocation(BuildContext anchor, bool verified) => _showAnchored<void>(
        anchor,
        barrier: AppOverlay.transparent,
        above: true,
        builder: (context) => _Tip(text: verified ? context.l10n.postCardVerified : context.l10n.postCardUnverified),
      );

  Future<void> _toggleTranslation() async {
    if (_showTranslation || _translation != null) {
      setState(() => _showTranslation = !_showTranslation);
      updateKeepAlive();
      return;
    }
    if (_translating) return;
    _translating = true;
    final id = _post.id;
    final result = await ref.read(communityInteractionsProvider.notifier).translate(id);
    _translating = false;
    if (!mounted || id != _post.id) return;
    switch (result) {
      case Ok(:final value):
        setState(() {
          _translation = value;
          _showTranslation = true;
        });
        updateKeepAlive();
      case Err(:final failure):
        showCommunitySnack(context, communityFailureText(context, failure));
    }
  }

  String _when(BuildContext context) {
    final at = _post.publishedAt.toLocal();
    final date = at.year == DateTime.now().year ? dayMonth(at) : '${dayMonth(at)}, ${at.year}';
    return switch (_post) {
      CheckinPost() => context.l10n.postCardWhenAt(clock(at.hour * 60 + at.minute), date),
      SharedTripPost() => context.l10n.postCardSharedTrip(date),
    };
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final caption = _showTranslation ? _translation : _post.caption;
    final language = (_post.caption?.isNotEmpty ?? false) ? _post.sourceLanguage : null;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s2, bottom: AppSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context),
          _photo(context),
          _actions(context),
          if (caption != null && caption.isNotEmpty)
            Padding(
              // Nút dịch đã có khoảng đệm riêng của vùng chạm.
              padding: EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, language == null ? AppSpace.s2 : 0),
              // Chỉ lời kể của bài check-in có định dạng (TASK-188 FR-T188-3).
              child: switch (_post) {
                CheckinPost() =>
                  StoryText(caption, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                SharedTripPost() =>
                  Text(caption, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
              },
            ),
          if (language != null) _translateButton(context, language),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final author = _post.author;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s1, AppSpace.s2),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: widget.opensAuthor ? _openPerson : null,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                child: Row(
                  children: [
                    CommunityAvatar(name: author.displayName, photo: author.avatar, size: _avatarSize),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            author.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                          ),
                          Text(
                            _when(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Builder(
            builder: (anchor) => AppIconButton(
              icon: AppIcons.dotsThree,
              label: context.l10n.postCardOptions(author.displayName),
              onPressed: _isManaging ? null : () => _openOptions(anchor),
            ),
          ),
        ],
      ),
    );
  }

  /// Chuyến chưa có ảnh riêng thì hiện ảnh điểm đến; bài khác thì rỗng.
  List<TripPhotoPage> _destinationPages() => switch (_post) {
        SharedTripPost(:final trip) when trip.photos.isEmpty =>
          tripPhotoPages(trip, ref.watch(destinationPhotosProvider).value ?? const []),
        _ => const [],
      };

  Widget _photo(BuildContext context) {
    final photos = _post.photos;
    final places = _destinationPages();
    final count = photos.isEmpty ? places.length : photos.length;
    // Cùng bài mà số ảnh giảm thì PageView tự lùi trang nhưng không gọi `onPageChanged`.
    _page = math.min(_page, math.max(0, count - 1));
    final title = switch (_post) {
      CheckinPost(:final place) => place.name,
      SharedTripPost(:final trip) => trip.title,
    };
    final placeholder = ColoredBox(
      color: AppColors.surfaceVariant,
      child: Center(child: Icon(Icons.landscape_outlined, color: AppColors.primary)),
    );

    Widget page(int i, Widget image) => Semantics(
          button: true,
          image: true,
          label: context.l10n.postCardOpenPhoto(i + 1, title),
          child: GestureDetector(onTap: _openPost, child: image),
        );

    // Nút thông tin ảnh nằm ngoài vùng chạm của ảnh và đi cùng ảnh khi vuốt, nên luôn ghi công đúng ảnh.
    Widget placePage(int i) {
      final (:destinationId, :name, :index) = places[i];
      final bundled = PlaceImage.photoKeyOf(name);
      return DestinationPhotoLoader(
        destinationId: destinationId,
        name: name,
        kind: DestinationPhotoKind.large,
        index: index,
        frame: Size(MediaQuery.sizeOf(context).width, _photoHeight),
        builder: (_, loaded) => Stack(
          fit: StackFit.expand,
          children: [
            page(i, loaded?.image ?? (bundled == null ? placeholder : PlacePhoto(name: bundled))),
            if (loaded != null)
              Positioned(
                top: AppSpace.s1,
                right: AppSpace.s1,
                child: PhotoInfoButton(photo: loaded.photo, placeName: name),
              ),
          ],
        ),
      );
    }

    return Container(
      height: _photoHeight,
      margin: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (count == 0)
            page(0, placeholder)
          else
            PageView.builder(
              controller: _pages,
              itemCount: count,
              onPageChanged: (i) {
                setState(() => _page = i);
                updateKeepAlive();
              },
              itemBuilder: (context, i) => photos.isEmpty ? placePage(i) : page(i, CommunityImage(photo: photos[i])),
            ),
          Positioned(left: 0, right: 0, bottom: 0, child: _overlay(context, title, count)),
        ],
      ),
    );
  }

  /// Tên nơi đè lên ảnh. Lớp tối không nhận chạm để chỗ trống vẫn vuốt ảnh được.
  Widget _overlay(BuildContext context, String title, int photoCount) {
    final post = _post;
    final white = AppOverlay.photoWhite;
    final sub = switch (post) {
      CheckinPost(:final place) => _placeLine(place),
      SharedTripPost(:final trip) => _tripLine(context, trip),
    };

    return Stack(
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppOverlay.scrim,
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 44, AppSpace.s1, AppSpace.s1),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _openTitle,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                      child: Padding(
                        padding: const EdgeInsets.only(left: AppSpace.s4, bottom: AppSpace.s3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleSm.copyWith(color: white),
                            ),
                            ?sub,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (photoCount > 1) _dots(photoCount),
                if (post case CheckinPost(:final isVerified))
                  Builder(
                    builder: (anchor) => IconButton(
                      icon: const Icon(AppIcons.info),
                      color: white,
                      tooltip: context.l10n.postCardLocation,
                      onPressed: () => _showLocation(anchor, isVerified),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Sao, điểm, số lượt đánh giá, khoảng cách; phần nào máy chủ không trả thì ẩn.
  Widget? _placeLine(PostPlace place) {
    final PostPlace(:rating, :ratingCount, :distanceKm) = place;
    if (rating == null && distanceKm == null) return null;
    final style = AppTypography.bodySm.copyWith(color: AppOverlay.photoWhite);
    return Wrap(
      spacing: AppSpace.s3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (rating != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Vàng nắng của bảng màu, cùng màu sao trong bản vẽ.
              const Icon(AppIcons.starFill, size: 16, color: AppColors.ai),
              const SizedBox(width: AppSpace.s1),
              Text(rating.toStringAsFixed(1), style: style.copyWith(fontWeight: FontWeight.w700)),
              if (ratingCount != null) ...[
                const SizedBox(width: AppSpace.s1),
                Text('(${_grouped(ratingCount)})', style: style),
              ],
            ],
          ),
        if (distanceKm != null)
          Text(
            context.l10n.postCardDistance(
              distanceKm == distanceKm.roundToDouble() ? '${distanceKm.round()}' : distanceKm.toStringAsFixed(1),
            ),
            style: style,
          ),
      ],
    );
  }

  Widget _tripLine(BuildContext context, SharedTripSummary trip) {
    final l10n = context.l10n;
    final travelers = trip.travelerCount;
    return Text(
      [
        l10n.postCardDays(trip.dayCount),
        l10n.postCardStops(trip.activityCount),
        if (travelers != null) l10n.postCardPeople(travelers),
      ].join(' · '),
      style: AppTypography.bodySm.copyWith(color: AppOverlay.photoWhite),
    );
  }

  Widget _dots(int count) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(right: AppSpace.s3, bottom: 18),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              Container(
                key: ValueKey('postCardDot-$i-${i == _page ? 'on' : 'off'}'),
                width: 7,
                height: 7,
                margin: EdgeInsets.only(left: i == 0 ? 0 : 6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppOverlay.photoWhite.withValues(alpha: i == _page ? 1 : 0.5),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _actions(BuildContext context) {
    final l10n = context.l10n;
    final post = _post;
    // Chỉ thẻ có thao tác mới dựng lại.
    final (:liked, :likes, :saved, :comments) = ref.watch(
      communityInteractionsProvider.select(
        (s) => (liked: s.isLiked(post), likes: s.likeCount(post), saved: s.isSaved(post), comments: s.commentCount(post)),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, AppSpace.s1, 6, 0),
      child: Row(
        children: [
          _ActionButton(
            icon: liked ? AppIcons.heartFill : AppIcons.heart,
            color: liked ? AppColors.error : null,
            label: l10n.communityLike,
            count: likes,
            toggled: liked,
            onTap: () => _act((c) => c.toggleLike(post)),
          ),
          _ActionButton(
            icon: AppIcons.chatCircle,
            label: l10n.postCardComments,
            count: comments,
            onTap: () => ref.read(communityNavigatorProvider).openComments(context, post),
          ),
          _ActionButton(
            icon: AppIcons.paperPlaneTilt,
            label: l10n.communitySend,
            onTap: () => ref.read(communityNavigatorProvider).openSend(context, post.id),
          ),
          const Spacer(),
          _ActionButton(
            icon: saved ? AppIcons.bookmarkSimpleFill : AppIcons.bookmarkSimple,
            color: saved ? AppColors.primary : null,
            label: l10n.communitySave,
            toggled: saved,
            onTap: () => _act((c) => c.toggleSave(post)),
          ),
        ],
      ),
    );
  }

  Widget _translateButton(BuildContext context, String language) {
    final l10n = context.l10n;
    final action = AppTypography.label.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: _toggleTranslation,
        style: TextButton.styleFrom(
          minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
        ),
        child: _showTranslation
            ? Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: l10n.postCardTranslatedFrom(language),
                      style: AppTypography.label.copyWith(color: AppColors.textSecondary),
                    ),
                    const TextSpan(text: ' · '),
                    TextSpan(text: l10n.postCardShowOriginal),
                  ],
                ),
                style: action,
              )
            : Text(l10n.postCardTranslate, style: action),
      ),
    );
  }
}

/// 8640 → "8.640".
String _grouped(int value) => '$value'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
    this.color,
    this.toggled,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? count;
  final Color? color;
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? AppColors.textSecondary;
    return Semantics(
      button: true,
      label: label,
      value: count?.toString(),
      toggled: toggled,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: _actionIcon, color: foreground),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Text('$count', style: AppTypography.bodyMd.copyWith(color: foreground, fontWeight: FontWeight.w600)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mở [builder] sát nút [anchor] (menu bài, chú thích vị trí); chạm ra ngoài là đóng.
Future<T?> _showAnchored<T>(
  BuildContext anchor, {
  required Color barrier,
  required WidgetBuilder builder,
  bool above = false,
}) {
  final overlay = Navigator.of(anchor, rootNavigator: true).overlay!.context.findRenderObject()! as RenderBox;
  final box = anchor.findRenderObject()! as RenderBox;
  final target = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
  final safe = MediaQuery.paddingOf(anchor);
  return showGeneralDialog<T>(
    context: anchor,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(anchor).modalBarrierDismissLabel,
    barrierColor: barrier,
    transitionDuration: AppMotion.fast,
    pageBuilder: (context, _, _) => CustomSingleChildLayout(
      delegate: _AnchorLayout(target, safe, above),
      child: Material(type: MaterialType.transparency, child: builder(context)),
    ),
  );
}

/// Canh mép phải theo nút; không đủ chỗ phía muốn mở thì lật sang phía kia.
class _AnchorLayout extends SingleChildLayoutDelegate {
  const _AnchorLayout(this.target, this.safe, this.above);

  final Rect target;
  final EdgeInsets safe;
  final bool above;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(const EdgeInsets.all(AppSpace.s2));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final up = target.top - childSize.height;
    final down = target.bottom;
    final fitsUp = up >= safe.top;
    final fitsDown = down + childSize.height <= size.height - safe.bottom;
    final y = above ? (fitsUp ? up : down) : (fitsDown || !fitsUp ? down : up);
    final maxX = size.width - childSize.width - AppSpace.s2;
    final x = (target.right - childSize.width).clamp(AppSpace.s2, maxX < AppSpace.s2 ? AppSpace.s2 : maxX);
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_AnchorLayout old) => old.target != target || old.safe != safe || old.above != above;
}

enum _PostAction { edit, audience, delete, hidePost, hideAuthor, report }

class _OptionsMenu extends StatelessWidget {
  const _OptionsMenu({required this.items});

  final List<(IconData, String, _PostAction)> items;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, (icon, label, action)) in items.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpace.s2),
              child: Material(
                color: AppColors.surface,
                elevation: AppElevation.dialog,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  // Chạm hai lần liền không được đóng luôn màn bên dưới.
                  onTap: () {
                    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop(action);
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, 18, AppSpace.s1),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.surfaceVariant,
                            child: Icon(
                              icon,
                              size: AppMetrics.icon,
                              color: action == _PostAction.delete ? AppColors.error : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpace.s3),
                          Flexible(
                            child: Text(
                              label,
                              style: AppTypography.bodyMd.copyWith(
                                fontWeight: FontWeight.w600,
                                color: action == _PostAction.delete ? AppColors.error : AppColors.textPrimary,
                              ),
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

/// Chú thích nhỏ có mũi nhọn chỉ xuống nút.
class _Tip extends StatelessWidget {
  const _Tip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ink = AppOverlay.photoInk;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: 18,
          bottom: 1,
          child: Transform.rotate(angle: 0.785398, child: ColoredBox(color: ink, child: const SizedBox.square(dimension: 12))),
        ),
        Container(
          margin: const EdgeInsets.only(right: AppSpace.s2, bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(12)),
          child: Semantics(
            liveRegion: true,
            child: Text(text, style: AppTypography.label.copyWith(color: AppOverlay.photoWhite)),
          ),
        ),
      ],
    );
  }
}
