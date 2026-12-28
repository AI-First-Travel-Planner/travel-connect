import 'dart:math';

import 'package:flutter/material.dart';

import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/features/itinerary/data/rd15_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_painter.dart';

class Rd15Frame {
  const Rd15Frame({
    required this.camera,
    required this.mascot,
    required this.trails,
    required this.dayIndex,
    required this.timeMinutes,
    required this.dayTransition,
    required this.mode,
    required this.distanceKm,
    required this.moving,
    required this.stop,
    this.nextStop,
  });

  final Rd56Camera camera;
  final Offset mascot;
  final List<Rd15Trail> trails;
  final int dayIndex;
  final int timeMinutes;
  final String? dayTransition;
  final LegMode? mode;
  final String? distanceKm;
  final bool moving;
  final Rd15StopPoint? stop;
  final Rd15StopPoint? nextStop;
}

class Rd15Trail {
  const Rd15Trail(this.points, this.color, this.progress);

  final List<Offset> points;
  final Color color;
  final double progress;
}

abstract final class Rd15CameraMath {
  static Rd56Camera fit(
    Rd56MapBase base,
    List<Offset> points,
    Size size,
  ) {
    final shifted = points.isEmpty ? const [Offset(980, 1180)] : points;
    final xs = shifted.map((p) => p.dx);
    final ys = shifted.map((p) => p.dy);
    final x0 = xs.reduce(min);
    final x1 = xs.reduce(max);
    final y0 = ys.reduce(min);
    final y1 = ys.reduce(max);
    final usableW = max(120.0, size.width - 48);
    final usableH = max(160.0, size.height - 180);
    final z = min(usableW / max(1.0, x1 - x0), usableH / max(1.0, y1 - y0))
        .clamp(0.12, 1.0);
    return Rd56Camera(
      size.width / 2 - z * (x0 + x1) / 2,
      size.height * 0.48 - z * (y0 + y1) / 2,
      z,
    );
  }

  static Rd56Camera follow(
    Rd56MapBase base,
    Offset at,
    Size size,
    {double zoom = 1.0,
  }) {
    final z = zoom.clamp(0.12, 1.6);
    return Rd56Camera(
      size.width / 2 - z * at.dx,
      size.height * 0.5 - z * at.dy,
      z,
    );
  }
}

class Rd15Painter extends CustomPainter {
  const Rd15Painter({
    required this.base,
    required this.camera,
    required this.frame,
  });

  final Rd56MapBase base;
  final Rd56Camera camera;
  final Rd15Frame frame;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.surface,
    );
    canvas.save();
    canvas.translate(camera.x, camera.y);
    canvas.scale(camera.z);
    canvas.translate(980, 1180);
    canvas.rotate(base.turn * pi / 180);
    canvas.translate(-980, -1180);

    Path parse(String d) {
      final path = Path();
      final tokens = RegExp(r'[A-Za-z]|-?\d+(?:\.\d+)?')
          .allMatches(d)
          .map((m) => m.group(0)!)
          .toList();
      var i = 0;
      var x = 0.0;
      var y = 0.0;
      var lastControl = Offset.zero;
      var lastCmd = '';
      double num() => double.parse(tokens[i++]);
      while (i < tokens.length) {
        final cmd = tokens[i++];
        switch (cmd) {
          case 'M':
            x = num();
            y = num();
            path.moveTo(x, y);
            lastControl = Offset(x, y);
          case 'L':
            x = num();
            y = num();
            path.lineTo(x, y);
            lastControl = Offset(x, y);
          case 'H':
            x = num();
            path.lineTo(x, y);
            lastControl = Offset(x, y);
          case 'V':
            y = num();
            path.lineTo(x, y);
            lastControl = Offset(x, y);
          case 'C':
            final x1 = num(), y1 = num(), x2 = num(), ny2 = num(), nx = num(), ny = num();
            path.cubicTo(x1, y1, x2, ny2, nx, ny);
            lastControl = Offset(x2, ny2);
            x = nx;
            y = ny;
          case 'S':
            final x2 = num(), ny2 = num(), nx = num(), ny = num();
            final mirror = lastCmd == 'C' || lastCmd == 'S'
                ? Offset(2 * x - lastControl.dx, 2 * y - lastControl.dy)
                : Offset(x, y);
            path.cubicTo(mirror.dx, mirror.dy, x2, ny2, nx, ny);
            lastControl = Offset(x2, ny2);
            x = nx;
            y = ny;
          case 'Z':
            path.close();
            lastCmd = cmd;
            continue;
        }
        lastCmd = cmd;
      }
      return path;
    }

    void line(String d, Color color, double width) {
      if (d.isEmpty) return;
      canvas.drawPath(
        parse(d),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width / camera.z
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    if (base.land != null) {
      canvas.drawPath(parse(base.land!), Paint()..color = AppColors.surface);
    }
    if (base.green != null) {
      canvas.drawPath(parse(base.green!), Paint()..color = AppColors.primaryContainer);
    }
    for (final r in base.river) {
      line(r, AppColors.primaryContainer, 84);
    }
    if (base.sea != null && base.sea!.isNotEmpty) {
      canvas.drawPath(parse(base.sea!), Paint()..color = AppColors.primaryContainer);
    }
    line(base.smallRoads(), AppColors.surfaceVariant, 5);
    line(base.main, AppColors.surfaceVariant, 8);

    for (final trail in frame.trails) {
      if (trail.points.length < 2 || trail.progress <= 0) continue;
      final full = Path()..addPolygon(trail.points, false);
      final metrics = full.computeMetrics().iterator;
      if (!metrics.moveNext()) continue;
      final metric = metrics.current;
      final path = metric.extractPath(0, metric.length * trail.progress);
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9 / camera.z
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = trail.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 / camera.z
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant Rd15Painter old) =>
      old.base != base || old.camera != camera || old.frame != frame;
}
