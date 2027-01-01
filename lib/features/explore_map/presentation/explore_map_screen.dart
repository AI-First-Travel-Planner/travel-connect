import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/map/app_map.dart';
import '../../../core/models/models.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/feed_controller.dart';
import '../../../core/shared/community/state/my_following_count.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../../../core/shared/saved/domain/saved_models.dart';
import '../../../core/shared/saved/state/saved_controller.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../../tour/presentation/tour_list_screen.dart';
import '../../tour/presentation/widgets/tour_widgets.dart';
import '../../tour/state/tour_controllers.dart';
import '../domain/explore_layers.dart';
import '../domain/explore_place.dart';
import '../state/explore_city_controller.dart';
import '../state/explore_map_controller.dart';
import 'widgets/explore_city_sheet.dart';
import 'widgets/explore_map_sheet.dart';
import 'widgets/explore_place_card.dart';
import 'widgets/explore_sample_layers.dart';
import 'widgets/explore_tour_grid.dart';
import 'widgets/explore_trip_layers.dart';

/// `place-api` và `tour-api` báo điểm đến không còn.
const _destinationNotFound = {'PLACE_DESTINATION_NOT_FOUND', 'TRIP_DESTINATION_NOT_FOUND'};

const double _gap = AppSpace.s2;
const double _barHeight = AppSize.touchMin;
const double _cityShare = 0.45;

/// Phần màn tấm dưới chiếm khi thu gọn (export RD-02).
const double _collapsedShare = 0.42;

/// Trạng thái lỗi, rỗng có nhân vật, câu và nút: cần cao hơn để thấy nút "Thử lại".
const double _stateHeight = 380;

/// Vùng bản đồ luôn còn thấy khi tấm thu gọn, và khi tấm mở rộng.
const double _minMapCollapsed = 96;
const double _minMapExpanded = 24;

/// Phần đổi theo lớp: nội dung tấm dưới và ghim, kèm việc khi chạm ghim. [isList] là có danh sách để cuộn, không phải
/// trạng thái tải, lỗi, rỗng. [isPending] là chưa biết lớp có ghim nào.
typedef _LayerView = ({Widget child, bool isList, bool isPending, List<({MapPin pin, VoidCallback onTap})> pins});

_LayerView _stateView(Widget child, {bool isPending = false}) =>
    (child: child, isList: false, isPending: isPending, pins: const []);

/// RD-02 · Bản đồ khám phá (FR-KP-66): ghim và nơi của một thành phố theo lớp, dữ liệu máy chủ. Riêng Sự kiện
/// là dữ liệu mẫu; Sự kiện, Tour & vé chỉ có ở bản dev và staging (TASK-164).
/// Mọi quy tắc nhà cung cấp bản đồ ở TASK-031.
class ExploreMapScreen extends ConsumerStatefulWidget {
  const ExploreMapScreen({super.key, required this.source});

  /// Nguồn chuyến của phiên, khoá của `tripListControllerProvider`.
  final LocalTripSource source;

  @override
  ConsumerState<ExploreMapScreen> createState() => _ExploreMapScreenState();
}

class _ExploreMapScreenState extends ConsumerState<ExploreMapScreen> {
  ExploreLayer _layer = ExploreLayer.recommended;
  ExploreEventFilter _eventFilter = ExploreEventFilter.all;
  bool _expanded = false;
  int _reloadCount = 0;

  AppMapController? _map;
  MapInsets _insets = MapInsets.zero;
  List<MapLatLng> _points = const [];

  bool _fitPending = false;

  /// Thành phố mà bản đồ đang canh khung theo.
  String? _framedCityId;

