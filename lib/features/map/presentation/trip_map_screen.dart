import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_theme.dart';
import '../../trip_create/domain/place_category.dart';
import '../../trip_create/domain/sample_itinerary.dart';
import '../../trip_create/domain/trip_request.dart';
import '../domain/map_config.dart';
import '../domain/map_day.dart';

class TripMapScreen extends StatefulWidget {
  const TripMapScreen({
    super.key,
    this.destinationNames = const [],
    this.days,
    this.title,
    this.dateRange,
    this.initialDayIndex = 0,
    this.onOpenItinerary,
  });

  final List<String> destinationNames;
  final List<MapDay>? days;
  final String? title;
  final String? dateRange;
  final int initialDayIndex;
  final VoidCallback? onOpenItinerary;

  @override
  State<TripMapScreen> createState() => _TripMapScreenState();
}

class _TripMapScreenState extends State<TripMapScreen> {
  static const _sheetMin = 0.14;
  static const _sheetInitial = 0.42;
  static const _sheetMax = 0.88;
  static const _teal = AppColors.primary;

  final _mapController = MapController();
  final _searchController = TextEditingController();
  final _sheetController = DraggableScrollableController();

  int? _selectedDay;
  PlaceCategory? _category;
  String _query = '';
  String? _selectedActivityId;
  bool _mapReady = false;
  double _sheetExtent = _sheetInitial;

  List<MapDay> get _days => widget.days ?? const [];

  bool get _hasTrip => _days.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _selectedDay = _hasTrip
        ? widget.initialDayIndex.clamp(0, _days.length - 1)
        : null;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  List<MapActivityEntry> _entriesForDay(int index) {
    final activities = _days[index].activities;
    return [
      for (var i = 0; i < activities.length; i++)
        MapActivityEntry(
          activity: activities[i],
          dayIndex: index,
          order: i + 1,
          isLastOfDay: i == activities.length - 1,
        ),
    ];
  }

  List<MapActivityEntry> get _visibleEntries {
    final source = _selectedDay == null
        ? [
            for (var d = 0; d < _days.length; d++) ..._entriesForDay(d),
          ]
        : _entriesForDay(_selectedDay!);
    final query = mapSearchNormalize(_query.trim());
    return [
      for (final entry in source)
        if ((_category == null ||
                entry.activity.resolvedCategory == _category) &&
            (query.isEmpty ||
                mapSearchNormalize(
                  '${entry.activity.title} ${entry.activity.place}',
                ).contains(query)))
          entry,
    ];
  }

  List<MapActivityEntry> get _mappedEntries =>
      [for (final e in _visibleEntries) if (e.activity.location != null) e];

  LatLng get _initialCenter {
    final mapped = _mappedEntries;
    if (mapped.isEmpty) return const LatLng(16.0471, 108.2062);
    return mapped.first.activity.location!;
  }

  List<LatLng> get _polylinePointsForDay {
    if (_selectedDay == null) return const [];
    return [
      for (final activity in _days[_selectedDay!].activities)
        if (activity.location != null) activity.location!,
    ];
  }

  List<Polyline> _polylines() {
    final lines = <Polyline>[];
    void addLine(List<LatLng> points, Color color) {
      if (points.length < 2) return;
      lines.add(
        Polyline(
          points: points,
          color: color,
          strokeWidth: 3,
          pattern: StrokePattern.dashed(segments: const [10, 6]),
        ),
      );
    }

    if (_selectedDay != null) {
      addLine(_polylinePointsForDay, mapDayColor(_selectedDay!));
    } else {
      for (var d = 0; d < _days.length; d++) {
        addLine([
          for (final activity in _days[d].activities)
            if (activity.location != null) activity.location!,
        ], mapDayColor(d));
      }
    }
    return lines;
  }

