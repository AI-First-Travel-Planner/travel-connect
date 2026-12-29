import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../itinerary/presentation/rd56/rd56_data.dart';
import '../../../itinerary/presentation/rd56/rd56_painter.dart';
import '../../data/rd02_data.dart';

class Rd02MapView extends StatefulWidget {
  const Rd02MapView({
    super.key,
    required this.state,
    required this.pins,
    required this.onPinTap,
    required this.onMoved,
    required this.fitKey,
  });

  final Rd02State state;
  final List<Rd02Pin> pins;
  final ValueChanged<Rd02Pin> onPinTap;
  final ValueChanged<bool> onMoved;
  final String fitKey;

  @override
  State<Rd02MapView> createState() => Rd02MapViewState();
}

class Rd02MapViewState extends State<Rd02MapView> with TickerProviderStateMixin {
  Rd56Camera? _camera;
  Offset? _basePan;
  double? _baseZoom;
  Offset? _firstFocal;
  bool _gestureMoved = false;
  AnimationController? _glide;
  Animation<Rd56Camera>? _glideCamera;
  String? _fitKey;

  @override
  void initState() {
    super.initState();
    _fitKey = widget.fitKey;
  }

  Rd56MapBase get _base => Rd02Data.baseOf(widget.state.city);

  Offset spin(Offset p) => _base.spinXY(p.dx, p.dy);

  Rd56Camera fitCamera() {
    final points = widget.pins
        .map((p) => p.point)
        .where((q) => (q.dx - 980) * (q.dx - 980) +
                (q.dy - 1180) * (q.dy - 1180) <
            520 * 520)
        .toList();
    final all = points.isEmpty ? widget.pins.map((p) => p.point).toList() : points;
    final spun = all.map((p) => spin(p)).toList();
    if (spun.isEmpty) spun.add(spin(Offset(980, _base.yAxis)));
    final xs = spun.map((p) => p.dx).toList();
    final ys = spun.map((p) => p.dy).toList();
    final x0 = xs.reduce(min);
    final x1 = xs.reduce(max);
    final y0 = ys.reduce(min);
    final y1 = ys.reduce(max);
    final z = max(
      0.3,
      min(
        min(
          (widget.state.layer == 2 ? 150.0 : 280.0) / (x1 - x0).abs().clamp(1.0, 10000.0),
          190.0 / (y1 - y0).abs().clamp(1.0, 10000.0),
        ),
        1.0,
      ),
    );
    return Rd56Camera(MediaQuery.sizeOf(context).width / 2 - z * (x0 + x1) / 2, 300 - z * (y0 + y1) / 2, z);
  }

  Rd56Camera? get camera => _camera;

  void glideTo(Rd56Camera target) {
    _glide?.dispose();
    final from = _camera ?? target;
    _glide = AnimationController(duration: AppMotion.base, vsync: this);
    _glideCamera = _CameraTween(begin: from, end: target).animate(CurvedAnimation(parent: _glide!, curve: AppMotion.easeStandard));
    _glide!.addListener(() {
      if (!mounted || _glideCamera == null) return;
      setState(() => _camera = _glideCamera!.value);
    });
    _glide!.forward();
  }

  void centerOn(Offset point, {double zoom = 1.0}) {
    final size = MediaQuery.sizeOf(context);
    final p = spin(point);
    final visibleHeight = max(size.height - 410.0, 160.0);
    glideTo(Rd56Camera(
      size.width / 2 - zoom * p.dx,
      292 + (visibleHeight - 292) / 2 - zoom * p.dy,
      zoom,
    ));
  }

  void _setCamera(Rd56Camera value) {
    if (!mounted) return;
    setState(() => _camera = value);
  }

  void _onScaleStart(ScaleStartDetails details) {
    _glide?.stop();
    _basePan = _camera == null ? null : Offset(_camera!.x, _camera!.y);
    _baseZoom = _camera?.z;
    _firstFocal = details.focalPoint;
    _gestureMoved = false;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final basePan = _basePan;
    final baseZoom = _baseZoom;
    if (basePan == null || baseZoom == null || _firstFocal == null) return;
    final panDx = details.focalPoint.dx - _firstFocal!.dx;
    final panDy = details.focalPoint.dy - _firstFocal!.dy;
    if (!_gestureMoved &&
        (panDx.abs() > 4 || panDy.abs() > 4 || (details.scale - 1.0).abs() > 0.02)) {
      _gestureMoved = true;
    }
    if (!_gestureMoved) return;
    final z = (baseZoom * details.scale).clamp(0.12, 2.4);
    final ratio = z / baseZoom;
    final focal = details.localFocalPoint;
    _setCamera(Rd56Camera(
      focal.dx - (focal.dx - basePan.dx) * ratio + panDx,
      focal.dy - (focal.dy - basePan.dy) * ratio + panDy,
      z,
    ));
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (_gestureMoved) widget.onMoved(true);
    _basePan = null;
    _baseZoom = null;
    _firstFocal = null;
  }