  @override
  void initState() {
    super.initState();
    // Danh sách đã lưu dùng chung không tự tải lại sau khi lỗi (TASK-134 §4).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reloadFailedSaved();
    });
  }

  void _reloadFailedSaved() {
    final saved = ref.read(savedPlacesProvider);
    if (saved.hasError && !saved.isLoading) ref.invalidate(savedPlacesProvider);
  }

  void _selectLayer(ExploreLayer layer) {
    setState(() {
      _layer = layer;
      _eventFilter = ExploreEventFilter.all;
      _expanded = false;
    });
    _scheduleFit();
  }

  void _onReady(AppMapController controller) {
    // Bản đồ vừa dựng đang ở khung mặc định, chưa theo thành phố nào.
    setState(() {
      _map = controller;
      _framedCityId = null;
    });
    _scheduleFit();
  }

  /// Sau khung hình: `_insets` và `_points` lúc đó mới đúng với nội dung vừa dựng. Lớp không có ghim thì giữ khung cũ.
  void _scheduleFit() {
    if (_fitPending) return;
    _fitPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fitPending = false;
      final map = _map;
      if (!mounted || map == null || _points.isEmpty) return;
      _framedCityId = ref.read(exploreCityControllerProvider(widget.source)).value?.id;
      unawaited(map.fitAll(framePoints(_points), _insets));
    });
  }

  void _retryCatalog() {
    setState(() => _reloadCount++);
    ref.invalidate(destinationCatalogProvider);
    _reloadFailedSaved();
  }

  /// Điểm đến không còn: danh mục đang giữ đã cũ.
  void _dropStaleCatalog(Object error) {
    if (error is ApiFailure && _destinationNotFound.contains(error.code)) ref.invalidate(destinationCatalogProvider);
  }

  void _retryPlaces(String destinationId, Object error) {
    _dropStaleCatalog(error);
    for (final kind in ExplorePlaceKind.values) {
      final provider = explorePlacesProvider((destinationId: destinationId, kind: kind));
      if (ref.read(provider).hasError) ref.invalidate(provider);
    }
    _reloadFailedSaved();
    setState(() => _reloadCount++);
  }

  void _openPlace(ExplorePlace place) =>
      ref.read(communityNavigatorProvider).openPlace(context, placeId: place.id, name: place.name);

  /// Nơi có toạ độ của mọi loại, để đưa bản đồ về thành phố vừa mở khi lớp đang xem không có ghim nào.
  List<MapLatLng> _cityPoints(String destinationId) => [
    for (final kind in ExplorePlaceKind.values)
      for (final p in ref.watch(explorePlacesProvider((destinationId: destinationId, kind: kind))).value ??
          const <ExplorePlace>[])
        ?p.position,
  ];

  /// Đổi thành phố giữ lớp đang xem; ghim mới về thì `build` tự canh lại khung.
  Future<void> _changeCity(Destination current) async {
    final city = await showExploreCitySheet(context, current: current, onRetry: _reloadFailedSaved);
    if (city == null || !mounted) return;
    ref.read(exploreCityControllerProvider(widget.source).notifier).select(city);
    setState(() {
      _eventFilter = ExploreEventFilter.all;
      _expanded = false;
    });
  }

  void _plan(Destination city) =>
      ref.read(communityNavigatorProvider).openHomeWithPrompt(context, '${city.name}, ');

  void _snack(String text, {VoidCallback? onUndo}) {
    if (mounted) showCommunitySnack(context, text, onUndo: onUndo);
  }

  /// Lưu, bỏ lưu ngay trên thẻ; Hoàn tác bỏ lưu gửi lại ghi chú cũ, như RD-06 (TASK-148).
  Future<void> _toggleSave(ExplorePlace place) async {
    final saved = ref.read(savedPlacesProvider).value;
    // Nút chỉ khoá từ khung hình sau: chạm lần hai trong cùng khung hình thì bỏ qua.
    if (saved == null || saved.isBusy(place.id)) return;
    final existing = saved.of(place.id);
    final notifier = ref.read(savedPlacesProvider.notifier);
    final target = existing ?? _savedPlaceOf(place);
    Future<void> undo(Future<Failure?> action) async {
      final failure = await action;
      if (failure != null && mounted) _snack(communityFailureText(context, failure));
    }

    final failure = existing == null ? await notifier.save(target) : await notifier.remove(place.id);
    if (!mounted) return;
    if (failure != null) return _snack(communityFailureText(context, failure));
    if (existing == null) {
      _snack(context.l10n.exploreMapPlaceSaved(place.name), onUndo: () => undo(notifier.remove(place.id)));
    } else {
      _snack(context.l10n.exploreMapPlaceUnsaved, onUndo: () => undo(notifier.save(target, note: existing.note)));
    }
  }

  /// Nghe cả hai loại nơi ở mọi lớp, để đổi lớp không gọi lại.
  AsyncValue<ExploreLayerContent>? _watchContent(String destinationId) {
    AsyncValue<List<ExplorePlace>> places(ExplorePlaceKind kind) =>
        ref.watch(explorePlacesProvider((destinationId: destinationId, kind: kind)));
    return exploreLayerContent(_layer, places(ExplorePlaceKind.attraction), places(ExplorePlaceKind.dining));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cityState = ref.watch(exploreCityControllerProvider(widget.source));
    final city = cityState.value;
    // Tải ngay khi mở màn để dấu trang ở mọi lớp biết trạng thái lưu.
    final saved = ref.watch(savedPlacesProvider).value;
    final sample = ref.watch(exploreSampleLayersProvider);
    final view = _view(l10n, cityState, sample, saved);
    final pins = view.pins;

    // Rỗng, tải lỗi hoặc lớp không ghim gì; đang tải thì chờ.
    final noPins = city != null && !view.isPending && pins.isEmpty;
    final points = noPins && city.id != _framedCityId
        ? _cityPoints(city.id!)
        : [for (final p in pins) p.pin.position];
    if (!_samePoints(points, _points)) {
      _points = points;
      _scheduleFit();
    }

    final media = MediaQuery.of(context);
    final topSpace = media.padding.top + _gap + _barHeight + (city == null ? 0 : _gap + AppSize.touchMin) + _gap;
    final room = media.size.height - topSpace;
    final wanted = media.size.height * _collapsedShare + media.padding.bottom;
    final collapsed = math.min(view.isList ? wanted : math.max(wanted, _stateHeight), room - _minMapCollapsed);
    _insets = MapInsets(top: topSpace, bottom: collapsed);

    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      // Bàn phím chỉ mở ở tấm Đổi thành phố, không co bản đồ phía sau.
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: AppMap(
              pins: [for (final p in pins) p.pin],
              routes: const [],
              insets: _insets,
              reloadCount: _reloadCount,
              dark: Theme.of(context).brightness == Brightness.dark,
              onPinTap: (id) => pins.where((p) => p.pin.id == id).firstOrNull?.onTap(),
              onReady: _onReady,
            ),
          ),
          Positioned(
            top: media.padding.top + _gap,
            left: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  city: city?.name,
                  onCity: city == null ? null : () => _changeCity(city),
                  onSearch: () => ref.read(communityNavigatorProvider).openSearch(context),
                ),
                if (city != null) ...[
                  const SizedBox(height: _gap),
                  _LayerTabs(
                    layers: [
                      for (final layer in ExploreLayer.values)
                        if (sample != null || !layer.needsSample) layer,
                    ],
                    selected: _layer,
                    onSelect: _selectLayer,
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ExploreMapSheet(
              key: const ValueKey('explore-map-sheet'),
              collapsedHeight: collapsed,
              expandedHeight: math.max(collapsed, room - _minMapExpanded),
              expanded: _expanded,
              onExpandedChanged: (value) => setState(() => _expanded = value),
              child: view.child,
            ),
          ),
        ],
      ),
    );
  }

  static bool _samePoints(List<MapLatLng> a, List<MapLatLng> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  MapPin _pin(String id, MapLatLng position, String title, IconData icon) =>
      MapPin(id: id, position: position, label: '', title: title, colorIndex: _layer.colorIndex, icon: icon);

  _LayerView _view(
    AppLocalizations l10n,
    AsyncValue<Destination?> cityState,
    ExploreSampleLayers? sample,
    SavedPlaces? saved,
  ) {
    final city = cityState.value;
    if (city == null) {
      if (cityState.isLoading) return _stateView(const StateView.loading(), isPending: true);
      // Danh mục rỗng: máy chủ không có điểm đến nào, coi như lỗi để có Thử lại.
      return _stateView(StateView.failure(cityState.error ?? const ServerFailure(), onRetry: _retryCatalog));
    }
    final content = _watchContent(city.id!);
    if (content != null) return _placesView(l10n, city, content, saved, hasEvents: sample != null);
    return switch (_layer) {
      ExploreLayer.events => _eventsView(l10n, city, sample?.events(city.name) ?? const []),
      ExploreLayer.tours => _toursView(l10n, city),
      _ => _tripsView(l10n, city),
    };
  }

  _LayerView _placesView(
    AppLocalizations l10n,
    Destination city,
    AsyncValue<ExploreLayerContent> content,
    SavedPlaces? saved, {
    required bool hasEvents,
  }) {
    if (content.isLoading) return _stateView(const StateView.loading(), isPending: true);
    if (content.hasError) {
      return _stateView(StateView.failure(content.error!, onRetry: () => _retryPlaces(city.id!, content.error!)));
    }
    final data = content.requireValue;
    if (data.isEmpty) {
      return _stateView(
        ExploreEmptyView(
          title: _layer == ExploreLayer.dining
              ? l10n.exploreMapEmptyDining(city.name)
              : l10n.exploreMapEmptyAttractions(city.name),
          onPlan: () => _plan(city),
        ),
      );
    }
    return (
      isList: true,
      isPending: false,
      pins: [
        for (final p in data.pins)
          (pin: _pin(p.id, p.position!, p.name, explorePlaceIcon(p)), onTap: () => _openPlace(p)),
      ],
      child: _layer == ExploreLayer.recommended
          ? ExploreRecommendedView(
              key: ValueKey('recommended-${city.id}'),
              city: city.name,
              trip: ongoingTripAt(
                ref.watch(tripListControllerProvider(widget.source)).value?.items ?? const [],
                city.id!,
              ),
              content: data,
              hasEvents: hasEvents,
              saved: saved,
              onLayer: _selectLayer,
              onPlace: _openPlace,
              onToggleSave: _toggleSave,
              onTrip: (trip) => ref.read(communityNavigatorProvider).openTripSummary(context, trip),
              onPlan: () => _plan(city),
            )
          : ExplorePlaceGrid(
              key: ValueKey('${_layer.name}-${city.id}'),
              title: l10n.exploreMapAround(_layerName(l10n, _layer), city.name),
              places: data.cards,
              saved: saved,
              onPlace: _openPlace,
              onToggleSave: _toggleSave,
            ),
    );
  }

  /// Bạn bè và Lịch trình: chuyến công khai đi qua thành phố, đọc từ bảng tin. Chuyến không có toạ độ nên không có ghim.
  _LayerView _tripsView(AppLocalizations l10n, Destination city) {
    final isFriends = _layer == ExploreLayer.friends;
    final query = (tab: isFriends ? FeedTab.following : FeedTab.forYou, destinationId: city.id);
    final feed = ref.watch(feedControllerProvider(query));
    final data = feed.value;
    if (data == null) {
      if (feed.isLoading) return _stateView(const StateView.loading());
      return _stateView(
        StateView.failure(
          feed.error!,
          onRetry: () {
            ref.invalidate(feedControllerProvider(query));
            setState(() => _reloadCount++);
          },
        ),
      );
    }

    final interactions = ref.watch(communityInteractionsProvider);
    // Bảng tin có cả bài check-in; hai lớp này chỉ hiện chuyến.
    final trips = [
      for (final post in data.items)
        if (post is SharedTripPost && interactions.isVisible(post)) post.trip,
    ];
    final isComplete = data.items.length >= data.total;
    final title = l10n.exploreMapAt(l10n.exploreMapLayerItineraries, city.name);
    if (trips.isEmpty && isComplete) {
      if (isFriends) return _noFriendTripsView(l10n, city);
      return _stateView(
        ExploreEmptyView(
          heading: title,
          title: l10n.exploreMapEmptyItineraries(city.name),
          onPlan: () => _plan(city),
        ),
      );
    }

    final key = ValueKey('${_layer.name}-${city.id}');
    final footer = ExploreTripsFooter(
      feed: data,
      onLoadMore: () => ref.read(feedControllerProvider(query).notifier).loadMore(),
    );
    void open(SharedTripSummary trip) => ref.read(communityNavigatorProvider).openSharedTrip(context, trip.id);
    return (
      isList: true,
      isPending: false,
      pins: const [],
      child: isFriends
          ? ExploreFriendList(
              key: key,
              city: city.name,
              trips: trips,
              isComplete: isComplete,
              onTrip: open,
              footer: footer,
            )
          : ExploreTripGrid(key: key, title: title, trips: trips, onTrip: open, footer: footer),
    );
  }

  /// Lớp Bạn bè rỗng: chưa theo dõi ai (RD-02b), hoặc có mà chưa ai chia sẻ chuyến ở đây. Không đọc được số người đang
  /// theo dõi thì không nói là chưa theo dõi ai.
  _LayerView _noFriendTripsView(AppLocalizations l10n, Destination city) {
    final following = ref.watch(myFollowingCountProvider);
    if (following.isLoading && !following.hasValue) return _stateView(const StateView.loading());
    final isNone = following.value == 0;
    return _stateView(
      ExploreEmptyView.friends(
        heading: l10n.exploreMapLayerFriends,
        title: isNone ? l10n.exploreMapFriendsNoneTitle : l10n.exploreMapFriendsEmptyTitle(city.name),
        body: isNone ? l10n.exploreMapFriendsNoneBody : l10n.exploreMapFriendsEmptyBody,
        onFind: () => ref.read(communityNavigatorProvider).openSearch(context),
      ),
    );
  }

  _LayerView _eventsView(AppLocalizations l10n, Destination city, List<ExploreEvent> events) {
    final now = ref.watch(exploreClockProvider)();
    final total = filterEvents(events, ExploreEventFilter.all, now).length;
    if (total == 0) {
      return _stateView(
        ExploreEmptyView(
          heading: l10n.exploreMapAt(l10n.exploreMapLayerEvents, city.name),
          title: l10n.exploreMapEmptyEvents(city.name),
          onPlan: () => _plan(city),
        ),
      );
    }
    final shown = filterEvents(events, _eventFilter, now);
    void open(ExploreEvent event) => ref.read(communityNavigatorProvider).openEvent(context, event.id);
    return (
      isList: true,
      isPending: false,
      pins: [
        for (final event in shown)
          if (event.position case final position?)
            (pin: _pin(event.id, position, event.name, AppIcons.confetti), onTap: () => open(event)),
      ],
      child: ExploreEventList(
        key: ValueKey('events-${city.id}'),
        city: city.name,
        total: total,
        events: shown,
        filter: _eventFilter,
        now: now,
        onFilter: (filter) => setState(() => _eventFilter = filter),
        onEvent: open,
      ),
    );
  }

  /// Tour của thành phố theo `tour-api.md` §2.1, trang đầu. Contract không có toạ độ nên không có ghim.
  _LayerView _toursView(AppLocalizations l10n, Destination city) {
    final title = l10n.exploreMapAt(l10n.exploreMapLayerTours, city.name);
    final provider = tourListProvider((destinationId: city.id!, q: null));
    final value = ref.watch(provider);
    final list = value.value;
    if (list == null) {
      if (value.isLoading) return _stateView(const StateView.loading());
      return _stateView(
        tourFailure(
          context,
          value.error!,
          onRetry: () {
            _dropStaleCatalog(value.error!);
            ref.invalidate(provider);
            setState(() => _reloadCount++);
          },
        ),
      );
    }
    if (list.items.isEmpty) {
      return _stateView(
        ExploreEmptyView(heading: title, title: l10n.exploreMapEmptyTours(city.name), onPlan: () => _plan(city)),
      );
    }
    return (
      isList: true,
      isPending: false,
      pins: const [],
      child: ExploreTourGrid(
        key: ValueKey('tours-${city.id}'),
        title: title,
        tours: list.items,
        onTour: (tour) => ref.read(communityNavigatorProvider).openTour(context, tour.id),
        onSeeAll: list.hasMore
            ? () => openTourList(
                context,
                destinations: [(id: city.id!, name: city.name)],
                initialDestinationId: city.id!,
              )
            : null,
      ),
    );
  }
}

