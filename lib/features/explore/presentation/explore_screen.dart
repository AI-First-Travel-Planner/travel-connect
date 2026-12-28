import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/app_tab_bar.dart';
import '../../../app/shell/ask_la_ca_button.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/presentation/post_card.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/theme/app_spacing.dart' show AppMetrics;
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../state/feed_controller.dart';

/// Khám phá (RD-60): bảng tin ba tab nằm cạnh nhau, vuốt ngang để đổi.
/// Prototype: `spikes/design/man-60.js` (`SCREEN.explore`).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> with SingleTickerProviderStateMixin {
  static const _tabList = [FeedTab.nearby, FeedTab.forYou, FeedTab.following];
  static const _initial = 1;

  /// Bề ngang tối đa của tên thành phố ở tab đầu.
  static const double _cityWidth = 82;

  static const double _tabPadding = 5;

  late final TabController _tabs = TabController(length: _tabList.length, initialIndex: _initial, vsync: this)
    ..addListener(_onTabChanged);
  final _scrolls = [for (final _ in _tabList) ScrollController()];

  /// Tab đã đứng yên, để phân biệt chạm lại tab đang chọn với chạm sang tab khác.
  int _settled = _initial;

  void _onTabChanged() {
    if (!_tabs.indexIsChanging) _settled = _tabs.index;
  }

  void _onTap(int index) {
    final scroll = _scrolls[index];
    if (index != _settled || !scroll.hasClients) return;
    scroll.animateTo(0, duration: kTabScrollDuration, curve: Curves.easeOut);
  }

  /// Hệ số phóng chữ lớn nhất mà ba tab còn vừa [room]; không nhỏ hơn 1.
  double _maxTabScale(List<String> labels, TextStyle style, double room) {
    var text = 0.0;
    for (final (i, label) in labels.indexed) {
      final painter = TextPainter(text: TextSpan(text: label, style: style), textDirection: TextDirection.ltr)..layout();
      text += i == 0 && painter.width > _cityWidth ? _cityWidth : painter.width;
      painter.dispose();
    }
    final scale = (room - labels.length * _tabPadding * 2) / text;
    return scale < 1 ? 1 : scale;
  }

  @override
  void dispose() {
    _tabs.dispose();
    for (final scroll in _scrolls) {
      scroll.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final navigator = ref.read(communityNavigatorProvider);
    final labels = [l10n.exploreNearbyCity, l10n.exploreTabForYou, l10n.exploreTabFollowing];
    final labelStyle = AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.15);

    return Scaffold(
      backgroundColor: AppColors.background,
      // Thanh đáy nổi trên nội dung, cư xử như ở Trang cá nhân.
      extendBody: true,
      bottomNavigationBar: AppTabBar(
        index: 1,
        onSelect: (i) {
          if (i == 1) return;
          Navigator.of(context).pop();
        },
      ),
      floatingActionButton: const AskLaCaButton(),
      floatingActionButtonLocation: AskLaCaButton.location,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
              child: Row(
                children: [
                  AppIconButton(
                    icon: AppIcons.mapTrifold,
                    label: l10n.exploreMap,
                    onPressed: () => navigator.openExploreMap(context),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Chữ tab chỉ phóng tới mức ba tab còn nằm đủ, không để tab đầu bị cắt ở cỡ chữ lớn.
                        final scaler = MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: _maxTabScale(labels, labelStyle, constraints.maxWidth));
                        return MediaQuery(
                          data: MediaQuery.of(context).copyWith(textScaler: scaler),
                          child: TabBar(
                            controller: _tabs,
                            onTap: _onTap,
                            isScrollable: true,
                            tabAlignment: TabAlignment.center,
                            padding: EdgeInsets.zero,
                            labelPadding: const EdgeInsets.symmetric(horizontal: _tabPadding),
                            labelColor: AppColors.textPrimary,
                            unselectedLabelColor: AppColors.textMuted,
                            labelStyle: labelStyle,
                            unselectedLabelStyle: labelStyle,
                            dividerHeight: 0,
                            indicatorSize: TabBarIndicatorSize.label,
                            indicator: _TabMark(AppColors.textPrimary),
                            tabs: [
                              for (final (i, label) in labels.indexed)
                                Tab(
                                  height: AppSize.touchMin,
                                  child: i == 0
                                      ? ConstrainedBox(
                                          constraints: BoxConstraints(maxWidth: scaler.scale(_cityWidth)),
                                          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                                        )
                                      : Text(label),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  AppIconButton(
                    icon: AppIcons.magnifyingGlass,
                    label: l10n.exploreSearch,
                    onPressed: () => navigator.openSearch(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [for (final (i, tab) in _tabList.indexed) _FeedPage(tab: tab, scroll: _scrolls[i])],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vạch ngắn dưới tab đang chọn; `TabBar` cho nó chạy theo tay khi vuốt.
class _TabMark extends Decoration {
  const _TabMark(this.color);

  final Color color;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _TabMarkPainter(color);
}

class _TabMarkPainter extends BoxPainter {
  _TabMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final area = offset & configuration.size!;
    final mark = Rect.fromLTWH(area.center.dx - 14, area.bottom - 8, 28, 3);
    canvas.drawRRect(RRect.fromRectAndRadius(mark, const Radius.circular(AppMetrics.pill)), Paint()..color = color);
  }
}

class _FeedPage extends ConsumerStatefulWidget {
  const _FeedPage({required this.tab, required this.scroll});

  final FeedTab tab;
  final ScrollController scroll;

  @override
  ConsumerState<_FeedPage> createState() => _FeedPageState();
}

/// Giữ trang sống khi sang tab khác để không mất vị trí cuộn.
class _FeedPageState extends ConsumerState<_FeedPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    final failure = await ref.read(feedControllerProvider(widget.tab).notifier).refresh();
    if (failure != null && mounted) showCommunitySnack(context, communityFailureText(context, failure));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final value = ref.watch(feedControllerProvider(widget.tab));
    // Chỉ dựng lại danh sách khi có bài bị ẩn hay hiện lại; thích, lưu do từng thẻ tự theo dõi.
    ref.watch(communityInteractionsProvider.select((s) => (s.hiddenPosts, s.hiddenAuthors, s.blocked)));
    // Máy chủ chưa có loại bảng tin này: Thử lại cũng vô ích.
    if (value.error is UnsupportedFailure && !value.isLoading) {
      return _EmptyView(body: context.l10n.communityUnsupported);
    }
    return AsyncStateView<FeedState>(
      value: value,
      skeleton: const _FeedSkeleton(),
      // Rỗng tính theo bài còn hiện và vẫn phải kéo tải lại được, nên tự xử lý trong [_list].
      isEmpty: (_) => false,
      onRetry: () => ref.invalidate(feedControllerProvider(widget.tab)),
      data: (feed) => RefreshIndicator(onRefresh: _refresh, child: _list(feed)),
    );
  }

  Widget _list(FeedState feed) {
    final interactions = ref.read(communityInteractionsProvider);
    final posts = feed.items.where(interactions.isVisible).toList();
    final hasMore = feed.items.length < feed.total;

    if (posts.isEmpty && !hasMore) {
      return CustomScrollView(
        key: ValueKey(widget.tab),
        controller: widget.scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [SliverFillRemaining(hasScrollBody: false, child: _emptyFor(widget.tab))],
      );
    }

    final index = {for (final (i, post) in posts.indexed) post.id: i};
    return ListView.builder(
      key: ValueKey(widget.tab),
      controller: widget.scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      // Chừa chỗ cho thanh đáy đang nổi trên danh sách.
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + AskLaCaButton.clearance),
      itemCount: posts.length + 1,
      findChildIndexCallback: (key) => key is ValueKey<String> ? index[key.value] : null,
      itemBuilder: (context, i) => i < posts.length
          ? PostCard(key: ValueKey(posts[i].id), post: posts[i])
          : _Footer(
              feed: feed,
              onLoadMore: () => ref.read(feedControllerProvider(widget.tab).notifier).loadMore(),
            ),
    );
  }

  Widget _emptyFor(FeedTab tab) {
    final l10n = context.l10n;
    return switch (tab) {
      FeedTab.nearby => _EmptyView(title: l10n.exploreEmptyTitle, body: l10n.exploreEmptyNearby(l10n.exploreNearbyCity)),
      FeedTab.forYou => _EmptyView(title: l10n.exploreEmptyTitle, body: l10n.exploreEmptyForYou),
      FeedTab.following => _EmptyView(title: l10n.exploreEmptyFollowingTitle, body: l10n.exploreEmptyFollowingBody),
    };
  }
}

/// Cuối bảng tin. Được dựng tức là người dùng đã gần tới đáy, lúc đó tải trang tiếp.
class _Footer extends StatelessWidget {
  const _Footer({required this.feed, required this.onLoadMore});

  final FeedState feed;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final Widget child;
    if (feed.moreFailure != null) {
      child = Column(
        children: [
          Text(l10n.exploreMoreFailed, textAlign: TextAlign.center, style: style),
          AppButton(label: l10n.stateRetry, variant: AppButtonVariant.text, onPressed: onLoadMore),
        ],
      );
    } else if (feed.items.length < feed.total) {
      if (!feed.loadingMore) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) onLoadMore();
        });
      }
      child = const Center(child: CircularProgressIndicator());
    } else {
      child = Text(l10n.exploreEnd, textAlign: TextAlign.center, style: style);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s4),
      child: child,
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({this.title, required this.body});

  final String? title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpace.s6,
          AppSpace.s5,
          AppSpace.s6,
          AppSpace.s5 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(child: AppMascot(size: 132, mood: MascotMood.hi)),
            const SizedBox(height: AppSpace.s4),
            if (title != null) ...[
              Text(title!, textAlign: TextAlign.center, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: AppSpace.s2),
            ],
            Text(body, textAlign: TextAlign.center, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// Khung xương theo hình thẻ bài: đầu bài, ảnh, hàng nút.
class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton();

  static Widget _block({double? width, required double height, double radius = AppRadius.sm}) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(radius)),
      );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const ValueKey('postCardSkeleton'),
      label: context.l10n.stateLoading,
      liveRegion: true,
      child: Column(
        children: [
          for (var i = 0; i < 2; i++)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _block(width: 44, height: 44, radius: 22),
                      const SizedBox(width: AppSpace.s3),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _block(width: 120, height: 16),
                          const SizedBox(height: AppSpace.s2),
                          _block(width: 88, height: 12),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s2),
                  _block(height: 340, radius: AppRadius.lg),
                  const SizedBox(height: AppSpace.s3),
                  _block(width: 180, height: 24),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