  @override
  void didUpdateWidget(Rd02MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.fitKey != _fitKey || widget.state.city != oldWidget.state.city) {
      _fitKey = widget.fitKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        glideTo(fitCamera());
      });
    }
  }

  @override
  void dispose() {
    _glide?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cam = _camera ?? fitCamera();
    _camera = cam;
    final color = AppColors.mapDay[widget.state.layer % AppColors.mapDay.length];
    final shown = _visibleLabels(widget.pins, cam);
    final userPoint = widget.state.location == true
        ? cam.project(spin(Offset(980, _base.yAxis)))
        : null;

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: _onScaleStart,
          onScaleUpdate: _onScaleUpdate,
          onScaleEnd: _onScaleEnd,
          child: CustomPaint(
            painter: Rd56Painter(
              base: _base,
              camera: cam,
              routes: const [],
              showSmallRoads: cam.z >= 0.6,
              isSea: _base.sea != null && _base.sea!.isNotEmpty,
            ),
            size: Size.infinite,
          ),
        ),
        Positioned.fill(child: Rd56MapLabels(base: _base, camera: cam)),
        for (var i = 0; i < widget.pins.length; i++)
          _PinMarker(
            pin: widget.pins[i],
            position: cam.project(spin(widget.pins[i].point)),
            color: color,
            showLabel: shown.contains(i),
            onTap: () => widget.onPinTap(widget.pins[i]),
          ),
        if (userPoint != null)
          Positioned(
            left: userPoint.dx - 10,
            top: userPoint.dy - 10,
            child: IgnorePointer(
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 3),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Set<int> _visibleLabels(List<Rd02Pin> pins, Rd56Camera cam) {
    final projected = pins.map((p) => cam.project(spin(p.point))).toList();
    final widths = pins.map((p) => p.name.length * 3.7 + 4).toList();
    final shown = <int>{};
    for (var i = 0; i < pins.length; i++) {
      final p = projected[i];
      var hit = false;
      for (final j in shown) {
        final q = projected[j];
        if ((q.dx - p.dx).abs() < widths[j] + widths[i] &&
            (q.dy - p.dy).abs() < 20) {
          hit = true;
          break;
        }
      }
      if (!hit) {
        for (var j = 0; j < projected.length; j++) {
          if (j == i) continue;
          final q = projected[j];
          if ((q.dx - p.dx).abs() < widths[i] + 17 &&
              q.dy > p.dy + 2 &&
              q.dy < p.dy + 54) {
            hit = true;
            break;
          }
        }
      }
      if (!hit) shown.add(i);
    }
    return shown;
  }
}

class _CameraTween extends Tween<Rd56Camera> {
  _CameraTween({required super.begin, required super.end});

  @override
  Rd56Camera lerp(double t) {
    final a = begin!;
    final b = end!;
    return Rd56Camera(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t);
  }
}

class _PinMarker extends StatelessWidget {
  const _PinMarker({
    required this.pin,
    required this.position,
    required this.color,
    required this.showLabel,
    required this.onTap,
  });

  final Rd02Pin pin;
  final Offset position;
  final Color color;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final face = pin.face;
    final size = face == null ? 34.0 : 44.0;
    final badge = Center(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: face == null ? color : AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.surface, width: 3),
          boxShadow: AppShadows.card,
        ),
        child: face == null
            ? Icon(pin.icon, size: 16, color: AppColors.onPrimary)
            : Text(
                face,
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
    return Stack(
      alignment: Alignment.topLeft,
      children: [
        Positioned(
          left: position.dx - AppSize.touchMin / 2,
          top: position.dy - AppSize.touchMin / 2,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Semantics(
              button: true,
              label: '${L10n.rd02Pin} ${pin.name}',
              child: SizedBox(
                width: AppSize.touchMin,
                height: AppSize.touchMin,
                child: Center(child: badge),
              ),
            ),
          ),
        ),
        if (showLabel)
          Positioned(
            left: position.dx - 85,
            top: position.dy + (face == null ? 19 : 24),
            child: IgnorePointer(
              child: SizedBox(
                width: 170,
                child: Text(
                  pin.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
