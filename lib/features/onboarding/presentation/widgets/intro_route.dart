import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_illustration.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';

const kIntroRoutePoints = [Offset(12, 46), Offset(156, 30), Offset(300, 14)];
const kIntroRouteSize = Size(312, 72);

class IntroRoute extends StatefulWidget {
  const IntroRoute({super.key, required this.width, required this.index, required this.labels});

  final double width;
  final int index;
  final List<String> labels;

  @override
  State<IntroRoute> createState() => _IntroRouteState();
}

class _IntroRouteState extends State<IntroRoute> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  double _from = 0;
  double _to = 0;

  @override
  void initState() {
    super.initState();
    _from = _to = widget.index / 2;
  }

  @override
  void didUpdateWidget(IntroRoute oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _from = _value;
    _to = widget.index / 2;
    _c.forward(from: 0);
  }

  double get _value => _from + (_to - _from) * AppMotion.easeStandard.transform(_c.value);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.width.isFinite && widget.width > 0 ? widget.width : 0.0;
    return SizedBox(
      width: width,
      height: 100,
      child: width == 0
          ? const SizedBox.shrink()
          : AnimatedBuilder(
              animation: _c,
              builder: (context, _) => CustomPaint(
                painter: _RoutePainter(progress: _value, index: widget.index, labels: widget.labels),
              ),
            ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({required this.progress, required this.index, required this.labels});

  final double progress;
  final int index;
  final List<String> labels;

  static Path get path => Path()
    ..moveTo(12, 46)
    ..quadraticBezierTo(84, -4, 156, 30)
    ..quadraticBezierTo(228, 64, 300, 14);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || labels.length < kIntroRoutePoints.length) return;
    final scale = size.width / kIntroRouteSize.width;
    canvas.save();
    canvas.scale(scale);

    final metric = path.computeMetrics().first;
    final length = metric.length;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = AppColors.onPrimary.withValues(alpha: 0.7);

    for (var d = 0.0; d < length; d += 8) {
      canvas.drawPath(metric.extractPath(d, math.min(d + 1, length)), track);
    }

    final flown = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.warning;
    canvas.drawPath(metric.extractPath(0, length * progress), flown);

    for (var k = 0; k < kIntroRoutePoints.length; k++) {
      final on = index >= k;
      final p = kIntroRoutePoints[k];
      canvas.drawCircle(p, 6, Paint()..color = on ? AppColors.warning : AppColors.textPrimary);
      canvas.drawCircle(
        p,
        6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.onPrimary,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: labels[k],
          style: AppTypography.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: on ? AppColors.onPrimary : AppColors.onPrimary.withValues(alpha: 0.7),
            shadows: const [Shadow(color: AppIllustration.shadow, blurRadius: 6, offset: Offset(0, 1))],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = k == 0
          ? p.dx - 12
          : k == kIntroRoutePoints.length - 1
              ? p.dx - tp.width + 12
              : p.dx - tp.width / 2;
      tp.paint(canvas, Offset(x, p.dy + 16));
    }

    final tangent = metric.getTangentForOffset(length * progress);
    if (tangent != null) {
      const icon = Icons.flight;
      final plane = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: AppTypography.headline.copyWith(
            fontFamily: icon.fontFamily,
            color: AppColors.onPrimary,
            shadows: const [Shadow(color: AppIllustration.shadow, blurRadius: 6, offset: Offset(0, 2))],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(tangent.position.dx, tangent.position.dy);
      canvas.rotate(tangent.angle + math.pi / 2);
      plane.paint(canvas, Offset(-plane.width / 2, -plane.height / 2));
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.index != index || oldDelegate.labels != labels;
}