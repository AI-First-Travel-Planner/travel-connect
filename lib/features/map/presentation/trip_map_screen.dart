import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/map/app_map.dart';
import '../../../core/result/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/trip_map.dart';
import '../state/trip_map_controller.dart';
import '../state/trip_map_photos_controller.dart';
import 'trip_map_leg_list.dart';
import 'trip_map_photo_strip.dart';
import 'trip_map_sheet.dart';

/// Mã lỗi của chuyến hoặc lịch không còn: báo `messageVi` rồi đóng màn (TASK-086 §7).
const _closingCodes = {'TRIP_NOT_FOUND', 'ITINERARY_NOT_FOUND', _sharedGone};

const _sharedGone = 'COMMUNITY_SHARED_TRIP_NOT_FOUND';

/// Thanh trên nổi: nút tròn 48dp, tên điểm đến, hàng ngày.
const double _barHeight = 56;
const double _tabsHeight = 48;
const double _gap = AppSpace.s2;

/// Chỗ chừa phía trên ghim đang chọn cho thẻ nổi (TASK-143 FR-T143-6).
const double _calloutRoom = 70;

/// Vùng bản đồ còn thấy tối thiểu để được thêm dải ảnh: đủ một ghim và thẻ nổi (TASK-145 FR-T145-4).
const double _minMapHeight = 160;

/// RD-56 · Bản đồ chuyến đi (FR-ATP-40, 41). Đọc lịch đã lưu trên máy chủ; mọi quy tắc nhà cung cấp bản đồ ở TASK-031.
class TripMapScreen extends ConsumerStatefulWidget {
  const TripMapScreen({
    super.key,
    required this.tripId,
    required this.title,
    required this.onOpenActivity,
    this.initialDate,
    this.initialActivityId,
  }) : onOpenPlace = null;

  /// Lịch của chuyến được chia sẻ (RD-10, TASK-221). "Xem chi tiết" mở trang địa điểm vì người xem không có RD-57.
  const TripMapScreen.shared({
    super.key,
    required String sharedTripId,
    required void Function(String placeId, String name) this.onOpenPlace,
  }) : tripId = sharedTripId,
       title = null,
       onOpenActivity = null,
       initialDate = null,
       initialActivityId = null;

  /// Mã chuyến; ở [TripMapScreen.shared] là mã chuyến chia sẻ.
  final String tripId;

  /// Tên điểm đến: hiện trên thanh trên. `null` ở chuyến được chia sẻ, tên về cùng dữ liệu.
  final String? title;

  /// Ngày mở sẵn; vắng hoặc không có trong lịch thì mở ngày đầu có nơi (không có thì ngày đầu).
  final DateTime? initialDate;

  /// Nơi chọn sẵn; có thì ngày của nơi đó thắng [initialDate].
  final String? initialActivityId;

  /// "Xem chi tiết": RD-63 mở RD-57 của hoạt động.
  final ValueChanged<String>? onOpenActivity;

  /// Khác `null` là đang xem chuyến được chia sẻ.
  final void Function(String placeId, String name)? onOpenPlace;

  @override
  ConsumerState<TripMapScreen> createState() => _TripMapScreenState();
}

class _TripMapScreenState extends ConsumerState<TripMapScreen> {
  AppMapController? _map;

  /// Cần gọi `fitAll`: lúc mở, đổi ngày, và mỗi lần `AppMap` dựng xong. Đợi đủ cả bản đồ lẫn dữ liệu.
  bool _needFit = true;
  int _reloadCount = 0;

  bool _resolved = false;
  bool _closing = false;
  bool _all = false;

  /// [TripMapDay.key] của ngày đang xem.
  Object? _day;
  String? _selectedId;
  PageController? _pages;
  int _pagerEpoch = 0;

  /// Tấm dưới đang mở danh sách chặng. Giữ nguyên khi đổi ngày.
  bool _expanded = false;

  MapInsets _insets = MapInsets.zero;

