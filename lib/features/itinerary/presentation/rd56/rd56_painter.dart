import 'dart:math';

import 'package:flutter/material.dart';

import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_data.dart';

class Rd56Painter extends CustomPainter {
  const Rd56Painter({
    required this.base,
    required this.camera,
    required this.routes,
    required this.showSmallRoads,
    required this.isSea,
  });

  final Rd56MapBase base;
  final Rd56Camera camera;
  final List<Rd56Route> routes;
  final bool showSmallRoads;
  final bool isSea;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = isSea ? AppColors.primaryContainer : AppColors.surface,
    );
    canvas.save();
    canvas.translate(camera.x, camera.y);
    canvas.scale(camera.z);
    canvas.translate(980, 1180);
    canvas.rotate(base.turn * pi / 180);
    canvas.translate(-980, -1180);
    Path parse(String d) {
      final path = Path();
      final tokens =
          RegExp(r'[A-Za-z]|-?\d+(?:\.\d+)?').allMatches(d).map((m) => m.group(0)!).toList();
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
            final x1 = num(), y1 = num(), x2 = num(), y2 = num(), nx = num(), ny = num();
            path.cubicTo(x1, y1, x2, y2, nx, ny);
            lastControl = Offset(x2, y2);
            x = nx;
            y = ny;
          case 'S':
            final x2 = num(), y2 = num(), nx = num(), ny = num();
            final mirror = lastCmd == 'C' || lastCmd == 'S'
                ? Offset(2 * x - lastControl.dx, 2 * y - lastControl.dy)
                : Offset(x, y);
            path.cubicTo(mirror.dx, mirror.dy, x2, y2, nx, ny);
            lastControl = Offset(x2, y2);
            x = nx;
            y = ny;
          case 'Z':
            path.close();
            lastControl = Offset(x, y);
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
    if (showSmallRoads) {
      line(base.smallRoads(), AppColors.surfaceVariant, 5);
    }
    line(base.main, AppColors.surfaceVariant, showSmallRoads ? 8 : 5);
    for (final route in routes) {
      line(route.path, AppColors.surface, 9);
      line(route.path, route.color, 5);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant Rd56Painter old) =>
      old.base != base ||
      old.camera != camera ||
      old.routes != routes ||
      old.showSmallRoads != showSmallRoads ||
      old.isSea != isSea;
}

class Rd56Camera {
  const Rd56Camera(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  Offset project(Offset p) => Offset(x + z * p.dx, y + z * p.dy);

  @override
  bool operator ==(Object other) =>
      other is Rd56Camera && other.x == x && other.y == y && other.z == z;

  @override
  int get hashCode => Object.hash(x, y, z);
}

class Rd56Route {
  const Rd56Route(this.path, this.color);

  final String path;
  final Color color;
}

class Rd56MapLabels extends StatelessWidget {
  const Rd56MapLabels({super.key, required this.base, required this.camera});

  final Rd56MapBase base;
  final Rd56Camera camera;

  @override
  Widget build(BuildContext context) {
    final far = camera.z < 0.6;
    return Stack(
      children: [
        for (final label in base.labels)
          if (!far || !label.$4)
            Positioned(
              left: 0,
              top: 0,
              child: Transform.translate(
                offset: camera.project(base.spinXY(label.$2, label.$3)) - const Offset(80, 10),
                child: IgnorePointer(
                  child: SizedBox(
                    width: 160,
                    child: Text(
                      label.$1,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class Rd56Pin extends StatelessWidget {
  const Rd56Pin({
    super.key,
    required this.name,
    required this.label,
    required this.color,
    required this.selected,
    required this.allDays,
    required this.labelAbove,
    required this.onTap,
  });

  final String name;
  final String label;
  final Color color;
  final bool selected;
  final bool allDays;
  final bool labelAbove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badge = allDays ? 40.0 : 32.0;
    final scale = selected ? (allDays ? 1.2 : 1.4) : 1.0;
    final badgeWidget = Container(
      width: badge,
      height: allDays ? 32 : badge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: allDays ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: allDays ? BorderRadius.circular(16) : null,
        border: Border.all(color: AppColors.surface, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.border.withValues(alpha: 0.3),
            blurRadius: selected ? 10 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.bodySm.copyWith(
          color: AppColors.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final labelWidget = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 170),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: AppTypography.caption.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final labelTop = labelAbove
        ? (selected ? -44.0 : -38.0)
        : (selected ? 25.0 : 18.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: AppSize.touchMin,
        height: AppSize.touchMin,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(scale: scale, child: badgeWidget),
            Positioned(
              top: 0,
              left: AppSize.touchMin / 2,
              child: Transform.translate(
                offset: Offset(-85, labelTop),
                child: SizedBox(width: 170, child: Center(child: labelWidget)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
