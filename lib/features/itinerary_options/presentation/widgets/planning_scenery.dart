import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_illustration.dart';

class PlanningScenery extends StatelessWidget {
  const PlanningScenery({super.key, required this.step, this.from, this.progress = 1});
  final int step;
  final int? from;
  final double progress;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(painter: _Landscape((from ?? step) - 1, step - 1, progress), child: const SizedBox.expand()),
  );
}

class _Landscape extends CustomPainter {
  const _Landscape(this.a, this.b, this.t);
  final int a, b;
  final double t;
  static const stops = [
    [0.0, .62, 1.0],
    [0.0, .55, 1.0],
    [0.0, .48, .72],
    [0.0, .6, 1.0],
  ];
  static const centers = [Offset(94, 288), Offset(178, 134), Offset(290, 276), Offset(259, 119)];
  static const stars = [
    Offset(30, 70),
    Offset(84, 120),
    Offset(130, 62),
    Offset(178, 150),
    Offset(60, 190),
    Offset(320, 180),
    Offset(300, 60),
    Offset(210, 48),
    Offset(340, 110),
    Offset(110, 230),
  ];
  // HL trong prototype, hệ toạ độ 720 × 360.
  static final hills = [
    Path()
      ..moveTo(0, 360)
      ..lineTo(0, 150)
      ..lineTo(70, 70)
      ..lineTo(120, 120)
      ..lineTo(190, 30)
      ..lineTo(262, 128)
      ..lineTo(310, 84)
      ..lineTo(360, 150)
      ..lineTo(430, 70)
      ..lineTo(480, 120)
      ..lineTo(550, 30)
      ..lineTo(622, 128)
      ..lineTo(670, 84)
      ..lineTo(720, 150)
      ..lineTo(720, 360)
      ..close(),
    Path()
      ..moveTo(0, 360)
      ..lineTo(0, 210)
      ..cubicTo(60, 130, 110, 150, 160, 190)
      ..cubicTo(210, 230, 270, 110, 360, 210)
      ..cubicTo(450, 310, 470, 150, 520, 190)
      ..cubicTo(570, 230, 630, 110, 720, 210)
      ..lineTo(720, 360)
      ..close(),
    Path()
      ..moveTo(0, 360)
      ..lineTo(0, 270)
      ..cubicTo(70, 210, 130, 220, 190, 262)
      ..cubicTo(250, 304, 300, 230, 360, 270)
      ..cubicTo(420, 310, 490, 220, 550, 262)
      ..cubicTo(610, 304, 660, 230, 720, 270)
      ..lineTo(720, 360)
      ..close(),
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colorT = const Interval(0, 2 / 3, curve: Curves.ease).transform(t);
    final orbT = const Interval(0, 5 / 6, curve: Curves.fastOutSlowIn).transform(t);
    List<Color> mix(List<List<Color>> palette) => [
      for (var i = 0; i < 3; i++) Color.lerp(palette[a][i], palette[b][i], colorT)!,
    ];
    final sky = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: mix(AppIllustration.skies),
      stops: [for (var i = 0; i < 3; i++) lerpDouble(stops[a][i], stops[b][i], colorT)!],
    );
    canvas.drawRect(rect, Paint()..shader = sky.createShader(rect));
    canvas.save();
    canvas.clipRect(rect);
    const height = 510.0;
    final sx = size.width / 360;
    final sy = size.height / height;
    canvas.scale(sx, sy);
    canvas.save();
    // Giữ mặt trời, trăng và sao tròn cả khi tờ trắng mở rộng.
    canvas.scale(1, sx / sy);
    Offset pointAt(Offset p) => Offset(p.dx, p.dy * sy / sx);
    final light = lerpDouble(a == 3 ? 0.9 : 0, b == 3 ? 0.9 : 0, colorT)!;
    final paint = Paint()..color = AppIllustration.onPhoto.withValues(alpha: light);
    for (final (i, point) in stars.indexed) {
      canvas.drawCircle(pointAt(point), i % 3 == 0 ? 2 : 1.3, paint);
    }
    final center = pointAt(Offset.lerp(centers[a], centers[b], orbT)!);
    final radius = lerpDouble(a == 3 ? 27 : 38, b == 3 ? 27 : 38, orbT)!;
    final color = Color.lerp(AppIllustration.orbs[a], AppIllustration.orbs[b], orbT)!;
    final halo = lerpDouble(a == 3 ? .1 : .2, b == 3 ? .1 : .2, orbT)!;
    canvas.drawCircle(center, radius * 1.45, paint..color = color.withValues(alpha: halo));
    canvas.drawCircle(center, radius, paint..color = color);
    canvas.restore();
    final colors = mix(AppIllustration.hills);
    final offset = lerpDouble(a, b, Curves.fastOutSlowIn.transform(t))!;
    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.translate(-offset * const [24, 56, 100][i], height - 360);
      canvas.drawPath(hills[i], paint..color = colors[i]);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Landscape old) => a != old.a || b != old.b || t != old.t;
}