  /// Vùng thấy rõ: thấp hơn mép trên thêm chỗ của thẻ nổi, nở theo cỡ chữ như thẻ.
  MapInsets get _clearInsets {
    final textScale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);
    return MapInsets(top: _insets.top + _calloutRoom * textScale, bottom: _insets.bottom);
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  // ---- Dữ liệu và chọn nơi ----

  _View? _view(TripMap? data) {
    if (data == null || !_resolved) return null;
    final days = _all ? data.days : [for (final d in data.days) if (d.key == _day) d];
    final entries = [
      for (final d in days)
        for (final s in d.stops) TripMapEntry(day: d, stop: s),
    ];
    final found = entries.indexWhere((e) => e.stop.activityId == _selectedId);
    return _View(days: days, entries: entries, index: found < 0 ? 0 : found, all: _all);
  }

  static bool _sameDay(DateTime? a, DateTime? b) =>
      a != null && b != null && a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _shared => widget.onOpenPlace != null;

  AsyncNotifierProvider<TripMapController, TripMap> get _provider =>
      _shared ? sharedTripMapControllerProvider(widget.tripId) : tripMapControllerProvider(widget.tripId);

  TripMap? get _data => ref.read(_provider).value;

  /// Lần đầu có dữ liệu: ngày và nơi mở sẵn. Dữ liệu tải lại sau đó giữ nguyên lựa chọn của người dùng.
  void _onData(TripMap data) {
    if (_resolved) {
      _scheduleFit();
      return;
    }
    TripMapDay? day;
    TripMapStop? stop;
    final wanted = widget.initialActivityId;
    if (wanted != null) {
      for (final d in data.days) {
        for (final s in d.stops) {
          if (s.activityId == wanted) {
            day = d;
            stop = s;
          }
        }
      }
    }
    day ??= data.days.where((d) => _sameDay(d.date, widget.initialDate)).firstOrNull;
    day ??= data.days.where((d) => d.stops.isNotEmpty).firstOrNull ?? data.days.firstOrNull;
    stop ??= day?.stops.firstOrNull;
    _resolved = true;
    _all = false;
    _day = day?.key;
    _selectedId = stop?.activityId;
    _newPager();
    _scheduleFit();
  }

  void _onError(Object error) {
    if (_closing || error is! ApiFailure || !_closingCodes.contains(error.code)) return;
    _closing = true;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    final message =
        error.messageVi ??
        switch (error.code) {
          'ITINERARY_NOT_FOUND' => l10n.mapItineraryNotFound,
          _sharedGone => l10n.sharedTripGone,
          _ => l10n.tripNotFound,
        };
    // Sau khung hình: listener có thể chạy giữa lúc dựng cây.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigator.maybePop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
  }

  /// Dựng bộ vuốt mới cho dãy nơi đang xem, đặt sẵn ở nơi đang chọn. Bộ cũ bỏ sau khung hình.
  void _newPager() {
    final old = _pages;
    if (old != null) WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    final view = _view(_data);
    _pages = PageController(initialPage: view?.index ?? 0);
    _pagerEpoch++;
  }

  /// [day] là [TripMapDay.key]; `null` là "Tất cả".
  void _selectDay(Object? day) {
    final data = _data;
    if (data == null) return;
    setState(() {
      _all = day == null;
      _day = day;
      final entries = _view(data)!.entries;
      _selectedId = entries.firstOrNull?.stop.activityId;
      _newPager();
    });
    _needFit = true;
    _scheduleFit();
  }

  /// Chọn một nơi. [jump]: bộ vuốt chưa ở đúng trang (chạm ghim).
  void _select(String id, {bool jump = false}) {
    final view = _view(_data);
    if (view == null) return;
    final index = view.entries.indexWhere((e) => e.stop.activityId == id);
    if (index < 0) return;
    final changed = _selectedId != id;
    setState(() => _selectedId = id);
    final pages = _pages;
    // So vị trí thật, không làm tròn: tấm đang trượt dở sang nơi khác thì vẫn phải kéo về nơi vừa chạm.
    if (jump && pages != null && pages.hasClients && pages.page != index) _goToPage(pages, index);
    if (changed) _ensureVisibleAfterFrame(view.entries[index].stop);
  }