  void _fitTrip() {
    final mapped = _mappedEntries;
    if (mapped.isEmpty || !_mapReady) return;
    final sheetPx = MediaQuery.of(context).size.height * _sheetExtent;
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: [for (final e in mapped) e.activity.location!],
        padding: EdgeInsets.fromLTRB(48, 150, 48, sheetPx + 32),
        maxZoom: 16,
      ),
    );
  }

  void _selectEntry(MapActivityEntry entry) {
    setState(() => _selectedActivityId = entry.activity.id);
    final location = entry.activity.location;
    if (location != null && _mapReady) {
      _mapController.move(location, _mapController.camera.zoom < 14
          ? 15
          : _mapController.camera.zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final sheetPx = media.size.height * _sheetExtent;
    final mapped = _mappedEntries;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _initialCenter,
                initialZoom: 13,
                minZoom: MapConfig.current.minZoom,
                maxZoom: MapConfig.current.maxZoom,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onMapReady: () {
                  _mapReady = true;
                  _fitTrip();
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: MapConfig.current.tileUrlTemplate,
                  userAgentPackageName:
                      MapConfig.current.userAgentPackageName,
                  maxNativeZoom: 19,
                ),
                PolylineLayer(polylines: _polylines()),
                MarkerLayer(
                  markers: [
                    for (final entry in mapped)
                      Marker(
                        point: entry.activity.location!,
                        width: 46,
                        height: 46,
                        alignment: Alignment.topCenter,
                        child: _MapMarker(
                          order: entry.order,
                          category: entry.activity.resolvedCategory,
                          color: _selectedDay == null
                              ? mapDayColor(entry.dayIndex)
                              : mapDayColor(_selectedDay!),
                          selected:
                              entry.activity.id == _selectedActivityId,
                          onTap: () => _selectEntry(entry),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            top: media.padding.top + 8,
            child: Row(
              children: [
                if (Navigator.of(context).canPop())
                  _RoundButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                if (Navigator.of(context).canPop()) const SizedBox(width: 8),
                Expanded(child: _searchField()),
              ],
            ),
          ),
          if (_hasTrip)
            Positioned(
              left: 0,
              right: 0,
              top: media.padding.top + 66,
              child: SizedBox(
                height: 62,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _dayChip(null, 'Tất cả', null),
                    for (var i = 0; i < _days.length; i++)
                      _dayChip(
                        i,
                        'Ngày ${i + 1}',
                        mapDateLabel(_days[i].date),
                      ),
                  ],
                ),
              ),
            ),
          Positioned(
            left: 12,
            bottom: sheetPx + 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white70,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                MapConfig.current.attributionText,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: sheetPx + 16,
            child: _RoundButton(
              icon: Icons.zoom_out_map,
              onTap: _fitTrip,
            ),
          ),
          DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: _sheetInitial,
            minChildSize: _sheetMin,
            maxChildSize: _sheetMax,
            snap: true,
            snapSizes: const [_sheetMin, _sheetInitial, _sheetMax],
            builder: (context, scrollController) {
              return NotificationListener<DraggableScrollableNotification>(
                onNotification: (notification) {
                  if ((notification.extent - _sheetExtent).abs() > 0.01) {
                    _sheetExtent = notification.extent;
                  }
                  return false;
                },
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x1A0F172A),
                        blurRadius: 16,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _sheetHeader(),
                      if (_hasIllustrativeRoute) _routeNote(),
                      _filterChips(),
                      const SizedBox(height: 4),
                      Expanded(child: _activityList(scrollController)),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(color: Color(0x140F172A), blurRadius: 10),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Tìm địa điểm',
          isDense: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          prefixIcon: const Icon(
            Icons.search,
            size: 20,
            color: AppColors.textSecondary,
          ),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
        ),
      ),
    );
  }

  bool get _hasIllustrativeRoute => _polylines().isNotEmpty;

  Widget _routeNote() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Row(
        children: [
          Icon(Icons.route_outlined, size: 14, color: AppColors.textSecondary),
          SizedBox(width: 4),
          Expanded(
            child: Text(
              'Đường nối minh họa, chưa phải tuyến đường thực tế',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayChip(int? index, String label, String? date) {    final selected = _selectedDay == index;
    final color = index == null ? _teal : mapDayColor(index);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedDay = index;
            _selectedActivityId = null;
          });
          _fitTrip();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? color : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: Color(0x140F172A), blurRadius: 8),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (date != null)
                Text(
                  date,
                  style: TextStyle(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.85)
                        : AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetHeader() {
    final entries = _visibleEntries;
    final dayLabel = _selectedDay == null
        ? 'Tất cả các ngày'
        : 'Ngày ${_selectedDay! + 1}'
              '${_days[_selectedDay!].date == null ? '' : ' · ${mapDateLabel(_days[_selectedDay!].date)}'}';
    final title = widget.title ??
        (widget.destinationNames.isEmpty
            ? 'Bản đồ chuyến đi'
            : widget.destinationNames.join(' – '));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            entries.isEmpty
                ? dayLabel
                : '$dayLabel · ${entries.length} địa điểm',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChips() {
    final options = <(PlaceCategory?, String, IconData)>[
      (null, 'Tất cả', Icons.layers_outlined),
      for (final c in mapFilterCategories) (c, c.label, c.icon),
    ];
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => setState(() => _category = option.$1),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _category == option.$1
                        ? _teal.withValues(alpha: 0.1)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _category == option.$1
                          ? _teal
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        option.$3,
                        size: 16,
                        color: _category == option.$1
                            ? _teal
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        option.$2,
                        style: TextStyle(
                          color: _category == option.$1
                              ? _teal
                              : AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _activityList(ScrollController controller) {
    final entries = _visibleEntries;
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        if (!_hasTrip)
          const _EmptyMapState(
            message: 'Chưa chọn chuyến đi. Hãy mở một chuyến đã lưu để xem '
                'bản đồ lịch trình.',
          )
        else ...[
          if (entries.isEmpty && (_category != null || _query.trim().isNotEmpty))
            const _EmptyMapState(message: 'Không có địa điểm phù hợp'),
          for (final entry in entries) _activityTile(entry),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: widget.onOpenItinerary,
            icon: const Icon(Icons.list_alt_outlined, size: 18),
            label: const Text('Xem chi tiết lịch trình'),
          ),
        ],
      ],
    );
  }

  Widget _activityTile(MapActivityEntry entry) {
    final activity = entry.activity;
    final selected = activity.id == _selectedActivityId;
    final category = activity.resolvedCategory;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _selectEntry(entry),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF0FDFA) : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? _teal : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PlaceThumb(activity: activity, category: category),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: category.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            activity.start ?? '--:--',
                            style: TextStyle(
                              color: category.color,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(category.icon, size: 13, color: category.color),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activity.place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    if (!entry.isLastOfDay) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.subdirectory_arrow_right,
                            size: 13,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              entry.routeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _MapMarker extends StatelessWidget {
  const _MapMarker({
    required this.order,
    required this.category,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final int order;
  final PlaceCategory category;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.18 : 1,
        duration: const Duration(milliseconds: 180),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x330F172A),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(category.icon, size: 14, color: Colors.white),
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$order',
                    style: TextStyle(
                      color: color,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: const Color(0x330F172A),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _PlaceThumb extends StatelessWidget {
  const _PlaceThumb({required this.activity, required this.category});

  final ItineraryActivity activity;
  final PlaceCategory category;

  @override
  Widget build(BuildContext context) {
    final imageUrl = activity.imageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 44,
        height: 44,
        child: imageUrl == null
            ? Container(
                color: category.color.withValues(alpha: 0.12),
                alignment: Alignment.center,
                child: Icon(category.icon, size: 20, color: category.color),
              )
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: category.color.withValues(alpha: 0.12),
                  alignment: Alignment.center,
                  child: Icon(
                    category.icon,
                    size: 20,
                    color: category.color,
                  ),
                ),
              ),
      ),
    );
  }
}

class _EmptyMapState extends StatelessWidget {
  const _EmptyMapState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(
            Icons.map_outlined,
            size: 32,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 18 / 13,
            ),
          ),
        ],
      ),
    );
  }
}

List<MapDay> mapDaysFromTrip(TripRequest trip, List<List<ItineraryActivity>> plans) {
  final depart = trip.depart;
  return [
    for (var i = 0; i < plans.length; i++)
      MapDay(
        date: depart?.add(Duration(days: i)),
        activities: plans[i],
      ),
  ];
}
