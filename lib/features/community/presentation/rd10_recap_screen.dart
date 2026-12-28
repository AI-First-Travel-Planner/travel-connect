import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../../features/itinerary/data/itinerary_mock_data.dart';
import '../../../features/itinerary/presentation/rd56/rd56_data.dart';
import '../../../features/itinerary/presentation/rd56/rd56_painter.dart';
import '../../trips/data/rd14_data.dart';
import '../data/rd10_data.dart';
import '../data/rd10_logic.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';

class Rd10RecapArgs {
  const Rd10RecapArgs({
    required this.title,
    required this.city,
    required this.days,
    this.start,
  });

  final String title;
  final String city;
  final List<List<Rd10Stop>> days;
  final DateTime? start;
}

class Rd10RecapScreen extends StatefulWidget {
  const Rd10RecapScreen({super.key, required this.args});

  final Rd10RecapArgs args;

  @override
  State<Rd10RecapScreen> createState() => _Rd10RecapScreenState();
}

class _RecapSegment {
  const _RecapSegment({
    required this.kind,
    required this.dayIndex,
    required this.time,
    required this.place,
    required this.duration,
    required this.start,
    this.to,
    this.points = const <Offset>[],
    this.distance = 0,
  });

  final String kind;
  final int dayIndex;
  final int time;
  final Rd10Stop place;
  final double duration;
  final double start;
  final Rd10Stop? to;
  final List<Offset> points;
  final double distance;
}

