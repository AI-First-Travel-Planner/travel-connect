import 'package:flutter/material.dart';

import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/data/rd66_data.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary/data/rd15_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd15/rd15_export_sheet.dart';
import 'package:travel_connect/features/itinerary/presentation/rd15/rd15_painter.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_painter.dart';

class Rd15OpenArgs {
  const Rd15OpenArgs({
    required this.trip,
    this.dayFilter = -1,
    this.initialTime = 0,
    this.autoPlay = false,
  });

  final Trip trip;
  final int dayFilter;
  final double initialTime;
  final bool autoPlay;
}

class Rd15Screen extends StatefulWidget {
  const Rd15Screen({super.key, required this.args});

  final Rd15OpenArgs args;

  static Future<void> open(BuildContext context, Rd15OpenArgs args) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => Rd15Screen(args: args)),
    );
  }

  @override
  State<Rd15Screen> createState() => _Rd15ScreenState();
}

class _Rd15ScreenState extends State<Rd15Screen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Rd15Timeline _timeline;
  Duration _previous = Duration.zero;
  late final Rd56MapBase _base;
  late final Rd15ExportController _export;
  double _t = 0;
  bool _playing = false;
  double _speed = 1.0;
  int _dayFilter = -1;
  int _segmentIndex = -1;

  @override
  void initState() {
    super.initState();
    _dayFilter = widget.args.dayFilter;
    _base = Rd56MapBase.ofTrip(widget.args.trip);
    _timeline = Rd15Data.build(widget.args.trip, _dayFilter);
    _t = widget.args.initialTime.clamp(0.0, _timeline.total);
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..addListener(_tick);
    _export = Rd15ExportController(
      city: Rd66CityName.of(widget.args.trip),
      duration: _timeline.total,
      dayLabel: _dayLabel,
    );
    if (widget.args.autoPlay && _timeline.segments.isNotEmpty && _t < _timeline.total) {
      _playing = true;
      _previous = Duration.zero;
      _controller.repeat();
    }
  }

  String get _dayLabel =>
      _dayFilter < 0 ? L10n.rd15WholeTrip : L10n.rd15Day(_dayFilter + 1);

  @override
  void dispose() {
    _controller.removeListener(_tick);
    _controller.dispose();
    _export.dispose();
    super.dispose();
  }

  void _tick() {
    if (!mounted || !_playing || _timeline.total <= 0) return;
    setState(() {
      final elapsed = _controller.lastElapsedDuration ?? Duration.zero;
      _t += (elapsed - _previous).inMicroseconds * _speed / Duration.microsecondsPerSecond;
      _previous = elapsed;
      if (_t >= _timeline.total) {
        _t = _timeline.total;
        _playing = false;
        _controller.stop();
      }
    });
  }

  void _togglePlay() {
    if (_timeline.total <= 0) return;
    setState(() {
      if (!_playing && _t >= _timeline.total) _t = 0;
      _playing = !_playing;
    });
    if (_playing) {
      _previous = Duration.zero;
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  void _scrub(double value) {
    setState(() {
      _playing = false;
      _t = value.clamp(0.0, _timeline.total);
    });
    _controller.stop();
  }

  Future<void> _openOptions() async {
    if (_playing) _togglePlay();
    await showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(L10n.rd15Options, style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary))),
                AppIconButton(icon: Icons.close, label: L10n.close, onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: AppSpace.s4),
            Text(L10n.rd15Speed, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: AppSpace.s2),
            Wrap(
              spacing: AppSpace.s2,
              children: [
                for (final item in Rd15Data.speeds)
                  AppChip(
                    label: item.$1,
                    selected: _speed == item.$2,
                    onPressed: () {
                      setState(() => _speed = item.$2);
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.s4),
            Text(L10n.rd15View, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: AppSpace.s2),
            SizedBox(
              height: AppSize.touchMin,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.args.trip.days.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                itemBuilder: (_, i) {
                  final value = i - 1;
                  return AppChip(
                    label: value < 0 ? L10n.rd15WholeTrip : L10n.rd15Day(value + 1),
                    selected: _dayFilter == value,
                    onPressed: () {
                      setState(() {
                        _dayFilter = value;
                        _timeline = Rd15Data.build(widget.args.trip, _dayFilter);
                        _t = 0;
                        _segmentIndex = -1;
                        _playing = false;
                      });
                      _controller.stop();
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openExport() async {
    if (_playing) _togglePlay();
    _export.duration = _timeline.total;
    _export.dayLabel = _dayLabel;
    await Rd15ExportSheets.show(context, controller: _export);
    if (mounted) _export.cancel();
  }

  Rd15Frame _frame(Size size) {
    final segments = _timeline.segments;
    if (segments.isEmpty) {
      return Rd15Frame(
        camera: Rd15CameraMath.fit(_base, const [], size),
        mascot: Offset.zero,
        trails: const [],
        dayIndex: 0,
        timeMinutes: 0,
        dayTransition: null,
        mode: null,
        distanceKm: null,
        moving: false,
        stop: null,
      );
    }
    var index = 0;
    for (var i = 0; i < segments.length; i++) {
      if (_t < segments[i].end) {
        index = i;
        break;
      }
      index = i;
    }
    _segmentIndex = index;
    final s = segments[index];
    final f = s.duration > 0 ? ((_t - s.start) / s.duration).clamp(0.0, 1.0) : 1.0;
    final eased = Rd15Data.ease(f);
    final mascot = switch (s.kind) {
      Rd15SegmentKind.go => Rd15Data.along(s.points, s.length, eased),
      Rd15SegmentKind.day => f > 0.5 ? s.points.last : s.points.first,
      Rd15SegmentKind.stay => s.points.first,
    };
    final mascotXY = s.kind == Rd15SegmentKind.go
        ? _base.spinXY(mascot.dx, mascot.dy)
        : mascot;
    final trails = <Rd15Trail>[];
    for (var i = 0; i < segments.length; i++) {
      final seg = segments[i];
      if (seg.kind != Rd15SegmentKind.go) continue;
      final progress = i < index ? 1.0 : i > index ? 0.0 : eased;
      if (progress <= 0) continue;
      trails.add(Rd15Trail(
        seg.points,
        AppColors.mapDay[seg.from.dayIndex % AppColors.mapDay.length],
        progress,
      ));
    }
    final zoom = s.kind == Rd15SegmentKind.day ? 0.55 + (f - 0.5).abs() * 0.9 : 1.0;
    final camera = Rd15CameraMath.follow(_base, mascotXY, size, zoom: zoom);
    final active = s.kind == Rd15SegmentKind.go
        ? s.to!
        : s.kind == Rd15SegmentKind.day && f > 0.5
            ? s.to!
            : s.from;
    final mins = s.mode != null && s.distanceKm != null
        ? Rd66Data.minutesFromLeg(s.mode, s.distanceKm!)
        : (s.to == null ? 0 : (s.to!.stop.time - s.from.stop.time - s.from.stop.length).clamp(0, 1440));
    final clockMinutes = s.kind == Rd15SegmentKind.go
        ? s.from.stop.time + s.from.stop.length + (f * mins).round()
        : active.stop.time;
    final dayTransition = s.kind == Rd15SegmentKind.day
        ? L10n.rd15Day(s.to!.dayIndex + 1)
        : null;
    return Rd15Frame(
      camera: camera,
      mascot: mascotXY,
      trails: trails,
      dayIndex: active.dayIndex,
      timeMinutes: clockMinutes,
      dayTransition: dayTransition,
      mode: s.mode,
      distanceKm: s.distanceKm,
      moving: s.kind == Rd15SegmentKind.go,
      stop: active,
      nextStop: s.to,
    );
  }

  @override
  Widget build(BuildContext context) {
    final city = Rd66CityName.of(widget.args.trip);
    final ended = !_playing && _t >= _timeline.total;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: AppIconButton(
          icon: Icons.arrow_back,
          label: L10n.back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(L10n.rd15Title, style: AppTypography.titleLg),
        actions: [
          if (_timeline.segments.isNotEmpty || _dayFilter >= 0)
            AppIconButton(
              icon: Icons.tune,
              label: L10n.rd15Options,
              onPressed: _openOptions,
            ),
        ],
      ),
      body: _timeline.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppMascot(size: 120, mood: MascotMood.think),
                    const SizedBox(height: AppSpace.s3),
                    Text(L10n.rd15EmptyTitle, style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(height: AppSpace.s2),
                    Text(L10n.rd15EmptyBody, textAlign: TextAlign.center, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpace.s5),
                    AppButton(
                      label: L10n.rd15OpenItinerary,
                      variant: AppButtonVariant.tonal,
                      onPressed: () {
                        Navigator.of(context).pushReplacement<void, void>(
                          MaterialPageRoute<void>(
                            builder: (_) => ItineraryScreen(trip: widget.args.trip),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            )
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final size = constraints.biggest;
                        final frame = _frame(size);
                        final current = _segmentIndex >= 0 ? _timeline.segments[_segmentIndex] : null;
                        final cardStop = frame.moving ? frame.nextStop : frame.stop;
                        final cardAddress = cardStop == null || cardStop.stop.address.isEmpty
                            ? L10n.rd15AddressUnknown
                            : fullAddress(cardStop.stop.address);
                        final travelText = frame.mode != null && frame.distanceKm != null
                            ? '${Rd56Data.legModeLabel(frame.mode!)} · ${frame.distanceKm}'
                            : L10n.rd15Walking;
                        return Container(
                          margin: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, 0),
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.sheet),
                            boxShadow: [BoxShadow(color: AppColors.border.withValues(alpha: 0.14), blurRadius: 14, offset: const Offset(0, 4))],
                          ),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: Rd15Painter(
                                    base: _base,
                                    camera: frame.camera,
                                    frame: frame,
                                  ),
                                ),
                              ),
                              Positioned.fill(child: Rd56MapLabels(base: _base, camera: frame.camera)),
                              for (final p in _timeline.points)
                                _Pin(
                                  point: p,
                                  base: _base,
                                  camera: frame.camera,
                                  color: AppColors.mapDay[p.dayIndex % AppColors.mapDay.length],
                                  label: '${p.orderInDay + 1}',
                                ),
                              Positioned(
                                left: 0,
                                top: 0,
                                child: Transform.translate(
                                  offset: frame.camera.project(frame.mascot) - const Offset(30, 76),
                                  child: IgnorePointer(
                                    child: SizedBox(
                                      width: 60,
                                      child: AppMascot(size: 60, mood: MascotMood.happy),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                top: 0,
                                child: Transform.translate(
                                  offset: frame.camera.project(frame.mascot) - const Offset(16, 16),
                                  child: IgnorePointer(
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: AppColors.surface, width: 3),
                                      ),
                                      child: Icon(frame.moving ? Icons.directions : Icons.location_on, size: 16, color: AppColors.onPrimary),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: AppSpace.s3,
                                left: AppSpace.s3,
                                right: AppSpace.s3,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _Pill(
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              L10n.rd15Day(frame.dayIndex + 1),
                                              style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                                            ),
                                            const SizedBox(width: AppSpace.s2),
                                            Flexible(
                                              child: Text(
                                                city,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpace.s2),
                                    _Pill(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.sunny, size: 18, color: AppColors.warning),
                                          const SizedBox(width: AppSpace.s1),
                                          Text(
                                            clock(frame.timeMinutes),
                                            style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (frame.dayTransition != null)
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s6, vertical: AppSpace.s4),
                                    decoration: BoxDecoration(
                                      color: AppColors.textPrimary.withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(AppRadius.card),
                                    ),
                                    child: Text(
                                      frame.dayTransition!,
                                      style: AppTypography.display.copyWith(color: AppColors.onPrimary),
                                    ),
                                  ),
                                ),
                              Positioned(
                                left: AppSpace.s3,
                                right: AppSpace.s3,
                                bottom: AppSpace.s3,
                                child: current == null || frame.dayTransition != null
                                    ? const SizedBox.shrink()
                                    : Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: AppSpace.s2,
                                            runSpacing: AppSpace.s1,
                                            children: [
                                              _Chip(text: L10n.rd15Day(frame.dayIndex + 1), icon: Icons.calendar_today_outlined),
                                              if (frame.moving)
                                                _Chip(text: travelText, icon: Icons.directions, primary: true)
                                              else
                                                _Chip(text: L10n.rd15Arrived, icon: Icons.check_circle, success: true),
                                              if (frame.moving)
                                                _Chip(text: L10n.rd15GoingTo, icon: Icons.navigation, ai: true),
                                            ],
                                          ),
                                          const SizedBox(height: AppSpace.s2),
                                          _PlaceCard(
                                            name: cardStop?.stop.name ?? '',
                                            address: cardAddress,
                                            city: city,
                                          ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, AppSpace.s5, 0),
                    child: Row(
                      children: [
                        AppIconButton(
                          icon: ended
                              ? Icons.replay
                              : _playing
                                  ? Icons.pause
                                  : Icons.play_arrow,
                          label: ended
                              ? L10n.rd15Replay
                              : _playing
                                  ? L10n.rd15Pause
                                  : L10n.rd15Play,
                          onPressed: _togglePlay,
                        ),
                        Expanded(
                          child: Semantics(
                            label: L10n.rd15TimelineLabel,
                            child: Slider(
                              value: _t,
                              max: _timeline.total,
                              onChanged: _scrub,
                            ),
                          ),
                        ),
                        Text(
                          L10n.rd15TimeRange(
                            Rd15Data.mmss(_t),
                            Rd15Data.mmss(_timeline.total),
                          ),
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
                    child: AppButton(
                      label: L10n.rd15Export,
                      icon: Icons.video_file_outlined,
                      block: true,
                      onPressed: _openExport,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

abstract final class Rd66CityName {
  static String of(Trip trip) => trip.destinations.isEmpty
      ? trip.title
      : trip.destinations.first.name;
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.point,
    required this.base,
    required this.camera,
    required this.color,
    required this.label,
  });

  final Rd15StopPoint point;
  final Rd56MapBase base;
  final Rd56Camera camera;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      top: 0,
      child: Transform.translate(
        offset: camera.project(base.spin(point.point)) - const Offset(12, 12),
        child: IgnorePointer(
          child: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface, width: 2),
            ),
            child: Text(label, style: AppTypography.micro.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s1, AppSpace.s3 + 2, AppSpace.s1),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: child,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.text,
    required this.icon,
    this.primary = false,
    this.success = false,
    this.ai = false,
  });

  final String text;
  final IconData icon;
  final bool primary;
  final bool success;
  final bool ai;

  @override
  Widget build(BuildContext context) {
    final bg = primary
        ? AppColors.primary
        : success
            ? AppColors.success
            : ai
                ? AppColors.primaryContainer
                : AppColors.surface.withValues(alpha: 0.94);
    final fg = primary || success ? AppColors.onPrimary : AppColors.textPrimary;
    return Container(
      constraints: const BoxConstraints(minHeight: 30),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: AppSpace.s1),
          Text(text, style: AppTypography.caption.copyWith(color: fg, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.name, required this.address, required this.city});

  final String name;
  final String address;
  final String city;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.s2 + 2),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(14),
            ),
            child: PlaceImage(name: PlaceImage.keyFor(city), width: 64, height: 64),
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpace.s1),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpace.s1),
                    Expanded(
                      child: Text(address, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
