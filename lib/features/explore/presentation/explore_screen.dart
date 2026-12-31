import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart' show AppTripSource;
import '../../../app/app_state.dart';
import '../../../app/shell/app_tab_bar.dart';
import '../../../app/shell/ask_la_ca_button.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/location/location_consent.dart';
import '../../../core/location/location_service.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/presentation/post_card.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/feed_controller.dart';
import '../../../core/shared/destinations/state/destination_photos_provider.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../core/theme/app_spacing.dart' show AppMetrics;
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/state_view.dart';
import '../state/nearby_target.dart';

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
    final tripSource = AppTripSource.of(AppScope.read(context));
    final nearby = ref.watch(nearbyTargetProvider(tripSource));
    // Tên thành phố chỉ hiện khi trang bên dưới đang hiện bài của thành phố đó, không hiện cùng trạng thái lỗi.
    final city = nearby.hasError && !nearby.isLoading ? null : nearby.value;
    final labels = [
      city is NearbyCity ? city.name : l10n.exploreTabNearby,
      l10n.exploreTabForYou,
      l10n.exploreTabFollowing,
    ];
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
                children: [
                  for (final (i, tab) in _tabList.indexed)
                    if (tab == FeedTab.nearby)
                      _NearbyPage(tabs: _tabs, scroll: _scrolls[i], source: tripSource)
                    else
                      _FeedPage(tab: tab, scroll: _scrolls[i]),
                ],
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

/// Tab đầu khi chưa có bảng tin theo vị trí (ADR-AP-04 mục 3): bài ở thành phố của chuyến đang đi, nút "Bật vị trí".
/// Chỉ xin quyền khi người dùng bấm nút; mở tab, vuốt sang hay quay lại app chỉ đọc quyền đang có.
class _NearbyPage extends ConsumerStatefulWidget {
  const _NearbyPage({required this.tabs, required this.scroll, required this.source});

  final TabController tabs;
  final ScrollController scroll;
  final LocalTripSource source;

  @override
  ConsumerState<_NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends ConsumerState<_NearbyPage> with AutomaticKeepAliveClientMixin {
  late final LocationService _location = ref.read(locationServiceProvider);
  late final AppLifecycleListener _lifecycle;

  /// `null` khi chưa đọc xong lần đầu.
  LocationAccess? _access;
  int _checks = 0;

  /// Tab đầu đang được chọn.
  late bool _shown;

  /// Từ lúc bấm "Bật vị trí" tới khi tấm giải thích đóng.
  bool _explaining = false;
  bool _requesting = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _shown = widget.tabs.index == 0;
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    widget.tabs.addListener(_onTabChanged);
    _checkLocation();
  }

  @override
  void dispose() {
    widget.tabs.removeListener(_onTabChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    final shown = widget.tabs.index == 0;
    if (shown && !_shown) _checkLocation();
    _shown = shown;
  }

  /// Hộp quyền bị hệ điều hành huỷ thì plugin không trả lời, nên về lại app là cho bấm lại (như RD-47).
  void _onResume() {
    _requesting = false;
    _checkLocation();
  }

  /// Đọc quyền, không hỏi quyền. Chỉ lần đọc mới nhất được hiện.
  Future<LocationAccess> _checkLocation() async {
    final check = ++_checks;
    final access = await _location.check();
    if (mounted && check == _checks) setState(() => _access = access);
    return access;
  }

  void _notice(String text, {SnackBarAction? action}) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(persist: false, content: Text(text), action: action));

  Future<void> _enableLocation() async {
    if (_explaining) return;
    _explaining = true;
    final access = await _checkLocation();
    // Đã sang màn khác trong lúc đọc quyền thì thôi, không mở tấm đè lên màn đó.
    if (mounted && access != LocationAccess.granted && (ModalRoute.of(context)?.isCurrent ?? true)) {
      await showAppSheet<void>(context: context, child: _LocationSheet(onContinue: _requestLocation));
    }
    _explaining = false;
  }