  /// Sau khung hình: nơi mới có thể có dải ảnh, tấm có thể vừa thu, `_insets` lúc đó mới đúng.
  void _ensureVisibleAfterFrame(TripMapStop stop) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _selectedId == stop.activityId) unawaited(_ensureVisible(stop));
    });
  }

  /// Tay nắm đổi giữa thẻ một nơi và danh sách. Bộ vuốt không còn khi danh sách mở, nên thu lại thì dựng mới ở nơi đang chọn.
  void _setExpanded(bool expanded) => setState(() {
    _expanded = expanded;
    if (!expanded) _newPager();
  });

  /// Chạm một nơi trong danh sách: chọn, thu tấm, dời bản đồ nếu ghim bị che (kể cả khi nơi đó đang được chọn sẵn).
  void _selectFromList(TripMapStop stop) {
    _selectedId = stop.activityId;
    _setExpanded(false);
    _ensureVisibleAfterFrame(stop);
  }

  /// Không nơi nào có toạ độ thì không có thẻ để hiện: chạm một nơi mở thẳng trang chi tiết.
  void _openFromList(TripMapStop stop) {
    setState(() => _selectedId = stop.activityId);
    _openDetail(stop);
  }

  /// RD-57 của hoạt động, hoặc RD-06 của nơi ở chuyến được chia sẻ.
  void _openDetail(TripMapStop stop) {
    final placeId = stop.placeId;
    if (widget.onOpenPlace case final open? when placeId != null) return open(placeId, stop.name);
    widget.onOpenActivity?.call(stop.activityId);
  }

  void _step(int delta) {
    final view = _view(_data);
    final pages = _pages;
    if (view == null || pages == null || !pages.hasClients) return;
    final target = (view.index + delta).clamp(0, view.entries.length - 1);
    _goToPage(pages, target);
  }

  /// Trượt tới nơi liền kề. Nơi cách xa thì nhảy thẳng: trượt qua các trang giữa sẽ chọn lần lượt từng nơi.
  void _goToPage(PageController pages, int target) {
    final distance = ((pages.page ?? target.toDouble()) - target).abs();
    if (distance > 1 || MediaQuery.disableAnimationsOf(context)) {
      pages.jumpToPage(target);
    } else {
      unawaited(pages.animateToPage(target, duration: AppMotion.base, curve: AppMotion.easeStandard));
    }
  }

  // ---- Camera ----

  void _onReady(AppMapController controller) {
    _map = controller;
    _needFit = true;
    _scheduleFit();
  }

  void _scheduleFit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitIfReady();
    });
  }

  void _fitIfReady() {
    final map = _map;
    final view = _view(_data);
    if (map == null || view == null || !_needFit) return;
    _needFit = false;
    unawaited(_fitAll(map, view));
  }

  /// Canh mọi ghim vào khung, chừa sẵn chỗ cho thẻ nổi để không phải dời bản đồ lần nữa sau khi canh.
  Future<void> _fitAll(AppMapController map, _View view) async {
    final points = _positions(view);
    if (points.isNotEmpty) await map.fitAll(points, _clearInsets);
  }

  void _fitAllNow() {
    final map = _map;
    final view = _view(_data);
    if (map == null || view == null) return;
    unawaited(_fitAll(map, view));
  }

  List<MapLatLng> _positions(_View view) => [
    for (final e in view.entries)
      if (e.stop.position != null) e.stop.position!,
  ];

  /// Ghim của nơi mới nằm ngoài vùng thấy hoặc bị tấm dưới che thì mới dời bản đồ; nơi không có toạ độ thì đứng yên.
  Future<void> _ensureVisible(TripMapStop stop) async {
    final map = _map;
    final position = stop.position;
    if (map == null || position == null) return;
    // Vùng thấy rõ thấp hơn mép trên thêm chỗ của thẻ nổi, nên ghim sát hàng ngày cũng được lướt xuống.
    final insets = _clearInsets;
    if (await map.isVisible(position, insets)) return;
    if (!mounted || _map != map) return;
    await map.ensureVisible(position, insets);
  }

  // ---- Nạp lại ----

  void _retry() {
    setState(() => _reloadCount++);
    ref.read(_provider.notifier).reload();
  }

  void _directionsLater() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.mapDirectionsLater)));
  }

  // ---- Giao diện ----

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = _provider;
    ref.listen<AsyncValue<TripMap>>(provider, (_, next) {
      switch (next) {
        case AsyncData(:final value):
          _onData(value);
        case AsyncError(:final error):
          _onError(error);
        default:
          break;
      }
    });
    final async = ref.watch(provider);
    // Dữ liệu có sẵn từ trước khi màn nghe (cache của provider): chọn ngày, nơi mở sẵn.
    if (!_resolved && async is AsyncData<TripMap>) _onData(async.value);

    final data = async.value;
    final view = _view(data);
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    // Chuyến chia sẻ không còn lịch trình: không có ngày nào để chọn.
    final hasTabs = data != null && _resolved && !(_shared && data.days.isEmpty);
    final noLocatable = view != null && view.entries.isNotEmpty && view.entries.every((e) => !e.stop.hasPosition);
    final showList = view != null && view.entries.isNotEmpty && (_expanded || noLocatable);
    final baseHeight = tripMapPagerHeight(context);
    final topSpace = topInset + _gap + _barHeight + (hasTabs ? _gap + _tabsHeight : 0) + _gap;
    final photosFit =
        MediaQuery.sizeOf(context).height - topSpace - baseHeight - tripMapPhotoStripHeight - bottomSafe >= _minMapHeight;
    final placeId = view == null || view.entries.isEmpty ? null : view.entries[view.index].stop.placeId;
    // Chừa chỗ từ lúc đang tải, để khi ảnh về tấm dưới và bản đồ không đổi nữa.
    final photos = photosFit && placeId != null && !showList ? ref.watch(tripMapPhotosProvider(placeId)) : null;
    final hasStrip = photos != null && !photos.hasError && (photos.value?.isNotEmpty ?? true);
    final pagerHeight = tripMapPagerHeight(
      context,
      stripHeight: hasStrip ? tripMapPhotoStripHeight : 0,
    );
    // Trạng thái lỗi, mất mạng có linh vật, câu và nút: cần cao hơn thẻ để nút "Thử lại" nằm trong tấm.
    const minStateHeight = 380 + tripMapHandleHeight;
    final stateHeight = pagerHeight < minStateHeight ? minStateHeight : pagerHeight;
    final sheetHeight = showList
        ? tripMapListHeight(context)
        : view != null && view.entries.isNotEmpty
        ? pagerHeight
        : stateHeight;
    _insets = MapInsets(top: topSpace, bottom: sheetHeight + bottomSafe);

    final selectedId = view == null || view.entries.isEmpty ? null : view.entries[view.index].stop.activityId;
    final pins = <MapPin>[
      if (view != null)
        for (final e in view.entries)
          if (e.stop.position != null)
            MapPin(
              id: e.stop.activityId,
              position: e.stop.position!,
              label: view.all ? '${e.day.dayNumber}·${e.stop.order}' : '${e.stop.order}',
              title: e.stop.name,
              colorIndex: e.day.dayNumber - 1,
              selected: e.stop.activityId == selectedId,
              // Địa chỉ thật của nơi (TASK-147): hai phần đầu; thiếu thì "Địa chỉ: chưa xác định".
              calloutSubtitle: e.stop.activityId == selectedId ? tripMapCalloutAddress(e.stop.address, l10n.placeDetailAddressUnknown) : null,
              calloutMeta: e.stop.activityId == selectedId ? tripMapDayLabel(l10n, e.day) : null,
            ),
    ];
    final routes = <MapRoute>[
      if (view != null)
        for (final d in view.days)
          for (final s in d.segments)
            if (s.routePoints != null)
              MapRoute(id: '${s.fromActivityId}>${s.toActivityId}', points: s.routePoints!, colorIndex: d.dayNumber - 1),
    ];

    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      body: Stack(
        children: [
          Positioned.fill(
            child: AppMap(
              pins: pins,
              routes: routes,
              insets: _insets,
              reloadCount: _reloadCount,
              dark: Theme.of(context).brightness == Brightness.dark,
              onPinTap: (id) => _select(id, jump: true),
              onReady: _onReady,
            ),
          ),
          Positioned(
            top: topInset + _gap,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                  child: _TopBar(
                    title: widget.title ?? data?.title ?? l10n.sharedTripTitle,
                    onFitAll: view == null ? null : _fitAllNow,
                  ),
                ),
                if (hasTabs) ...[
                  const SizedBox(height: _gap),
                  _DayTabs(
                    days: data.days,
                    all: _all,
                    selected: _day,
                    onAll: () => _selectDay(null),
                    onDay: _selectDay,
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: TripMapSheet(
              key: const ValueKey('trip-map-sheet'),
              height: sheetHeight,
              // Chỉ co giãn khi đang hiện thẻ nơi: màn báo lỗi cần đủ chỗ ngay từ khung hình đầu.
              animate: view != null && view.entries.isNotEmpty,
              expanded: showList,
              // Đang tải, lỗi, rỗng thì không có gì để mở; không nơi nào có toạ độ thì danh sách luôn hiện.
              onExpanded: view != null && view.entries.isNotEmpty && !noLocatable ? _setExpanded : null,
              child: showList
                  ? _listBody(view, noLocatable)
                  : _sheetBody(context, async, view, photosFit, l10n.mapDayEmpty),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listBody(_View view, bool noLocatable) {
    final selected = view.entries[view.index].stop.activityId;
    return TripMapLegList(
      // Đổi ngày thì dựng danh sách mới, cuộn về đầu.
      key: ValueKey('trip-map-legs-$_pagerEpoch'),
      days: view.days,
      allDays: view.all,
      selectedId: selected,
      onStop: (id) {
        final stop = view.entries.firstWhere((e) => e.stop.activityId == id).stop;
        noLocatable ? _openFromList(stop) : _selectFromList(stop);
      },
      onOpenActivity: (id) => _openDetail(view.entries.firstWhere((e) => e.stop.activityId == id).stop),
      header: noLocatable
          ? TripMapNoLocatableHeader(
              index: view.index,
              total: view.entries.length,
              onViewList: () => Navigator.of(context).maybePop(),
            )
          : null,
    );
  }

  Widget _sheetBody(
    BuildContext context,
    AsyncValue<TripMap> async,
    _View? view,
    bool photosFit,
    String emptyText,
  ) {
    if (view == null) {
      return switch (async) {
        AsyncError(:final error) => StateView.failure(error, onRetry: _retry),
        _ => const StateView.loading(),
      };
    }
    if (_shared && view.days.isEmpty) {
      return StateView.empty(
        message: context.l10n.mapNoLocatable,
        actionLabel: context.l10n.mapViewList,
        onAction: () => Navigator.of(context).maybePop(),
      );
    }
    if (view.entries.isEmpty) return StateView.empty(message: emptyText);
    final pages = _pages!;
    return TripMapStopPager(
      key: ValueKey('trip-map-pager-$_pagerEpoch'),
      entries: view.entries,
      index: view.index,
      controller: pages,
      allDays: view.all,
      photosFit: photosFit,
      onPage: (i) => _select(view.entries[i].stop.activityId),
      onPrevious: view.index > 0 ? () => _step(-1) : null,
      onNext: view.index < view.entries.length - 1 ? () => _step(1) : null,
      onDetail: () => _openDetail(view.entries[view.index].stop),
      onDirections: _directionsLater,
    );
  }
}

class _View {
  const _View({required this.days, required this.entries, required this.index, required this.all});

  final List<TripMapDay> days;
  final List<TripMapEntry> entries;
  final int index;
  final bool all;
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.onFitAll});

  final String title;
  final VoidCallback? onFitAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: _barHeight,
      child: Row(
        children: [
          _RoundButton(
            tooltip: l10n.mapBack,
            icon: AppIcons.arrowLeft,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: AppSpace.s2),
          Expanded(
            child: Material(
              color: AppColors.surface,
              elevation: AppElevation.card,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Container(
                height: AppSize.touchMin,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.s2),
          _RoundButton(tooltip: l10n.mapFitAll, icon: AppIcons.arrowsOut, onPressed: onFitAll),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.tooltip, required this.icon, required this.onPressed});

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: AppElevation.card,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.textPrimary),
        constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
      ),
    );
  }
}

