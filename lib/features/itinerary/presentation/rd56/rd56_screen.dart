import 'dart:math';

import 'package:flutter/material.dart';

import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_overlay.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mock_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd63/rd63_editor.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_painter.dart';
import 'package:travel_connect/features/itinerary/presentation/rd57/rd57_overlays.dart';

class Rd56OpenArgs {
  const Rd56OpenArgs({
    required this.trip,
    required this.dayIndex,
    this.stopId,
    this.lostStops = const {},
  });

  final Trip trip;
  final int dayIndex;
  final int? stopId;
  final Set<String> lostStops;
}

class Rd56Screen extends StatefulWidget {
  const Rd56Screen({super.key, required this.args, this.onSeeStop});

  final Rd56OpenArgs args;
  final void Function(int stopId, int dayIndex)? onSeeStop;

  static Future<Rd56SheetAction?> open(
    BuildContext context, {
    required Rd56OpenArgs args,
    void Function(int stopId, int dayIndex)? onSeeStop,
  }) {
    return showModalBottomSheet<Rd56SheetAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface.withValues(alpha: 0),
      builder: (_) => Rd56Screen(args: args, onSeeStop: onSeeStop),
    );
  }

  @override
  State<Rd56Screen> createState() => _Rd56ScreenState();
}

enum Rd56SheetAction { directions, seeStop, editStop }

class _Rd56ScreenState extends State<Rd56Screen> {
  late int _dayFilter;
  late int _selectedId;
  bool _listUp = false;
  Rd56Camera? _camera;
  double? _sheetHeight;
  late double _mapHeight;
  late double _mapTop;
  late final List<Rd56Place> Function() _places;
  DateTime? _startDate;

  @override
  void initState() {
    super.initState();
    Rd56Data.lostStops
      ..clear()
      ..addAll(widget.args.lostStops);
    if (widget.args.lostStops.isEmpty) {
      final names = widget.args.trip.days
          .expand((d) => d.stops)
          .map((s) => s.name)
          .toSet();
      if (names.contains(Rd56Data.defaultLostStop)) {
        Rd56Data.lostStops.add(Rd56Data.defaultLostStop);
      }
    }
    _startDate = widget.args.trip.days.isEmpty
        ? widget.args.trip.start
        : widget.args.trip.days.first.date;
    _dayFilter = widget.args.dayIndex.clamp(0, max(0, widget.args.trip.days.length - 1));
    final initial = _placesFor(_dayFilter);
    _selectedId = widget.args.stopId ??
        (initial.isEmpty ? 0 : initial.first.stop.id);
    _places = () => _placesFor(_dayFilter);
  }

  List<Rd56Place> _placesFor(int dayFilter) => Rd56Data.placesOf(widget.args.trip, dayFilter);

  Rd56MapBase get _base => Rd56Data.baseFor(widget.args.trip);

  Color _dayColor(int day) => AppColors.mapDay[day % AppColors.mapDay.length];

  String _dayChip(int d) {
    if (d < 0) return L10n.rd56AllDays;
    final start = _startDate;
    if (start == null) return L10n.rd56Day(d + 1);
    return dayMonth(start.add(Duration(days: d)));
  }

  String _dayTimeline(Rd56Place place) {
    final start = _startDate;
    final time = clock(place.stop.time);
    if (start == null) return '${L10n.rd56Day(place.dayIndex + 1)} · $time';
    final date = start.add(Duration(days: place.dayIndex));
    return L10n.rd56Timeline(
      L10n.rd56Day(place.dayIndex + 1),
      weekdayShortSunFirst(date),
      dayMonth(date),
      time,
    );
  }

  Rd56Camera _fitCamera(List<Rd56Place> places, double width, double height) {
    final base = _base;
    final points = <Offset>[
      for (final p in places)
        if (p.point != null) base.spin(p.point!),
    ];
    if (points.isEmpty) points.add(base.spinXY(980, 1180));
    final xs = points.map((p) => p.dx).toList();
    final ys = points.map((p) => p.dy).toList();
    final x0 = xs.reduce(min);
    final x1 = xs.reduce(max);
    final y0 = ys.reduce(min);
    final y1 = ys.reduce(max);
    final z = min(min(250 / max(1.0, x1 - x0), 140 / max(1.0, y1 - y0)), 1.0);
    return Rd56Camera(
      180 - z * (x0 + x1) / 2,
      _mapTop + 80 - z * (y0 + y1) / 2,
      z,
    );
  }

  List<Rd56Route> _routes(List<Rd56Place> places) => _base.routesOf(places, _dayColor);

