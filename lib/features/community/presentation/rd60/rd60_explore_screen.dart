import 'package:flutter/material.dart';

import '../../../../app/app_state.dart';
import '../../../../app/shell/app_bottom_nav.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/utils/format.dart';
import '../../data/rd04_data.dart';
import '../../data/rd08_data.dart';
import '../../data/rd09_data.dart';
import '../../data/rd10_data.dart';
import '../rd02/rd02_map_screen.dart';
import '../rd03_list_screen.dart';
import '../rd08_profile_screen.dart';
import '../rd09_comments_sheet.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd50_models.dart';
import '../rd50/rd50_widgets.dart';
import '../rd09_style.dart';
import '../rd10_shared_trip_screen.dart';
import '../rd50/rd50_flow.dart';
import '../rd04/rd04_find_screen.dart';

class Rd60ExploreScreen extends StatefulWidget {
  const Rd60ExploreScreen({super.key, this.initialTab = 1});

  final int initialTab;

  @override
  State<Rd60ExploreScreen> createState() => _Rd60ExploreScreenState();
}

class _Rd60ExploreScreenState extends State<Rd60ExploreScreen> {
  int _tab = 1;
  late final PageController _pager = PageController(initialPage: widget.initialTab.clamp(0, 2));
  final Map<int, ScrollController> _scrolls = {
    0: ScrollController(),
    1: ScrollController(),
    2: ScrollController(),
  };
  final Map<String, bool> _translated = {};
  Rd60Popover? _popover;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, 2);
  }

  @override
  void dispose() {
    _pager.dispose();
    for (final c in _scrolls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _rememberTab(int index) {
    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    if (app != null) app.feedTab = index;
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _showToast(String message, {VoidCallback? onUndo}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: onUndo == null ? null : SnackBarAction(label: L10n.rd50Undo, onPressed: onUndo),
      ),
    );
  }

  void _goTab(int index) {
    _popover = null;
    if (index == _tab) {
      final c = _scrolls[index];
      if (c != null && c.hasClients) {
        c.animateTo(0, duration: AppMotion.base, curve: AppMotion.easeStandard);
      }
      _refresh();
      return;
    }
    _pager.animateToPage(
      index,
      duration: AppMotion.base,
      curve: AppMotion.easeStandard,
    );
    _rememberTab(index);
    setState(() => _tab = index);
  }

  void _openAuthor(String name) {
    if (name == Rd09Data.me.name) return;
    Rd08Flow.open(context: context, name: name, onChanged: _refresh);
  }

  void _openPost(String id) {
    final post = Rd09Data.postOf(id);
    if (post == null) return;
    Rd09Flow.openPost(context: context, postId: id, onChanged: _refresh);
  }

  void _openComments(String id) {
    Rd09Flow.openComments(context: context, postId: id, onChanged: _refresh);
  }

  void _openSend(String id) {
    Rd09FlowExtra.openSend(context: context, postId: id);
  }

  void _openSharedTrip(String id) {
    final offset = _scrolls[_tab]?.hasClients == true ? _scrolls[_tab]!.offset : 0.0;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd10SharedTripScreen(tripId: id, onChanged: _refresh),
      ),
    ).then((_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _scrolls[_tab];
        if (c != null && c.hasClients) {
          c.jumpTo(offset.clamp(0.0, c.position.maxScrollExtent));
        }
      });
    });
  }

  void _openFind() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const Rd04FindScreen()),
    ).then((_) => _refresh());
  }

  void _openMap() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const Rd02MapScreen()),
    ).then((_) => _refresh());
  }

  void _openCheckin() {
    Rd50Flow.open(context, onPublished: () {
      if (!mounted) return;
      _rememberTab(1);
      if (_pager.hasClients) _pager.jumpToPage(1);
      setState(() => _tab = 1);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final scroll = _scrolls[1]!;
        if (scroll.hasClients) scroll.jumpTo(0);
      });
    });
  }

  void _toggleFollow(String name) {
    Rd08Data.setFollowing(name, !Rd08Data.isFollowing(name));
    _refresh();
  }

  void _hideItem(String key, String author, {bool isAuthor = false}) {
    if (isAuthor) {
      Rd08Data.setMuted(author, muted: true);
      Rd60Data.muteAuthor(author, undo: false);
      _popover = null;
      _refresh();
      _showToast(L10n.rd60HideAuthorToast(author), onUndo: () {
        Rd08Data.setMuted(author, muted: false);
        Rd60Data.muteAuthor(author, undo: true);
        _refresh();
      });
      return;
    }
    final id = key.replaceFirst('post:', '').replaceFirst('trip:', '');
    final post = key.startsWith('post:') ? Rd09Data.postOf(id) : null;
    if (post != null) Rd09Data.hidden.add(post.id);
    if (key.startsWith('trip:')) Rd10Data.hideTrip(id, undo: false);
    Rd60Data.hide(key, undo: false);
    _popover = null;
    _refresh();
    _showToast(L10n.rd60HidePostToast, onUndo: () {
      if (post != null) Rd09Data.hidden.remove(post.id);
      if (key.startsWith('trip:')) Rd10Data.hideTrip(id, undo: true);
      Rd60Data.hide(key, undo: true);
      _refresh();
    });
  }

  void _reportItem(String key, String author) {
    final post = Rd09Data.postOf(key.replaceFirst('post:', ''));
    _popover = null;
    if (post != null) {
      Rd09Flow.openReportPost(context: context, post: post, onChanged: _refresh);
    } else {
      final trip = Rd10Data.of(key.replaceFirst('trip:', ''));
      if (trip != null) Rd10Data.reported.add(trip.id);
      _refresh();
      _showToast(L10n.rd09ReportedToast);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [Rd60Data.city, L10n.rd09ForYou, L10n.rd09Friends];
    return Scaffold(
      bottomNavigationBar: AppBottomNav(
        index: 1,
        onSelect: (i) {
          if (i == 3) {
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Rd03ListScreen()));
          } else if (i != 1) {
            Navigator.of(context).pop();
          }
        },
        onCreate: _openCheckin,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s4, AppSpace.s1, AppSpace.s1),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _openMap,
                        tooltip: L10n.rd09Map,
                        icon: Icon(Icons.map_outlined, color: AppColors.textPrimary),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < tabs.length; i++)
                              Expanded(
                                flex: i == 1 ? 44 : i == 0 ? 32 : 24,
                                child: Semantics(
                                button: true,
                                selected: _tab == i,
                                child: Material(
                                  color: AppOverlay.transparent,
                                  child: InkWell(
                                    onTap: () => _goTab(i),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              tabs[i],
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.bodyMd.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: _tab == i ? AppColors.textPrimary : AppColors.textMuted,
                                              ),
                                            ),
                                            const SizedBox(height: AppSpace.s1),
                                            Container(
                                              width: 28,
                                              height: 3,
                                              decoration: BoxDecoration(
                                                color: _tab == i ? AppColors.textPrimary : AppOverlay.transparent,
                                                borderRadius: BorderRadius.circular(2),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _openFind,
                        tooltip: L10n.rd09Search,
                        icon: Icon(Icons.search, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pager,
                    onPageChanged: (i) {
                      _rememberTab(i);
                      setState(() => _tab = i);
                    },
                    children: [
                      for (var i = 0; i < 3; i++)
                        _FeedPage(
                          tab: i,
                          controller: _scrolls[i]!,
                          onRefresh: _refresh,
                          onOpenPost: _openPost,
                          onOpenComments: _openComments,
                          onOpenSend: _openSend,
                          onOpenSharedTrip: _openSharedTrip,
                          onOpenAuthor: _openAuthor,
                          onFollow: _toggleFollow,
                          onTranslate: (id) => setState(() => _translated[id] = !(_translated[id] ?? false)),
                          translated: _translated,
                          onMore: (key, author, anchor, kind) => setState(() {
                            _popover = Rd60Popover(key: key, author: author, anchor: anchor, kind: kind);
                          }),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_popover != null)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _popover = null),
                child: Container(
                  color: AppColors.textPrimary.withValues(alpha: 0.56),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: _buildPopover(_popover!),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPopover(Rd60Popover p) {
    final anchor = p.anchor;
    final height = MediaQuery.sizeOf(context).height;
    final top = (anchor.top > height * 0.6 ? anchor.top - 176 : anchor.top)
        .clamp(0.0, (height - 280).clamp(0.0, height)).toDouble();
    return Padding(
      padding: EdgeInsets.only(right: anchor.right, top: top),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: AppShadows.dialog,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _popoverButton(
              icon: Icons.visibility_off_outlined,
              label: p.kind == Rd60PopoverKind.mute
                  ? L10n.rd09HideAuthor(p.author)
                  : L10n.rd09HidePost,
              onTap: () => _hideItem(p.key, p.author),
            ),
            const SizedBox(height: AppSpace.s2),
            _popoverButton(
              icon: Icons.person_remove_outlined,
              label: L10n.rd09HideAuthor(p.author),
              onTap: () => _hideItem(p.key, p.author, isAuthor: true),
            ),
            const SizedBox(height: AppSpace.s2),
            _popoverButton(
              icon: Icons.flag_outlined,
              label: L10n.rd09Report,
              onTap: () => _reportItem(p.key, p.author),
            ),
          ],
        ),
      ),
    );
  }

  Widget _popoverButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) =>
      Semantics(
        button: true,
        label: label,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s1, AppSpace.s1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text(label, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary))),
                    const SizedBox(width: AppSpace.s2),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                      ),
                      child: Center(child: Icon(icon, size: 20, color: AppColors.textPrimary)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

enum Rd60PopoverKind { post, mute }

class Rd60Popover {
  const Rd60Popover({
    required this.key,
    required this.author,
    required this.anchor,
    required this.kind,
  });

  final String key;
  final String author;
  final Rd60Anchor anchor;
  final Rd60PopoverKind kind;
}

class Rd60Anchor {
  const Rd60Anchor({required this.top, required this.right});

  final double top;
  final double right;
}

class _FeedPage extends StatefulWidget {
  const _FeedPage({
    required this.tab,
    required this.controller,
    required this.onRefresh,
    required this.onOpenPost,
    required this.onOpenComments,
    required this.onOpenSend,
    required this.onOpenSharedTrip,
    required this.onOpenAuthor,
    required this.onFollow,
    required this.onTranslate,
    required this.translated,
    required this.onMore,
  });

  final int tab;
  final ScrollController controller;
  final VoidCallback onRefresh;
  final ValueChanged<String> onOpenPost;
  final ValueChanged<String> onOpenComments;
  final ValueChanged<String> onOpenSend;
  final ValueChanged<String> onOpenSharedTrip;
  final ValueChanged<String> onOpenAuthor;
  final ValueChanged<String> onFollow;
  final ValueChanged<String> onTranslate;
  final Map<String, bool> translated;
  final void Function(String key, String author, Rd60Anchor anchor, Rd60PopoverKind kind) onMore;

  @override
  State<_FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<_FeedPage> with AutomaticKeepAliveClientMixin {
  OverlayEntry? _tip;
  final Map<String, int> _photoIndex = {};

  @override
  bool get wantKeepAlive => true;

  void _toggle(Set<String> values, String id) {
    if (!values.remove(id)) values.add(id);
    widget.onRefresh();
  }

  void _dismissTip() {
    final entry = _tip;
    _tip = null;
    entry?.remove();
    entry?.dispose();
  }

  @override
  void dispose() {
    _dismissTip();
    super.dispose();
  }

  void _showLocationTip(BuildContext context, bool verified) {
    final overlay = Overlay.of(context);
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final pos = box.localToGlobal(Offset.zero);
    _dismissTip();
    final height = MediaQuery.sizeOf(context).height;
    final tip = OverlayEntry(
      builder: (_) => Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _dismissTip,
          child: Stack(
            children: [
              Positioned(
                left: AppSpace.s3,
                right: AppSpace.s3,
                top: (pos.dy - 44).clamp(0.0, (height - 120).clamp(0.0, height)).toDouble(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    verified ? L10n.rd60LocationTipVerified : L10n.rd60LocationTipUnverified,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.background,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    _tip = tip;
    overlay.insert(tip);
  }

  void _showMore(String key, String author, BuildContext buttonContext, Rd60PopoverKind kind) {
    final box = buttonContext.findRenderObject() as RenderBox?;
    final screen = MediaQuery.sizeOf(buttonContext);
    final pos = box?.localToGlobal(Offset.zero) ?? Offset.zero;
    final size = box?.size ?? Size.zero;
    widget.onMore(
      key,
      author,
      Rd60Anchor(
        top: (pos.dy + size.height).clamp(AppSpace.s5, screen.height - AppSpace.s5),
        right: (screen.width - pos.dx - size.width).clamp(0.0, screen.width),
      ),
      kind,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final list = Rd60Data.feedFor(widget.tab);
    return RefreshIndicator(
      onRefresh: () async {
        widget.onRefresh();
      },
      child: list.isEmpty
          ? _empty()
          : ListView.builder(
              controller: widget.controller,
              padding: const EdgeInsets.only(top: AppSpace.s2),
              itemCount: list.length + 1,
              itemBuilder: (_, i) {
                if (i == list.length) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s6),
                    child: Text(
                      L10n.rd09End,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  );
                }
                final entry = list[i];
                final post = entry.post;
                final isMine = post != null && post.isMine;
                final author = Rd60Data.authorOf(entry);
                final key = entry.key;
                final sharedTrip = entry.trip;
                final id = post?.id ?? sharedTrip!.id;
                final likes = post == null ? Rd10Data.liked : Rd09Data.postLiked;
                final saves = post == null ? Rd10Data.saved : Rd09Data.saved;
                return _entryCard(
                  context: context,
                  key: key,
                  author: author,
                  isMine: isMine,
                  title: Rd60Data.titleOf(entry),
                  when: Rd60Data.whenOf(entry),
                  photo: Rd60Data.photoOf(entry),
                  photos: post?.shots.isNotEmpty == true
                      ? post!.shots.map((x) => x.photo).toList()
                      : sharedTrip?.pics ?? [Rd60Data.photoOf(entry)],
                  shots: post?.shots ?? const [],
                  frameDate: Rd50Data.frameDate(post?.checkinDraft?.dayOffset ?? 0),
                  richText: post?.checkinDraft?.text,
                  rating: post?.rating,
                  reviews: post?.reviews,
                  km: post?.km,
                  verified: post?.isVerified ?? true,
                  text: post?.text ?? sharedTrip?.text ?? '',
                  translation: sharedTrip?.vi ?? '',
                  cost: post?.cost,
                  likes: Rd60Data.likesOf(entry),
                  liked: likes.contains(id),
                  saved: saves.contains(id),
                  sharedTrip: sharedTrip,
                  translated: widget.translated[key] ?? false,
                  onAuthor: () => widget.onOpenAuthor(author),
                  onFollow: () => widget.onFollow(author),
                  onOpen: () {
                    if (post != null) {
                      widget.onOpenPost(post.id);
                    } else if (sharedTrip != null) {
                      widget.onOpenSharedTrip(sharedTrip.id);
                    }
                  },
                  onLike: () => _toggle(likes, id),
                  onComment: post == null ? null : () => widget.onOpenComments(post.id),
                  onSend: post == null ? null : () => widget.onOpenSend(post.id),
                  onSave: () => _toggle(saves, id),
                  onTranslate: () => widget.onTranslate(key),
                  onMore: (ctx, kind) {
                    if (post != null && post.isMine) {
                      Rd09Flow.openPostMenu(context: ctx, post: post, onChanged: widget.onRefresh);
                    } else {
                      _showMore(key, author, ctx, kind);
                    }
                  },

                  photoIndex: _photoIndex[key] ?? 0,
                  onPhotoIndex: (i) => setState(() => _photoIndex[key] = i),
                );
              },
            ),
    );
  }

  Widget _empty() {
    final title = widget.tab == 2 ? L10n.rd09EmptyFriendsTitle : L10n.rd09EmptyNearTitle;
    final body = widget.tab == 2
        ? L10n.rd09EmptyFriendsBody
        : widget.tab == 0
            ? L10n.rd09EmptyNearBody(Rd60Data.city)
            : L10n.rd09EmptyForYouBody;
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s5),
          child: Column(
            children: [
              const AppMascot(size: 132, mood: MascotMood.hi),
              const SizedBox(height: AppSpace.s3),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpace.s3),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _entryCard({
    required BuildContext context,
    required String key,
    required String author,
    required bool isMine,
    required String title,
    required String when,
    required String photo,
    required List<String> photos,
    required List<Rd50Photo> shots,
    required String frameDate,
    required Rd50RichText? richText,
    required String? rating,
    required String? reviews,
    required int? km,
    required bool verified,
    required String text,
    required String translation,
    required int? cost,
    required int likes,
    required bool liked,
    required bool saved,
    required Rd10SharedTrip? sharedTrip,
    required bool translated,
    required VoidCallback onAuthor,
    required VoidCallback onFollow,
    required VoidCallback onOpen,
    required VoidCallback onLike,
    required VoidCallback? onComment,
    required VoidCallback? onSend,
    required VoidCallback onSave,
    required VoidCallback onTranslate,
    required void Function(BuildContext ctx, Rd60PopoverKind kind) onMore,
    required int photoIndex,
    required ValueChanged<int> onPhotoIndex,
  }) {
    final following = Rd09Data.following.contains(author) || Rd10Data.following.contains(author);
    final showDots = photos.length > 1;
    return Padding(
      key: ValueKey(key),
      padding: const EdgeInsets.only(bottom: AppSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s1, AppSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: isMine ? null : onAuthor,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        Rd09Style.avatar(
                          Rd08Data.authorOf(author) ?? Rd09Author('', 'c', author),
                        ),
                        const SizedBox(width: AppSpace.s2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                author,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.body.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${sharedTrip == null ? '' : L10n.rd60SharedTripPrefix}$when',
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
                if (!isMine && author != Rd09Data.me.name)
                  AppButton(
                    label: following ? L10n.rd09Following : L10n.rd09Follow,
                    variant: following ? AppButtonVariant.tonal : AppButtonVariant.primary,
                    onPressed: onFollow,
                  ),
                Builder(
                  builder: (ctx) => IconButton(
                    onPressed: () => onMore(ctx, Rd60PopoverKind.post),
                    tooltip: L10n.rd04OptionsOf(author),
                    icon: Icon(Icons.more_horiz, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: SizedBox(
                height: 340,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      key: PageStorageKey((widget.tab, key, photos.length)),
                      physics: photos.length <= 1 ? const NeverScrollableScrollPhysics() : null,
                      itemCount: photos.length,
                      onPageChanged: onPhotoIndex,
                      itemBuilder: (_, i) {
                        final item = photos[i];
                        final shot = i < shots.length ? shots[i] : null;
                        return GestureDetector(
                          onTap: onOpen,
                          child: shot != null
                              ? Rd50PhotoView(
                                  shot: shot,
                                  placeName: title,
                                  date: frameDate,
                                  full: true,
                                  constrainFrame: false,
                                  showTag: shot.frame != 0,
                                )
                              : PlacePhoto(name: item),
                        );
                      },
                    ),
                    Positioned.fill(
                      child: IgnorePointer(child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: AppOverlay.scrim,
                            stops: const [0.0, 0.55, 1.0],
                          ),
                        ),
                      )),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: InkWell(
                        onTap: onOpen,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s2, AppSpace.s3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.titleSm.copyWith(
                                        color: AppColors.onPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (sharedTrip != null)
                                      Text(
                                        Rd60Data.tripMeta(sharedTrip),
                                        style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                                      )
                                    else
                                      Row(
                                        children: [
                                          if (rating != null && rating != '0.0') ...[
                                            Icon(Icons.star_rounded, size: 15, color: AppColors.warning),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                '$rating${reviews != null && reviews.isNotEmpty ? ' ($reviews)' : ''}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                          ],
                                          Flexible(
                                            child: Text(
                                              km == null ? '' : '$km km',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                              if (showDots)
                                Row(
                                  children: [
                                    for (var i = 0; i < photos.length; i++)
                                      Container(
                                        width: 7,
                                        height: 7,
                                        margin: const EdgeInsets.symmetric(horizontal: 3),
                                        decoration: BoxDecoration(
                                          color: i == photoIndex
                                              ? AppColors.onPrimary
                                              : AppColors.onPrimary.withValues(alpha: 0.5),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              Builder(
                                builder: (ctx) => IconButton(
                                  onPressed: () => _showLocationTip(ctx, verified),
                                  tooltip: verified ? L10n.rd60LocationTipVerified : L10n.rd60LocationTipUnverified,
                                  icon: Icon(
                                    verified ? Icons.verified_user_outlined : Icons.location_off_outlined,
                                    color: AppColors.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: AppSpace.s1, right: AppSpace.s2),
            child: Row(
              children: [
                Rd09Style.actionButton(
                  icon: liked ? Icons.favorite : Icons.favorite_border,
                  label: L10n.rd09Like,
                  semanticLabel: L10n.rd09Like,
                  onPressed: onLike,
                  selected: liked,
                  count: '${likes + (liked ? 1 : 0)}',
                ),
                if (onComment != null)
                  Rd09Style.actionButton(
                    icon: Icons.chat_bubble_outline,
                    label: L10n.rd09Comment,
                    semanticLabel: L10n.rd09Comment,
                    onPressed: onComment,
                    count: postCommentCount(key),
                  ),
                if (onSend != null)
                  Rd09Style.actionButton(
                    icon: Icons.send_outlined,
                    label: L10n.rd09SendFriend,
                    semanticLabel: L10n.rd09SendFriend,
                    onPressed: onSend,
                  ),
                const Spacer(),
                Rd09Style.actionButton(
                  icon: saved ? Icons.bookmark : Icons.bookmark_border,
                  label: L10n.rd09Save,
                  semanticLabel: L10n.rd09Save,
                  onPressed: onSave,
                  selected: saved,
                  selectedColorIsError: false,
                ),
              ],
            ),
          ),
          if (text.isNotEmpty || translation.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s1),
              child: richText != null ? Rd50RichTextView(text: richText) : Text(
                translated && translation.isNotEmpty ? translation : text,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
              ),
            ),
          if (cost != null && cost > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s1),
              child: Row(
                children: [
                  Icon(Icons.monetization_on_outlined, size: 18, color: AppColors.primary),
                  const SizedBox(width: AppSpace.s2),
                  Text(
                    L10n.rd50SpentLabel(money(cost)),
                    style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          if (translation.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: translated ? L10n.rd60ShowOriginal : L10n.rd60TranslateVi,
                variant: AppButtonVariant.text,
                onPressed: onTranslate,
              ),
            ),
        ],
      ),
    );
  }

  String? postCommentCount(String key) {
    final id = key.replaceFirst('post:', '');
    return Rd09Data.postOf(id) == null ? null : '${Rd09Data.commentCount(id)}';
  }
}

typedef Rd60Entry = ({String key, Rd09Post? post, Rd10SharedTrip? trip});