  Future<void> _requestLocation(BuildContext sheet) async {
    if (_requesting) return;
    _requesting = true;
    final access = await _location.request();
    _requesting = false;
    // Người dùng có thể đã tự đóng tấm; khi đó không đóng nhầm màn phía dưới.
    if (sheet.mounted && (ModalRoute.of(sheet)?.isCurrent ?? false)) Navigator.of(sheet).pop();
    if (!mounted) return;
    switch (access) {
      case LocationAccess.granted:
        _checkLocation();
        await _reload();
      case LocationAccess.denied:
        _notice(L10n.privacyLocationNotAllowed);
      case LocationAccess.serviceDisabled:
        _notice(L10n.privacyLocationServiceOff);
      case LocationAccess.deniedForever:
        // Plugin trả giá trị này ngay lúc vừa bị từ chối lần hai, nên không tự đẩy người dùng sang Cài đặt.
        _notice(
          L10n.privacyLocationNotAllowed,
          action: SnackBarAction(label: L10n.privacyLocationOpenSettings, onPressed: _openAppSettings),
        );
    }
  }

  Future<void> _openAppSettings() async {
    final opened = await _location.openAppSettings();
    if (!opened && mounted) _notice(L10n.privacyLocationNotAllowed);
  }

  /// Tải lại bảng tin của thành phố đang hiện; lỗi thì giữ bài đang có.
  Future<void> _reload() async {
    final target = ref.read(nearbyTargetProvider(widget.source)).value;
    if (target is! NearbyCity) return;
    final query = (tab: FeedTab.forYou, destinationId: target.destinationId);
    final failure = await ref.read(feedControllerProvider(query).notifier).refresh();
    if (failure != null && mounted) showCommunitySnack(context, communityFailureText(context, failure));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    ref.listen(locationConsentProvider, (_, _) => _checkLocation());
    return AsyncStateView<NearbyTarget>(
      value: ref.watch(nearbyTargetProvider(widget.source)),
      skeleton: const _FeedSkeleton(),
      isEmpty: (_) => false,
      onRetry: () => ref.invalidate(tripListControllerProvider(widget.source)),
      data: (target) => switch (target) {
        NearbyCity() => _FeedPage(
            tab: FeedTab.nearby,
            scroll: widget.scroll,
            city: target,
            header: _access == null || _access == LocationAccess.granted
                ? null
                : _TripCityNotice(city: target.name, onEnable: _enableLocation),
          ),
        NearbyNone() => switch (_access) {
            null => const StateView.loading(skeleton: _FeedSkeleton()),
            LocationAccess.granted => _EmptyView(body: l10n.communityUnsupported),
            // Thanh đáy nổi trên nội dung, không để nó che nút trên máy thấp.
            _ => Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
                child: StateView.empty(
                  message: l10n.exploreLocationEmpty,
                  actionLabel: l10n.exploreLocationEnable,
                  onAction: _enableLocation,
                ),
              ),
          },
      },
    );
  }
}

/// Dòng đầu bảng tin của thành phố khi chưa cho dùng vị trí.
class _TripCityNotice extends StatelessWidget {
  const _TripCityNotice({required this.city, required this.onEnable});

  final String city;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.exploreTripCity(city),
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
          ),
          AppButton(label: l10n.exploreLocationEnable, variant: AppButtonVariant.text, onPressed: onEnable),
        ],
      ),
    );
  }
}

/// Lời giải thích trước hộp quyền của hệ điều hành. [onContinue] nhận context của tấm để tự đóng tấm.
class _LocationSheet extends StatelessWidget {
  const _LocationSheet({required this.onContinue});