  String _legText(Rd56Place from, Rd56Place to) {
    final leg = from.stop.leg;
    if (leg == null) return L10n.rd56NoRoute;
    final km = Rd56Data.kmBetween(from.stop, to.stop);
    final minutes = Rd56Data.legMinutes(leg, km);
    return L10n.rd56LegLabel(Rd56Data.legModeLabel(leg), minutes, km);
  }

  void _pick(int id, {bool recenter = true}) {
    setState(() {
      _selectedId = id;
      _listUp = false;
    });
    if (!recenter || _camera == null) return;
    final places = _places();
    final index = places.indexWhere((p) => p.stop.id == id);
    if (index < 0) return;
    final point = places[index].point;
    if (point == null) return;
    final base = _base;
    final cam = _camera!;
    final screen = cam.project(base.spin(point));
    final low = _mapHeight - (_sheetHeight ?? 260) - 24;
    if (screen.dx < 36 ||
        screen.dx > MediaQuery.sizeOf(context).width - 36 ||
        screen.dy < _mapTop + 20 ||
        screen.dy > low) {
      setState(() {
        _camera = Rd56Camera(
          cam.x + MediaQuery.sizeOf(context).width / 2 - screen.dx,
          cam.y + (_mapTop + 20 + max(_mapTop + 40, low)) / 2 - screen.dy,
          cam.z,
        );
      });
    }
  }

  void _step(int by) {
    final places = _places();
    final index = places.indexWhere((p) => p.stop.id == _selectedId);
    final next = index + by;
    if (next < 0 || next >= places.length) return;
    _pick(places[next].stop.id);
  }

  void _changeDay(int d) {
    setState(() {
      _dayFilter = d;
      _listUp = false;
      final places = _places();
      _selectedId = places.isEmpty ? 0 : places.first.stop.id;
      _camera = null;
    });
  }

  double _scaleStart = 1;

  void _onScaleStart(ScaleStartDetails d) {
    _scaleStart = _camera?.z ?? 1;
  }

  void _onMapScale(ScaleUpdateDetails d) {
    final cam = _camera;
    if (cam == null) return;
    final next = (_scaleStart * d.scale).clamp(0.12, 2.4);
    final ratio = next / cam.z;
    final focal = d.localFocalPoint;
    setState(() {
      _camera = Rd56Camera(
        cam.x + d.focalPointDelta.dx - (focal.dx - cam.x) * (ratio - 1),
        cam.y + d.focalPointDelta.dy - (focal.dy - cam.y) * (ratio - 1),
        next,
      );
    });
  }

  void _onSheetPan(DragUpdateDetails d) {
    if (_listUp) return;
    if (d.delta.dx.abs() > d.delta.dy.abs() && d.delta.dx.abs() > 2) {
      _step(d.delta.dx < 0 ? 1 : -1);
    }
  }

  void _openDirections(Rd56Place place) {
    Rd57Overlays.directions(
      context,
      placeName: place.stop.name,
      onExternalMaps: () => Navigator.pop(context, Rd56SheetAction.directions),
      onTripMap: () => Navigator.pop(context, Rd56SheetAction.directions),
    );
  }