/// Hàng ngày trượt ngang: "Tất cả" rồi từng ngày "25 thg 12", ẩn ngày đi thì "Ngày 1". Tab đang chọn luôn cuộn vào thấy
/// trọn.
class _DayTabs extends StatefulWidget {
  const _DayTabs({required this.days, required this.all, required this.selected, required this.onAll, required this.onDay});

  final List<TripMapDay> days;
  final bool all;

  /// [TripMapDay.key] của ngày đang chọn.
  final Object? selected;
  final VoidCallback onAll;
  final ValueChanged<Object> onDay;

  @override
  State<_DayTabs> createState() => _DayTabsState();
}

class _DayTabsState extends State<_DayTabs> {
  final _keys = <GlobalKey>[];

  @override
  void initState() {
    super.initState();
    // Mở màn ở ngày cuối hàng (từ RD-63 hoặc `initialActivityId`): đưa tab đó vào vùng thấy, không chạy hiệu ứng.
    _revealSelected(Duration.zero);
  }

  @override
  void didUpdateWidget(_DayTabs old) {
    super.didUpdateWidget(old);
    if (old.all != widget.all || old.selected != widget.selected) _revealSelected(const Duration(milliseconds: 200));
  }

  void _revealSelected(Duration duration) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final index = widget.all ? 0 : widget.days.indexWhere((d) => d.key == widget.selected) + 1;
      final context = index >= 0 && index < _keys.length ? _keys[index].currentContext : null;
      if (context != null && context.mounted) {
        unawaited(Scrollable.ensureVisible(context, duration: duration, alignment: 0.5));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    while (_keys.length < widget.days.length + 1) {
      _keys.add(GlobalKey());
    }
    final l10n = context.l10n;
    return SizedBox(
      height: _tabsHeight,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
        child: Row(
          children: [
            _Tab(key: _keys[0], label: l10n.mapTabAll, selected: widget.all, onTap: widget.onAll),
            for (var i = 0; i < widget.days.length; i++) ...[
              const SizedBox(width: AppSpace.s2),
              _Tab(
                key: _keys[i + 1],
                label: switch (widget.days[i].date) {
                  null => l10n.sharedTripDayTitle(widget.days[i].dayNumber),
                  final date => dayMonth(date),
                },
                selected: !widget.all && widget.days[i].key == widget.selected,
                onTap: () => widget.onDay(widget.days[i].key),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: selected ? AppColors.primary : AppColors.surface),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.fast,
        builder: (context, color, child) => Material(
          color: color,
          elevation: AppElevation.card,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin, minWidth: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
              child: Center(
                child: Text(
                  label,
                  style: AppTypography.label.copyWith(color: selected ? AppColors.onPrimary : AppColors.textPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
