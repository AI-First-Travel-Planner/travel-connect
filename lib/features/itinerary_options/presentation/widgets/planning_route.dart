import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_illustration.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/plan_step.dart';

const _stepIcons = [Icons.checklist, Icons.place_outlined, Icons.route, Icons.account_balance_wallet_outlined];

/// Trạm của [step] khi đang ở bước [current]: đã xong, đang làm hoặc chưa tới. Dùng cho cung đường và danh sách bốn bước.
class PlanningStop extends StatelessWidget {
  const PlanningStop({super.key, required this.step, required this.current});

  final int step;
  final int current;

  static const size = 36.0;

  @override
  Widget build(BuildContext context) {
    final done = step < current;
    final active = step == current;
    final (background, foreground) = done
        ? (AppColors.primary, AppColors.onPrimary)
        : active
        ? (AppColors.ai, AppIllustration.shadow)
        : (AppColors.surface, AppColors.textMuted);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: done || active ? AppColors.surface : AppColors.surfaceVariant, width: 2),
        boxShadow: active ? AppShadows.card : null,
      ),
      child: Icon(done ? Icons.check : _stepIcons[step - 1], size: 18, color: foreground),
    );
  }
}

/// Cung đường bốn trạm. Không có số phần trăm; đoạn tới trạm kế tiếp có chấm chạy.
class PlanningRoute extends StatefulWidget {
  const PlanningRoute({super.key, required this.step});

  final int step;

  @override
  State<PlanningRoute> createState() => _PlanningRouteState();
}

class _PlanningRouteState extends State<PlanningRoute> with TickerProviderStateMixin {
  static const _height = 92.0;
  static const _baseWidth = 320.0;
  static const _stops = [Offset(24, 60), Offset(115, 32), Offset(206, 60), Offset(296, 32)];
  static const _activeScale = 1.36;

  /// Số đoạn đã tô xanh: 0 ở bước 1, 3 ở bước 4.
  late final AnimationController _fill = AnimationController(
    vsync: this,
    upperBound: (planStepCount - 1).toDouble(),
    value: _target,
  );
  late final AnimationController _halo = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  late final AnimationController _flow = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _still = false;

  double get _target => (widget.step - 1).toDouble();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _halo.reset();
      _flow.reset();
      _fill.value = _target;
    } else {
      if (!_halo.isAnimating) _halo.repeat();
      if (!_flow.isAnimating) _flow.repeat();
    }
  }

  @override
  void didUpdateWidget(PlanningRoute old) {
    super.didUpdateWidget(old);
    if (old.step == widget.step) return;
    if (_still) {
      _fill.value = _target;
    } else {
      _fill.animateTo(_target, duration: const Duration(seconds: 1), curve: AppMotion.easeStandard);
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    _halo.dispose();
    _flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: _height,
          child: LayoutBuilder(
            builder: (context, box) {
              final scale = box.maxWidth / _baseWidth;
              final stops = [for (final s in _stops) Offset(s.dx * scale, s.dy)];
              return CustomPaint(
                painter: _RoutePainter(
                  stops: stops,
                  step: widget.step,
                  fill: _fill,
                  halo: _halo,
                  flow: _flow,
                  still: _still,
                  activeRadius: PlanningStop.size / 2 * _activeScale,
                  base: AppColors.surfaceVariant,
                  end: AppColors.primary,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < stops.length; i++)
                      Positioned(
                        left: stops[i].dx - PlanningStop.size / 2,
                        top: stops[i].dy - PlanningStop.size / 2,
                        child: AnimatedScale(
                          scale: i + 1 == widget.step ? _activeScale : 1,
                          duration: _still ? Duration.zero : AppMotion.spring,
                          curve: Curves.easeOutBack,
                          child: PlanningStop(step: i + 1, current: widget.step),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({
    required this.stops,
    required this.step,
    required this.fill,
    required this.halo,
    required this.flow,
    required this.still,
    required this.activeRadius,
    required this.base,
    required this.end,
  }) : super(repaint: Listenable.merge([fill, halo, flow]));

  final List<Offset> stops;
  final int step;
  final Animation<double> fill;
  final Animation<double> halo;
  final Animation<double> flow;
  final bool still;
  final double activeRadius;
  final Color base;
  final Color end;

  static const _dotGap = 11.0;

  Path _segment(int i) {
    final a = stops[i];
    final b = stops[i + 1];
    final mid = (a.dx + b.dx) / 2;
    return Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final segments = [for (var i = 0; i < stops.length - 1; i++) _segment(i)];
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8
      ..color = base;
    for (final s in segments) {
      canvas.drawPath(s, line);
    }

    final done = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8
      ..shader = LinearGradient(
        colors: [AppIllustration.routeStart, end],
      ).createShader(Rect.fromLTRB(stops.first.dx, 0, stops.last.dx, size.height));
    for (var i = 0; i < segments.length; i++) {
      final part = (fill.value - i).clamp(0.0, 1.0);
      if (part == 0) break;
      final metric = segments[i].computeMetrics().single;
      canvas.drawPath(metric.extractPath(0, metric.length * part), done);
    }

    // Chấm chạy trên đoạn tới trạm kế tiếp.
    if (step < stops.length) {
      final metric = segments[step - 1].computeMetrics().single;
      final dot = Paint()..color = AppIllustration.routeFlow;
      for (var at = flow.value * _dotGap; at < metric.length; at += _dotGap) {
        canvas.drawCircle(metric.getTangentForOffset(at)!.position, 2, dot);
      }
    }

    // Quầng của trạm đang làm.
    if (!still) {
      final t = Curves.easeOut.transform(halo.value);
      canvas.drawCircle(
        stops[step - 1],
        activeRadius * (1 + 0.75 * t),
        Paint()..color = AppColors.ai.withValues(alpha: 0.55 * (1 - t)),
      );
    }
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.step != step || old.still != still || old.base != base || old.end != end || old.stops.last != stops.last;
}