  void _openStop(Rd56Place place) {
    if (widget.onSeeStop == null) {
      Navigator.pop(context, Rd56SheetAction.seeStop);
      return;
    }
    Navigator.pop(context, Rd56SheetAction.seeStop);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onSeeStop?.call(place.stop.id, place.dayIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final topPadding = MediaQuery.paddingOf(context).top;
    _mapTop = topPadding + 100;
    _mapHeight = size.height;
    final places = _places();
    final located = places.where((p) => p.located).toList();
    final index = places.indexWhere((p) => p.stop.id == _selectedId);
    final selected = index >= 0 ? places[index] : (places.isEmpty ? null : places.first);
    final cam = _camera ?? _fitCamera(places, size.width, _mapHeight);
    _camera = cam;
    final city = widget.args.trip.destinations.isEmpty
        ? L10n.tripNewShort
        : widget.args.trip.destinations.first.name;
    final routes = _routes(places);
    final dayTabs = [-1, ...List.generate(widget.args.trip.days.length, (i) => i)];

    return Container(
      height: size.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onScaleStart: _onScaleStart,
              onScaleUpdate: _onMapScale,
              onScaleEnd: (_) => _scaleStart = _camera?.z ?? 1,
              child: CustomPaint(
                painter: Rd56Painter(
                  base: _base,
                  camera: cam,
                  routes: routes,
                  showSmallRoads: cam.z >= 0.6,
                  isSea: _base.sea != null && _base.sea!.isNotEmpty,
                ),
                size: Size.infinite,
              ),
            ),
          ),
          Positioned.fill(child: Rd56MapLabels(base: _base, camera: cam)),
          for (var i = 0; i < located.length; i++) _pinAt(
            place: located[i],
            sameSpotIndex: located
                .take(i + 1)
                .where((o) => o.point!.x == located[i].point!.x && o.point!.y == located[i].point!.y)
                .length,
            camera: cam,
            isSelected: selected?.stop.id == located[i].stop.id,
          ),
          if (cam.z >= 0.6)
            Positioned.fill(
              child: GestureDetector(
                onScaleStart: _onScaleStart,
                onScaleUpdate: _onMapScale,
                onScaleEnd: (_) => _scaleStart = _camera?.z ?? 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: AppOverlay.transparent),
                ),
              ),
            ),
          Positioned(
            top: topPadding + AppSpace.s3,
            left: AppSpace.s3,
            right: AppSpace.s3,
            child: Row(
              children: [
                AppIconButton(
                  icon: Icons.arrow_back,
                  label: L10n.back,
                  filled: true,
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Container(
                    height: AppSize.touchMin,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: AppColors.border.withValues(alpha: 0.2), blurRadius: 6),
                      ],
                    ),
                    child: Text(
                      city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                AppIconButton(
                  icon: Icons.my_location,
                  label: L10n.rd56Fit,
                  filled: true,
                  onPressed: () => setState(() => _camera = _fitCamera(places, size.width, _mapHeight)),
                ),
              ],
            ),
          ),
          Positioned(
            top: topPadding + 60,
            left: 0,
            right: 0,
            child: SizedBox(
              height: AppSize.touchMin,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
                itemCount: dayTabs.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                itemBuilder: (_, i) {
                  final d = dayTabs[i];
                  final active = d == _dayFilter;
                  return Semantics(
                    selected: active,
                    child: GestureDetector(
                      onTap: () => _changeDay(d),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: AppColors.border.withValues(alpha: 0.2), blurRadius: 4),
                          ],
                        ),
                        child: Text(
                          _dayChip(d),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySm.copyWith(
                            color: active ? AppColors.onPrimary : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildSheet(context, places, located, selected, index),
          ),
        ],
      ),
    );
  }

  Positioned _pinAt({
    required Rd56Place place,
    required int sameSpotIndex,
    required Rd56Camera camera,
    required bool isSelected,
  }) {
    final base = _base;
    final offset = camera.project(base.spin(place.point!));
    final shift = (sameSpotIndex - 1) * (_dayFilter < 0 ? 30.0 : 22.0);
    final center = offset - const Offset(AppSize.touchMin / 2, 16) + Offset(shift, 0);
    return Positioned(
      left: 0,
      top: 0,
      child: Transform.translate(
        offset: center,
        child: Rd56Pin(
          name: place.stop.name,
          label: place.label,
          color: _dayColor(place.dayIndex),
          selected: isSelected,
          allDays: _dayFilter < 0,
          labelAbove: place.labelAbove,
          onTap: () => _pick(place.stop.id),
        ),
      ),
    );
  }

  Widget _buildSheet(
    BuildContext context,
    List<Rd56Place> places,
    List<Rd56Place> located,
    Rd56Place? selected,
    int index,
  ) {
    final lost = places.where((p) => !p.located).toList();
    Widget body;
    if (places.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s4),
        child: Text(L10n.rd56EmptyDay, style: AppTypography.bodyMd),
      );
    } else if (located.isEmpty) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s3),
            child: Text(L10n.rd56NoPins, style: AppTypography.bodyMd),
          ),
          _legList(places, lost),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
            child: AppButton(
              label: L10n.rd56ListMode,
              variant: AppButtonVariant.tonal,
              block: true,
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      );
    } else if (_listUp) {
      body = _legList(places, lost);
    } else if (selected != null) {
      body = _placeCard(places, selected, index);
    } else {
      body = const SizedBox.shrink();
    }
    return GestureDetector(
      onPanUpdate: _onSheetPan,
      child: MeasureSize(
        onChange: (h) {
          if (h > 0 && h != _sheetHeight) setState(() => _sheetHeight = h);
        },
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
          padding: const EdgeInsets.only(bottom: AppSpace.s4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(color: AppColors.border.withValues(alpha: 0.25), blurRadius: 10),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: _listUp ? L10n.rd56Collapse : L10n.rd56Expand,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _listUp = !_listUp),
                  child: SizedBox(
                    height: 24,
                    width: double.infinity,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: const SizedBox(width: 44, height: 4),
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(child: SingleChildScrollView(child: body)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeCard(List<Rd56Place> places, Rd56Place place, int index) {
    final stop = place.stop;
    final rating = ItineraryMockData.ratingOf(stop.name);
    final photos = <String?>[
      if (stop.name == 'Phố cổ') 'hoianst',
      ItineraryEditor.photoOf(stop.name),
    ].where((p) => p != null).cast<String>().toList();
    if (photos.length > 2) photos.removeRange(2, photos.length);
    final city = widget.args.trip.destinations.isEmpty
        ? L10n.tripNewShort
        : widget.args.trip.destinations.first.name;
    final uniquePhotos = photos.toSet().toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  L10n.rd56Counter(index, places.length),
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ),
              AppIconButton(
                icon: Icons.chevron_left,
                label: L10n.rd56PrevPlace,
                onPressed: index > 0 ? () => _step(-1) : null,
              ),
              AppIconButton(
                icon: Icons.chevron_right,
                label: L10n.rd56NextPlace,
                onPressed: index < places.length - 1 ? () => _step(1) : null,
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                padding: const EdgeInsets.symmetric(horizontal: 7),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _dayColor(place.dayIndex),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  place.label,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                    ),
                    Text(
                      _dayTimeline(place),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s2),
          Text(
            rating == null
                ? L10n.rd56UnknownRating
                : '★ ${rating.$1} (${rating.$2}) ${L10n.rd56RatingSeparator} ${Rd56Data.kindLabel(stop.type ?? 3)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: Text(
                  place.located ? fullAddress(ItineraryMockData.addressOf(stop.name, city)) : L10n.rd56NoLocation,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          if (uniquePhotos.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s3),
            SizedBox(
              height: 112,
              child: uniquePhotos.length == 1
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: PlaceImage(name: uniquePhotos.first, width: double.infinity, height: 112),
                    )
                  : Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: PlaceImage(name: uniquePhotos[0], width: double.infinity, height: 112),
                          ),
                        ),
                        const SizedBox(width: AppSpace.s2),
                        Expanded(
                          flex: 2,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: PlaceImage(name: uniquePhotos[1], width: double.infinity, height: 112),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
          const SizedBox(height: AppSpace.s3),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: widget.onSeeStop == null ? L10n.rd56EditPlace : L10n.rd56Detailed,
                  variant: AppButtonVariant.tonal,
                  onPressed: () => _openStop(place),
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: AppButton(
                  label: L10n.directions,
                  icon: Icons.navigation_outlined,
                  onPressed: place.located ? () => _openDirections(place) : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legList(List<Rd56Place> places, List<Rd56Place> lost) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < places.length; i++) ...[
          if (_dayFilter < 0 && places[i].orderInDay == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s1),
              child: Text(
                _startDate == null
                    ? L10n.rd56Day(places[i].dayIndex + 1)
                    : dayMonth(_startDate!.add(Duration(days: places[i].dayIndex))),
                style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
              ),
            ),
          if (i > 0 && places[i].orderInDay > 0 && places[i - 1].dayIndex == places[i].dayIndex)
            Padding(
              padding: const EdgeInsets.fromLTRB(60, AppSpace.s1, AppSpace.s5, AppSpace.s1),
              child: Row(
                children: [
                  Icon(
                    ItineraryMockData.legIcon(places[i - 1].stop.leg),
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(
                    child: Text(
                      _legText(places[i - 1], places[i]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          InkWell(
            onTap: () => places[i].located
                ? _pick(places[i].stop.id)
                : Navigator.pop(context, Rd56SheetAction.editStop),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
              child: Row(
                children: [
                  Container(
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _dayColor(places[i].dayIndex),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      places[i].label,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          places[i].stop.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                        ),
                        if (!places[i].located)
                          Text(
                            L10n.rd56StopOfDay(
                              places[i].orderInDay + 1,
                              places[i].dayIndex + 1,
                            ),
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    clock(places[i].stop.time),
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (lost.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s1),
            child: Text(
              L10n.rd56LostCount(lost.length),
              style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
            ),
          ),
          for (final p in lost)
            InkWell(
              onTap: () => Navigator.pop(context, Rd56SheetAction.editStop),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
                child: Row(
                  children: [
                    Container(
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _dayColor(p.dayIndex),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        p.label,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Text(
                        p.stop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    Text(clock(p.stop.time),
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class MeasureSize extends StatefulWidget {
  const MeasureSize({required this.onChange, required this.child, super.key});

  final ValueChanged<double> onChange;
  final Widget child;

  @override
  State<MeasureSize> createState() => _MeasureSizeState();
}

class _MeasureSizeState extends State<MeasureSize> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) widget.onChange(box.size.height);
    });
    return widget.child;
  }
}