  final ValueChanged<BuildContext> onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.exploreLocationTitle, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpace.s2),
          Text(l10n.exploreLocationBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s3),
          AppButton(label: l10n.exploreLocationContinue, block: true, onPressed: () => onContinue(context)),
          const SizedBox(height: AppSpace.s2),
          AppButton(
            label: l10n.exploreLocationLater,
            variant: AppButtonVariant.text,
            block: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _FeedPage extends ConsumerStatefulWidget {
  const _FeedPage({required this.tab, required this.scroll, this.city, this.header});

  final FeedTab tab;
  final ScrollController scroll;

  /// Thành phố của tab đầu; hai tab kia không có.
  final NearbyCity? city;

  /// Dòng nằm trên bài đầu tiên, cuộn cùng danh sách.
  final Widget? header;

  /// Tab đầu đọc bảng tin chung lọc theo thành phố tới khi có bảng tin theo vị trí (TASK-162).
  FeedQuery get query => switch (city) {
        null => (tab: tab, destinationId: null),
        final city => (tab: FeedTab.forYou, destinationId: city.destinationId),
      };

  @override
  ConsumerState<_FeedPage> createState() => _FeedPageState();
}

/// Giữ trang sống khi sang tab khác để không mất vị trí cuộn.
class _FeedPageState extends ConsumerState<_FeedPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    // Trang đang nghe danh mục ảnh nên lượt lỗi trước không tự gọi lại.
    dropFailedDestinationPhotos(ProviderScope.containerOf(context, listen: false));
    final failure = await ref.read(feedControllerProvider(widget.query).notifier).refresh();
    if (failure != null && mounted) showCommunitySnack(context, communityFailureText(context, failure));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final value = ref.watch(feedControllerProvider(widget.query));
    // Chỉ dựng lại danh sách khi có bài bị ẩn hay hiện lại; thích, lưu do từng thẻ tự theo dõi.
    ref.watch(communityInteractionsProvider.select((s) => (s.hiddenPosts, s.hiddenAuthors, s.blocked)));
    // Giữ kết quả lỗi của danh mục ảnh theo trang: chỉ để thẻ nghe thì mỗi lần thẻ chuyến cuộn vào khung lại gọi máy chủ.
    if (value.value?.items.any((p) => p is SharedTripPost && p.photos.isEmpty) ?? false) {
      ref.listen(destinationPhotosProvider, (_, _) {});
    }
    // Máy chủ chưa có loại bảng tin này: Thử lại cũng vô ích.
    if (value.error is UnsupportedFailure && !value.isLoading) {
      return _EmptyView(body: context.l10n.communityUnsupported);
    }
    return AsyncStateView<FeedState>(
      value: value,
      skeleton: const _FeedSkeleton(),
      // Rỗng tính theo bài còn hiện và vẫn phải kéo tải lại được, nên tự xử lý trong [_list].
      isEmpty: (_) => false,
      onRetry: () => ref.invalidate(feedControllerProvider(widget.query)),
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
        slivers: [
          if (widget.header case final header?) SliverToBoxAdapter(child: header),
          SliverFillRemaining(hasScrollBody: false, child: _emptyFor(widget.tab)),
        ],
      );
    }

    final header = widget.header;
    final lead = header == null ? 0 : 1;
    final index = {for (final (i, post) in posts.indexed) post.id: i + lead};
    return ListView.builder(
      key: ValueKey(widget.tab),
      controller: widget.scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      // Chừa chỗ cho thanh đáy đang nổi trên danh sách.
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + AskLaCaButton.clearance),
      itemCount: lead + posts.length + 1,
      findChildIndexCallback: (key) => key is ValueKey<String> ? index[key.value] : null,
      itemBuilder: (context, i) {
        if (i < lead) return header;
        if (i - lead < posts.length) return PostCard(key: ValueKey(posts[i - lead].id), post: posts[i - lead]);
        return _Footer(
          feed: feed,
          onLoadMore: () => ref.read(feedControllerProvider(widget.query).notifier).loadMore(),
        );
      },
    );
  }

  Widget _emptyFor(FeedTab tab) {
    final l10n = context.l10n;
    return switch (tab) {
      FeedTab.nearby => _EmptyView(title: l10n.exploreEmptyTitle, body: l10n.exploreEmptyNearby(widget.city?.name ?? '')),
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