class _Rd10RecapScreenState extends State<Rd10RecapScreen>
    with SingleTickerProviderStateMixin {
  late final List<_RecapSegment> _segments;
  late final double _total;
  late final Trip _trip;
  late final Rd56MapBase _base;
  late final List<Rd56Place> _places;
  late final AnimationController _controller;
  double _t = 0;
  bool _playing = true;
  double _speed = 1;
  int _dayFilter = -1;
  int _format = 0;

  @override
  void initState() {
    super.initState();
    final start = widget.args.start ?? DateTime(2026, 10, 31);
    _trip = Trip(
      id: -1,
      destinations: [Destination(name: widget.args.city, province: '')],
      start: start,
      end: start.add(Duration(days: max(0, widget.args.days.length - 1))),
      people: 1,
      days: [
        for (var d = 0; d < widget.args.days.length; d++)
          PlanDay(
            date: start.add(Duration(days: d)),
            stops: [
              for (var i = 0; i < widget.args.days[d].length; i++)
                Rd10Logic.toStop(widget.args.days[d][i], id: i + d * 100 + 1)
                  ..leg = i == 0 ? null : LegMode.motorbike,
            ],
          ),
      ],
      stayIndex: 0,
    );
    _base = Rd56Data.baseFor(_trip);
    _places = Rd56Data.placesOf(_trip, -1);
    final located = <(int, int, Rd10Stop, Offset)>[];
    for (var d = 0; d < widget.args.days.length; d++) {
      for (final stop in widget.args.days[d]) {
        final point = _base.positions[stop.name];
        if (point != null) located.add((d, stop.time, stop, _base.spin(point)));
      }
    }
    final list = <_RecapSegment>[];
    var at = 0.0;
    for (var i = 0; i < located.length; i++) {
      final cur = located[i];
      list.add(_RecapSegment(
        kind: 'stay',
        dayIndex: cur.$1,
        time: cur.$2,
        place: cur.$3,
        duration: 1.4,
        start: at,
        points: [cur.$4],
      ));
      at += 1.4;
      final next = i + 1 < located.length ? located[i + 1] : null;
      if (next == null) continue;
      if (next.$1 != cur.$1) {
        list.add(_RecapSegment(
          kind: 'day',
          dayIndex: cur.$1,
          time: cur.$2,
          place: cur.$3,
          duration: 1.2,
          start: at,
          to: next.$3,
          points: [cur.$4, next.$4],
        ));
        at += 1.2;
        continue;
      }
      final pts = _way(cur.$4, next.$4);
      var len = 0.0;
      for (var k = 1; k < pts.length; k++) {
        len += (pts[k] - pts[k - 1]).distance;
      }
      final dur = min(3.2, max(1.6, len / 260));
      list.add(_RecapSegment(
        kind: 'go',
        dayIndex: cur.$1,
        time: cur.$2,
        place: cur.$3,
        duration: dur,
        start: at,
        to: next.$3,
        points: pts,
        distance: len,
      ));
      at += dur;
    }
    _segments = list;
    _total = at;
    _controller = AnimationController(vsync: this)..addListener(_tick);
    if (_segments.isNotEmpty) {
      _controller.repeat();
    } else {
      _playing = false;
    }
  }

  List<Offset> _way(Offset a, Offset b) => [
        a,
        Offset(a.dx + (b.dx - a.dx) * 0.35, a.dy),
        Offset(a.dx + (b.dx - a.dx) * 0.35, b.dy),
        b,
      ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tick() {
    if (!_playing || _total <= 0) return;
    setState(() {
      _t += (1 / 60) * _speed;
      if (_t >= _total) {
        _t = _total;
        _playing = false;
        _controller.stop();
      }
    });
  }

  _RecapSegment? get _segment {
    if (_segments.isEmpty) return null;
    for (final s in _segments) {
      if (_t < s.start + s.duration) return s;
    }
    return _segments.last;
  }

  Offset _along(List<Offset> pts, double f) {
    if (pts.isEmpty) return Offset.zero;
    if (pts.length == 1) return pts.first;
    var len = 0.0;
    for (var i = 1; i < pts.length; i++) {
      len += (pts[i] - pts[i - 1]).distance;
    }
    var r = f * len;
    for (var i = 1; i < pts.length; i++) {
      final d = (pts[i] - pts[i - 1]).distance;
      if (r <= d || i == pts.length - 1) {
        final k = d > 0 ? min(1.0, r / d) : 1.0;
        return Offset.lerp(pts[i - 1], pts[i], k)!;
      }
      r -= d;
    }
    return pts.last;
  }

  String _mmss(double v) =>
      '${(v / 60).floor()}:${(v % 60).floor().toString().padLeft(2, '0')}';

  void _togglePlay() {
    if (_total <= 0) return;
    if (_t >= _total) _t = 0;
    setState(() => _playing = !_playing);
    if (_playing) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  Future<void> _openOptions() async {
    await showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.rd10RecapOptions,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpace.s3),
            Text(
              L10n.rd10RecapSpeed,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s2),
            Wrap(
              spacing: AppSpace.s2,
              children: [
                for (final item in [
                  (L10n.rd10RecapSlow, 0.6),
                  (L10n.rd10RecapNormal, 1.0),
                  (L10n.rd10RecapFast, 1.6),
                ])
                  ChoiceChip(
                    label: Text(item.$1),
                    selected: _speed == item.$2,
                    onSelected: (_) => setState(() => _speed = item.$2),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.s3),
            Text(
              L10n.rd10RecapView,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s2),
            SizedBox(
              height: AppSize.touchMin,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.args.days.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                itemBuilder: (_, i) {
                  final value = i - 1;
                  return ChoiceChip(
                    label: Text(value < 0
                        ? L10n.rd10RecapAllTrip
                        : L10n.rd10DayHeader(value + 1)),
                    selected: _dayFilter == value,
                    onSelected: (_) {
                      setState(() {
                        _dayFilter = value;
                        _t = 0;
                        _playing = false;
                        _controller.stop();
                      });
                      Navigator.of(context).maybePop();
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpace.s2),
            AppButton(
              label: L10n.close,
              block: true,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openExport() async {
    final format = await showAppSheet<int>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.rd10RecapExport,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
              L10n.rd10RecapExportHint,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s3),
            Text(
              L10n.rd10RecapFormat,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
            Row(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpace.s2),
                  Expanded(
                    child: ChoiceChip(
                      label: Text(i == 0 ? L10n.rd10RecapPortrait : L10n.rd10RecapSquare),
                      selected: _format == i,
                      onSelected: (_) => setState(() => _format = i),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpace.s3),
            AppButton(
              label: L10n.rd10RecapMake,
              icon: Icons.video_file_outlined,
              block: true,
              onPressed: () => Navigator.of(context).pop(_format),
            ),
          ],
        ),
      ),
    );
    if (format == null || !mounted) return;
    await showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.rd10RecapDone,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
              L10n.rd10RecapSaved,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              label: L10n.close,
              block: true,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final seg = _segment;
    final colors = AppColors.mapDay;
    final size = MediaQuery.sizeOf(context);
    final placed = _places.where((p) => p.point != null).toList();
    final fitZ = placed.isEmpty
        ? 0.5
        : min(min(250 / max(1.0, _span(placed, true)), 140 / max(1.0, _span(placed, false))), 1.0);
    final inDay = seg != null && (_dayFilter < 0 || seg.dayIndex == _dayFilter);
    final focus = seg == null || !inDay
        ? _base.spinXY(980, 1180)
        : _along(seg.points, seg.kind == 'stay' ? 0 : _ease((_t - seg.start) / seg.duration));
    final z = seg?.kind == 'day' ? 0.7 : fitZ;
    final cam = Rd56Camera(
      size.width / 2 - z * focus.dx,
      size.height * 0.5 - z * focus.dy,
      z,
    );
    final routes = _base.routesOf(_places, (d) => colors[d % colors.length]);
    final time = seg == null
        ? 0
        : seg.kind == 'go'
            ? seg.time + 60 + ((_t - seg.start) / seg.duration * 20).round()
            : seg.time;
    final stop = seg?.to ?? seg?.place;
    final photo = stop == null
        ? null
        : ItineraryMockData.photoOf(stop.name) ?? Rd14Data.photoKeys[stop.name];
    final address = stop == null ? '' : ItineraryMockData.addressOf(stop.name, widget.args.city);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          L10n.rd11Recap,
          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          tooltip: L10n.back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          if (_segments.isNotEmpty)
            IconButton(
              icon: Icon(Icons.tune_outlined, color: AppColors.textPrimary),
              tooltip: L10n.rd10RecapOptions,
              onPressed: _openOptions,
            ),
        ],
      ),
      body: _segments.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.s5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppMascot(mood: MascotMood.think),
                    const SizedBox(height: AppSpace.s3),
                    Text(
                      L10n.rd10RecapNoPlaces,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: AppSpace.s2),
                    Text(
                      L10n.rd10RecapNoPlacesHint,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpace.s4),
                    AppButton(
                      label: L10n.rd10OpenPlan,
                      variant: AppButtonVariant.tonal,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: Rd56Painter(
                            base: _base,
                            camera: cam,
                            routes: routes,
                            showSmallRoads: true,
                            isSea: _base.sea != null,
                          ),
                        ),
                      ),
                      Positioned.fill(child: Rd56MapLabels(base: _base, camera: cam)),
                      Positioned(
                        top: AppSpace.s2,
                        left: AppSpace.s3,
                        right: AppSpace.s3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.s3,
                            vertical: AppSpace.s2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                            boxShadow: AppShadows.card,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      L10n.rd10DayHeader((seg?.dayIndex ?? 0) + 1),
                                      style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                                    ),
                                    Text(
                                      widget.args.title,
                                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.sunny,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpace.s1),
                              Text(
                                clock(time),
                                style: AppTypography.numeralMd.copyWith(color: AppColors.textPrimary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (seg != null && stop != null)
                        Positioned(
                          left: AppSpace.s3,
                          right: AppSpace.s3,
                          bottom: AppSpace.s3,
                          child: Container(
                            padding: const EdgeInsets.all(AppSpace.s3),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.card),
                              boxShadow: AppShadows.sheet,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      seg.kind == 'go'
                                          ? Icons.navigation_outlined
                                          : Icons.check_circle,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: AppSpace.s2),
                                    Text(
                                      seg.kind == 'go'
                                          ? L10n.rd10RecapGoing
                                          : L10n.rd10RecapArrived,
                                      style: AppTypography.bodySm.copyWith(color: AppColors.primary),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpace.s2),
                                Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(AppRadius.md),
                                      child: photo == null
                                          ? SizedBox(
                                              width: 56,
                                              height: 56,
                                              child: Icon(
                                                Icons.place_outlined,
                                                color: AppColors.primary,
                                              ),
                                            )
                                          : PlaceImage(name: photo, width: 56, height: 56),
                                    ),
                                    const SizedBox(width: AppSpace.s3),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            stop.name,
                                            style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            address,
                                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                  child: Row(
                    children: [
                      Semantics(
                        button: true,
                        label: _playing
                            ? L10n.rd10RecapPause
                            : (_t >= _total ? L10n.rd10RecapReplay : L10n.rd10RecapPlay),
                        child: SizedBox(
                          width: AppSize.touchMin,
                          height: AppSize.touchMin,
                          child: IconButton(
                            onPressed: _togglePlay,
                            icon: Icon(
                              _playing
                                  ? Icons.pause
                                  : (_t >= _total ? Icons.replay : Icons.play_arrow),
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Semantics(
                          label: L10n.rd10RecapTimeLabel,
                          child: Slider(
                          value: _t,
                          max: _total,
                          onChanged: (v) {
                            setState(() {
                              _t = v;
                              _playing = false;
                            });
                            _controller.stop();
                          },
                        ),
                        ),
                      ),
                      Text(
                        L10n.rd10RecapTime(_mmss(_t), _mmss(_total)),
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.s4,
                    AppSpace.s2,
                    AppSpace.s4,
                    AppSpace.s4,
                  ),
                  child: AppButton(
                    label: L10n.rd10RecapExport,
                    icon: Icons.video_file_outlined,
                    block: true,
                    onPressed: _openExport,
                  ),
                ),
              ],
            ),
    );
  }

  double _span(List<Rd56Place> places, bool horizontal) {
    final vals = places.map((p) => horizontal ? p.point!.x : p.point!.y).toList();
    return vals.reduce(max) - vals.reduce(min);
  }

  double _ease(double f) => f < 0.5 ? 2 * f * f : 1 - pow(-2 * f + 2, 2) / 2;
}
