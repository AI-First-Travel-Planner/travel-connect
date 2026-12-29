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
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/explore_place.dart';
import '../state/explore_map_controller.dart';
import 'widgets/explore_map_sheet.dart';
import 'widgets/explore_place_card.dart';

const _destinationNotFound = 'PLACE_DESTINATION_NOT_FOUND';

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

/// RD-02 · Bản đồ khám phá (FR-KP-66): ghim và nơi của một thành phố theo lớp, dữ liệu máy chủ.
/// Mọi quy tắc nhà cung cấp bản đồ ở TASK-031.
class ExploreMapScreen extends ConsumerStatefulWidget {
  const ExploreMapScreen({super.key});

  @override
  ConsumerState<ExploreMapScreen> createState() => _ExploreMapScreenState();
}

class _ExploreMapScreenState extends ConsumerState<ExploreMapScreen> {
  ExploreLayer _layer = ExploreLayer.recommended;
  bool _expanded = false;
  int _reloadCount = 0;

  AppMapController? _map;
  MapInsets _insets = MapInsets.zero;
  List<MapLatLng> _points = const [];

  bool _fitPending = false;

  void _selectLayer(ExploreLayer layer) {
    setState(() {
      _layer = layer;
      _expanded = false;
    });
    _scheduleFit();
  }