/// [ExplorePlace] theo hình dạng `SavedPlace` dùng chung, để Đã lưu có đủ tên và biểu tượng trước khi máy chủ trả.
SavedPlace _savedPlaceOf(ExplorePlace place) => SavedPlace(
  id: place.id,
  type: place.kind.wire,
  name: place.name,
  address: place.address,
  category: place.category,
  diningCategory: place.diningCategory,
  savedAt: DateTime.now().toUtc(),
);

String _layerName(AppLocalizations l10n, ExploreLayer layer) => switch (layer) {
  ExploreLayer.recommended => l10n.exploreMapLayerRecommended,
  ExploreLayer.attractions => l10n.exploreMapLayerAttractions,
  ExploreLayer.dining => l10n.exploreMapLayerDining,
  ExploreLayer.friends => l10n.exploreMapLayerFriends,
  ExploreLayer.events => l10n.exploreMapLayerEvents,
  ExploreLayer.tours => l10n.exploreMapLayerTours,
  ExploreLayer.itineraries => l10n.exploreMapLayerItineraries,
};

/// Thanh trên nổi: quay lại, nút tên thành phố mở tấm Đổi thành phố, ô "Tìm địa điểm" mở màn Tìm.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.city, required this.onCity, required this.onSearch});

  final String? city;
  final VoidCallback? onCity;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final radius = BorderRadius.circular(AppRadius.lg);
    Widget pill({Key? key, required Widget child, VoidCallback? onTap, double inset = AppSpace.s4}) => Material(
      key: key,
      color: AppColors.surface,
      elevation: AppElevation.card,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: _barHeight),
          padding: EdgeInsets.symmetric(horizontal: inset),
          // `widthFactor`: khung ôm vừa chữ khi cha không ép bề rộng.
          child: Align(alignment: Alignment.centerLeft, widthFactor: 1, child: child),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
      child: SizedBox(
        height: _barHeight,
        child: Row(
          children: [
            Material(
              color: AppColors.surface,
              elevation: AppElevation.card,
              shape: const CircleBorder(),
              child: AppIconButton(
                icon: AppIcons.arrowLeft,
                label: l10n.mapBack,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            if (city != null) ...[
              // Tên lấy bề rộng của chữ, không quá nửa thanh; ô tìm lấy phần còn lại.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * _cityShare),
                child: Semantics(
                  button: true,
                  hint: l10n.exploreMapChangeCity,
                  child: pill(
                    key: const ValueKey('explore-map-city'),
                    onTap: onCity,
                    inset: AppSpace.s3,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            city!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpace.s1),
                        Icon(AppIcons.caretDown, size: 16, color: AppColors.textPrimary),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.s2),
            ],
            Expanded(
              child: Semantics(
                button: true,
                child: pill(
                  onTap: onSearch,
                  child: Row(
                    children: [
                      Icon(AppIcons.magnifyingGlass, size: 20, color: AppColors.textSecondary),
                      const SizedBox(width: AppSpace.s2),
                      Flexible(
                        child: Text(
                          l10n.exploreMapSearch,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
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
    );
  }
}

/// Hàng lớp vuốt ngang; `TabBar` tự cuộn lớp đang chọn vào giữa và đọc là tab đang chọn.
class _LayerTabs extends StatefulWidget {
  const _LayerTabs({required this.layers, required this.selected, required this.onSelect});

  /// Các lớp của bản chạy này, không đổi trong lúc mở màn.
  final List<ExploreLayer> layers;
  final ExploreLayer selected;
  final ValueChanged<ExploreLayer> onSelect;

  @override
  State<_LayerTabs> createState() => _LayerTabsState();
}

class _LayerTabsState extends State<_LayerTabs> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: widget.layers.length,
    initialIndex: widget.layers.indexOf(widget.selected),
    vsync: this,
  );

  static const _icons = {
    ExploreLayer.recommended: AppIcons.sparkle,
    ExploreLayer.attractions: AppIcons.bank,
    ExploreLayer.dining: AppIcons.forkKnife,
    ExploreLayer.friends: AppIcons.usersThree,
    ExploreLayer.events: AppIcons.confetti,
    ExploreLayer.tours: AppIcons.ticket,
    ExploreLayer.itineraries: AppIcons.mapTrifold,
  };

  @override
  void didUpdateWidget(_LayerTabs old) {
    super.didUpdateWidget(old);
    final index = widget.layers.indexOf(widget.selected);
    if (index != _tabs.index) _tabs.animateTo(index);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTypography.label.copyWith(fontWeight: FontWeight.w600);
    final radius = BorderRadius.circular(AppRadius.lg);
    return TabBar(
      controller: _tabs,
      onTap: (i) => widget.onSelect(widget.layers[i]),
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
      dividerHeight: 0,
      indicator: const BoxDecoration(),
      splashBorderRadius: radius,
      labelStyle: style,
      unselectedLabelStyle: style,
      tabs: [
        for (final layer in widget.layers)
          Tab(
            height: AppSize.touchMin,
            child: Center(
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                decoration: BoxDecoration(
                  color: layer == widget.selected ? AppColors.primary : AppColors.surface,
                  borderRadius: radius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_icons[layer], size: 20, color: _foreground(layer)),
                    const SizedBox(width: AppSpace.s2),
                    Text(_layerName(l10n, layer), style: style.copyWith(color: _foreground(layer))),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Color _foreground(ExploreLayer layer) =>
      layer == widget.selected ? AppColors.onPrimary : AppColors.textSecondary;
}
