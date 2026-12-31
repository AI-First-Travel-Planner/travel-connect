import 'package:flutter/widgets.dart';

import '../../../core/design_system/tokens/app_illustration.dart';
import '../../../core/widgets/svg_path.dart';

/// Xe máy của La Cà, vẽ lại từ bản xem thử phim RD-15 (TASK-222), khung 172×116.
class FilmVehicle extends StatelessWidget {
  const FilmVehicle({super.key, required this.width});

  final double width;

  static const _viewBox = Size(172, 116);

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * _viewBox.height / _viewBox.width),
    painter: const _VehiclePainter(),
  );
}

class _VehiclePainter extends CustomPainter {
  const _VehiclePainter();

  static final _body = parseSvgPath(
    'M10 82C10 52 34 40 66 42L88 44C92 62 100 74 116 76L128 34L142 34L150 66C156 68 160 74 160 80L118 88L66 90C60 74 44 66 24 72Z',
  );
  static final _shine = parseSvgPath('M12 76C14 56 34 48 60 50');
  static final _handle = parseSvgPath('M130 36L122 16M112 14L130 18');

  /// Yên xe, hai đầu tròn.
  static const _seat = Rect.fromLTWH(26, 32, 58, 13);

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / FilmVehicle._viewBox.width)
      ..drawOval(
        Rect.fromCenter(center: const Offset(86, 108), width: 152, height: 12),
        _fill(AppIllustration.shadow.withValues(alpha: 0.22)),
      );
    for (final x in const [36.0, 138.0]) {
      canvas
        ..drawCircle(Offset(x, 88), 19, _fill(AppIllustration.bikeTyre))
        ..drawCircle(Offset(x, 88), 8, _fill(AppIllustration.bikeHub));
    }
    canvas
      ..drawPath(_body, _fill(AppIllustration.scarf))
      ..drawPath(_shine, _stroke(AppIllustration.bikeShine, 5))
      ..drawRRect(RRect.fromRectAndRadius(_seat, Radius.circular(_seat.height / 2)), _fill(AppIllustration.mascotDark[1]))
      ..drawPath(_handle, _stroke(AppIllustration.bikeFrame, 6))
      ..drawCircle(const Offset(143, 44), 7, _fill(AppIllustration.bikeLamp))
      ..restore();
  }

  @override
  bool shouldRepaint(_VehiclePainter old) => false;
}