  void _onReady(AppMapController controller) {
    _map = controller;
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
      unawaited(map.fitAll(framePoints(_points), _insets));
    });
  }

  void _retryCatalog() {
    setState(() => _reloadCount++);
    ref.invalidate(destinationCatalogProvider);
  }

  void _retryPlaces(String destinationId, Object error) {
    // Điểm đến không còn: danh mục đang giữ đã cũ.
    if (error is ApiFailure && error.code == _destinationNotFound) ref.invalidate(destinationCatalogProvider);
    for (final kind in ExplorePlaceKind.values) {
      final provider = explorePlacesProvider((destinationId: destinationId, kind: kind));
      if (ref.read(provider).hasError) ref.invalidate(provider);
    }
    setState(() => _reloadCount++);
  }

  void _openPlace(ExplorePlace place) =>
      ref.read(communityNavigatorProvider).openPlace(context, placeId: place.id, name: place.name);

  AsyncValue<ExploreLayerContent> _watchContent(String destinationId) {
    AsyncValue<List<ExplorePlace>> places(ExplorePlaceKind kind) =>
        ref.watch(explorePlacesProvider((destinationId: destinationId, kind: kind)));
    return exploreLayerContent(_layer, places(ExplorePlaceKind.attraction), places(ExplorePlaceKind.dining));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = ref.watch(destinationCatalogProvider);
    final city = catalog.isLoading ? null : catalog.value?.where((d) => d.id != null).firstOrNull;
    final content = city == null ? null : _watchContent(city.id!);
    final pins = content?.value?.pins ?? const <ExplorePlace>[];

    final points = [for (final p in pins) p.position!];
    if (!_samePoints(points, _points)) {
      _points = points;
      _scheduleFit();
    }

    final media = MediaQuery.of(context);
    final topSpace = media.padding.top + _gap + _barHeight + (city == null ? 0 : _gap + AppSize.touchMin) + _gap;
    final room = media.size.height - topSpace;
    final hasPlaces = content?.value != null && !content!.value!.isEmpty;
    final wanted = media.size.height * _collapsedShare + media.padding.bottom;
    final collapsed = math.min(hasPlaces ? wanted : math.max(wanted, _stateHeight), room - _minMapCollapsed);
    _insets = MapInsets(top: topSpace, bottom: collapsed);

    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      body: Stack(
        children: [
          Positioned.fill(
            child: AppMap(
              pins: [
                for (final p in pins)
                  MapPin(
                    id: p.id,
                    position: p.position!,
                    label: '',
                    title: p.name,
                    colorIndex: _layer.colorIndex,
                    icon: explorePlaceIcon(p),
                  ),
              ],
              routes: const [],
              insets: _insets,
              reloadCount: _reloadCount,
              dark: Theme.of(context).brightness == Brightness.dark,
              onPinTap: (id) {
                final place = pins.where((p) => p.id == id).firstOrNull;
                if (place != null) _openPlace(place);
              },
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
                _TopBar(city: city?.name, onSearch: () => ref.read(communityNavigatorProvider).openSearch(context)),
                if (city != null) ...[
                  const SizedBox(height: _gap),
                  _LayerTabs(selected: _layer, onSelect: _selectLayer),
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
              child: _body(l10n, catalog, city, content),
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

  Widget _body(
    AppLocalizations l10n,
    AsyncValue<List<Destination>> catalog,
    Destination? city,
    AsyncValue<ExploreLayerContent>? content,
  ) {
    if (city == null || content == null) {
      if (catalog.isLoading) return const StateView.loading();
      // Danh mục rỗng: máy chủ không có điểm đến nào, coi như lỗi để có Thử lại.
      return StateView.failure(catalog.error ?? const ServerFailure(), onRetry: _retryCatalog);
    }
    if (content.isLoading) return const StateView.loading();
    if (content.hasError) {
      return StateView.failure(content.error!, onRetry: () => _retryPlaces(city.id!, content.error!));
    }
    final data = content.requireValue;
    if (data.isEmpty) {
      return ExploreEmptyView(
        title: _layer == ExploreLayer.dining
            ? l10n.exploreMapEmptyDining(city.name)
            : l10n.exploreMapEmptyAttractions(city.name),
      );
    }
    return switch (_layer) {
      ExploreLayer.recommended => ExploreRecommendedView(
        key: ValueKey('recommended-${city.id}'),
        city: city.name,
        content: data,
        onLayer: _selectLayer,
        onPlace: _openPlace,
      ),
      _ => ExplorePlaceGrid(
        key: ValueKey('${_layer.name}-${city.id}'),
        title: l10n.exploreMapAround(_layerName(l10n, _layer), city.name),
        places: data.cards,
        onPlace: _openPlace,
      ),
    };
  }
}

String _layerName(AppLocalizations l10n, ExploreLayer layer) => switch (layer) {
  ExploreLayer.recommended => l10n.exploreMapLayerRecommended,
  ExploreLayer.attractions => l10n.exploreMapLayerAttractions,
  ExploreLayer.dining => l10n.exploreMapLayerDining,
};

/// Thanh trên nổi: quay lại, tên thành phố, ô "Tìm địa điểm" mở màn Tìm.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.city, required this.onSearch});

  final String? city;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final radius = BorderRadius.circular(AppRadius.lg);
    Widget pill({required Widget child, VoidCallback? onTap}) => Material(
      color: AppColors.surface,
      elevation: AppElevation.card,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: _barHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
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
                child: pill(
                  child: Text(
                    city!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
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
  const _LayerTabs({required this.selected, required this.onSelect});

  final ExploreLayer selected;
  final ValueChanged<ExploreLayer> onSelect;

  @override
  State<_LayerTabs> createState() => _LayerTabsState();
}

class _LayerTabsState extends State<_LayerTabs> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: ExploreLayer.values.length,
    initialIndex: widget.selected.index,
    vsync: this,
  );

  static const _icons = {
    ExploreLayer.recommended: AppIcons.sparkle,
    ExploreLayer.attractions: AppIcons.bank,
    ExploreLayer.dining: AppIcons.forkKnife,
  };

  @override
  void didUpdateWidget(_LayerTabs old) {
    super.didUpdateWidget(old);
    if (widget.selected.index != _tabs.index) _tabs.animateTo(widget.selected.index);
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
      onTap: (i) => widget.onSelect(ExploreLayer.values[i]),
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
        for (final layer in ExploreLayer.values)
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
