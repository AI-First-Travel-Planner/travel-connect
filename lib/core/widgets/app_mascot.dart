import 'package:flutter/material.dart';

import 'svg_path.dart';

/// Tâm trạng của nhân vật La Cà, khớp prototype.
enum MascotMood { hi, happy, oops, think, sleep }

/// Nhân vật La Cà (hươu chibi, nón lá, khăn xanh) vẽ lại từ SVG trong
/// `spikes/design/brand/mascot/mascots.js`.
class AppMascot extends StatelessWidget {
  const AppMascot({super.key, this.size = 104, this.mood = MascotMood.hi});

  final double size;
  final MascotMood mood;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 320 / 280,
      child: CustomPaint(painter: _LaCaPainter(mood)),
    );
  }
}

class _LaCaPainter extends CustomPainter {
  const _LaCaPainter(this.mood);

  final MascotMood mood;

  static const _vbLeft = -20.0;
  static const _vbTop = -16.0;
  static const _vbWidth = 280.0;

  static const _mat = [Color(0xFFFFE9B8), Color(0xFFFDC66C), Color(0xFFE59C40)];
  static const _dom = [Color(0xFFDDA066), Color(0xFFC47F42), Color(0xFF9C5C28)];
  static const _cream = [Color(0xFFFFFDF7), Color(0xFFFFF0DA), Color(0xFFF0D3AC)];
  static const _dark = [Color(0xFF70503F), Color(0xFF42281B), Color(0xFF26150D)];
  static const _red = [Color(0xFFFF8A70), Color(0xFFE8533C), Color(0xFFB5301F)];
  static const _pink = [Color(0xFFFFD3C2), Color(0xFFF3AE96), Color(0xFFD98468)];
  static const _ink = Color(0xFF2A1710);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _vbWidth;
    canvas.save();
    canvas.scale(scale);
    canvas.translate(-_vbLeft, -_vbTop);

    final shadow = Paint()..color = const Color(0xFF0B2E5E).withValues(alpha: 0.16);
    canvas.drawOval(Rect.fromCenter(center: const Offset(120, 291), width: 124, height: 14), shadow);

    _paintUnder(canvas);

    canvas.save();
    canvas.translate(120, 172);
    canvas.scale(1.13);
    canvas.translate(-120, -172);
    _paintHead(canvas);
    _paintHat(canvas);
    canvas.restore();

    _paintArms(canvas);
    canvas.restore();
  }

  Paint _tone(List<Color> colors, Rect bounds) => Paint()
    ..shader = RadialGradient(
      center: const Alignment(-0.28, -0.52),
      radius: 0.85,
      colors: colors,
      stops: const [0, 0.48, 1],
    ).createShader(bounds);

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _paintUnder(Canvas canvas) {
    final tail = Paint()
      ..color = const Color(0xFFF0AE54)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      parseSvgPath('M152 260Q182 264 182 242'),
      tail,
    );
    canvas.drawPath(
      parseSvgPath('M182 246Q170 234 181 221Q194 233 182 246Z'),
      Paint()..color = _dark[2],
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(72, 212, 96, 54), const Radius.circular(24)),
      Paint()..color = _red[1],
    );

    for (final x in [103.0, 137.0]) {
      final shoe = RRect.fromRectAndRadius(Rect.fromLTWH(x - 15, 262, 30, 27), const Radius.circular(13));
      canvas.drawRRect(shoe, _tone(_mat, shoe.outerRect));
      final sole = Path()
        ..moveTo(x - 15, 278)
        ..lineTo(x + 15, 278)
        ..lineTo(x + 15, 279)
        ..quadraticBezierTo(x + 15, 290, x + 4, 290)
        ..lineTo(x - 4, 290)
        ..quadraticBezierTo(x - 15, 290, x - 15, 279)
        ..close();
      canvas.drawPath(sole, Paint()..color = _dark[2]);
    }

    final bodyPath = parseSvgPath('M120 206C148 206 160 232 158 251Q156 276 120 276T82 251C80 232 92 206 120 206Z');
    canvas.drawPath(bodyPath, _tone(_mat, bodyPath.getBounds()));

    canvas.save();
    canvas.clipPath(bodyPath);
    final spot = Paint()..color = _dom[1];
    canvas.drawOval(Rect.fromCenter(center: const Offset(86, 244), width: 20, height: 16), spot);
    canvas.drawOval(Rect.fromCenter(center: const Offset(156, 240), width: 18, height: 20), spot);
    canvas.drawOval(Rect.fromCenter(center: const Offset(152, 266), width: 20, height: 14), spot);
    canvas.drawOval(Rect.fromCenter(center: const Offset(90, 268), width: 16, height: 12), spot);
    canvas.restore();

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(120, 251), width: 48, height: 44),
      _tone(_cream, const Rect.fromLTWH(96, 229, 48, 44)),
    );

    final neckPath = parseSvgPath('M98 160Q100 196 92 212Q120 228 148 212Q140 196 142 160Z');
    canvas.drawPath(neckPath, _tone(_mat, neckPath.getBounds()));
    canvas.save();
    canvas.clipPath(neckPath);
    canvas.drawOval(Rect.fromCenter(center: const Offset(106, 196), width: 12, height: 10), Paint()..color = _dom[1]);
    canvas.drawOval(Rect.fromCenter(center: const Offset(133, 191), width: 14, height: 12), Paint()..color = _dom[1]);
    canvas.restore();
    canvas.drawPath(
      parseSvgPath('M102 180Q120 190 138 180L140 170H100Z'),
      Paint()..color = const Color(0xFF7A3E12).withValues(alpha: 0.3),
    );

    canvas.save();
    canvas.translate(120, 209);
    canvas.scale(0.8);
    canvas.translate(-120, -180);
    _paintScarf(canvas);
    canvas.restore();
  }

  void _paintScarf(Canvas canvas) {
    final band = Path()
      ..moveTo(84, 172)
      ..quadraticBezierTo(120, 198, 156, 172)
      ..lineTo(160, 184)
      ..quadraticBezierTo(120, 212, 80, 184)
      ..close();
    canvas.drawPath(band, Paint()..color = const Color(0xFF0F6BE0));
    final tail = Path()
      ..moveTo(112, 192)
      ..lineTo(100, 222)
      ..lineTo(113, 217)
      ..lineTo(121, 226)
      ..lineTo(127, 194)
      ..close();
    canvas.drawPath(tail, Paint()..color = const Color(0xFF0F6BE0));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(119, 194), width: 18, height: 16),
      Paint()..color = const Color(0xFF0862D2),
    );
    final stripe = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(
      Path()
        ..moveTo(88, 178)
        ..quadraticBezierTo(120, 200, 152, 178),
      stripe,
    );
  }

  void _paintHead(Canvas canvas) {
    final antler = Paint()
      ..color = const Color(0xFFE59C40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;
    final antlerLight = Paint()
      ..color = const Color(0xFFFDC66C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;

    for (final side in [1.0, -1.0]) {
      canvas.save();
      if (side < 0) {
        canvas.translate(240, 0);
        canvas.scale(-1, 1);
      }
      canvas.drawPath(parseSvgPath('M90 62Q88 38 82 18'), antler);
      canvas.drawPath(parseSvgPath('M88 62Q86 38 80 18'), antlerLight);
      canvas.drawCircle(const Offset(80, 13), 14, Paint()..color = _dark[2]);
      final ear = parseSvgPath('M56 104C40 76 14 72 4 82C4 106 30 124 56 120Z');
      canvas.drawPath(ear, _tone(_mat, ear.getBounds()));
      canvas.drawPath(
        parseSvgPath('M50 105C36 88 22 84 14 88C18 102 34 113 50 113Z'),
        Paint()..color = _pink[1],
      );
      canvas.restore();
    }

    final headPath = parseSvgPath(
      'M120 46C174 46 200 82 198 120C196 158 162 178 120 178S44 158 42 120C40 82 66 46 120 46Z',
    );
    canvas.drawPath(headPath, _tone(_mat, headPath.getBounds()));

    canvas.save();
    canvas.clipPath(headPath);
    final spot = Paint()..color = _dom[1];
    canvas.drawOval(Rect.fromCenter(center: const Offset(120, 88), width: 26, height: 22), spot);
    canvas.save();
    canvas.translate(54, 88);
    canvas.rotate(-40 * 3.14159265 / 180);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 26, height: 22), spot);
    canvas.restore();
    canvas.save();
    canvas.translate(186, 88);
    canvas.rotate(40 * 3.14159265 / 180);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 26, height: 22), spot);
    canvas.restore();
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(120, 64), width: 136, height: 26),
      Paint()..color = const Color(0xFF5A2C0C).withValues(alpha: 0.2),
    );
    canvas.restore();

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(120, 153), width: 66, height: 40),
      _tone(_cream, const Rect.fromLTWH(87, 133, 66, 40)),
    );
    final nostril = Paint()..color = const Color(0xFFA66A42);
    canvas.drawOval(Rect.fromCenter(center: const Offset(112, 144), width: 5.6, height: 4), nostril);
    canvas.drawOval(Rect.fromCenter(center: const Offset(128, 144), width: 5.6, height: 4), nostril);

    _paintEyes(canvas, 123, 40);

    for (final side in [1.0, -1.0]) {
      canvas.save();
      if (side < 0) {
        canvas.translate(240, 0);
        canvas.scale(-1, 1);
      }
      canvas.drawPath(
        parseSvgPath('M67 99Q78 92 91 96'),
        _stroke(const Color(0xFF6E3512), 6),
      );
      canvas.restore();
    }

    final blush = Paint()..color = const Color(0xFFFF8A6B).withValues(alpha: 0.34);
    canvas.drawOval(Rect.fromCenter(center: const Offset(64, 149), width: 20, height: 12), blush);
    canvas.drawOval(Rect.fromCenter(center: const Offset(176, 149), width: 20, height: 12), blush);

    canvas.save();
    canvas.translate(120, 151);
    canvas.scale(0.78);
    canvas.translate(-120, -151);
    _paintMouth(canvas, 154);
    canvas.restore();
  }

  void _paintEyes(Canvas canvas, double y, double dx) {
    final xs = [120 - dx, 120 + dx];
    final ink = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;

    if (mood == MascotMood.happy) {
      for (final x in xs) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 14, y + 5)
            ..quadraticBezierTo(x, y - 17, x + 14, y + 5),
          ink,
        );
      }
      return;
    }
    if (mood == MascotMood.sleep) {
      for (final x in xs) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 14, y - 1)
            ..quadraticBezierTo(x, y + 12, x + 14, y - 1),
          ink,
        );
      }
      return;
    }

    final iris = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A1220), Color(0xFF7A4B32)],
        stops: [0.35, 1],
      ).createShader(Rect.fromCenter(center: Offset(0, y), width: 24, height: 28));

    for (final x in xs) {
      final rect = Rect.fromCenter(center: Offset(x, y), width: 31, height: 37);
      canvas.drawOval(rect, iris);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + 4, y - 7.5), width: 12, height: 14),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(Offset(x - 5.5, y + 8), 3.5, Paint()..color = Colors.white.withValues(alpha: 0.92));
      canvas.drawCircle(Offset(x + 6, y + 9), 1.8, Paint()..color = Colors.white.withValues(alpha: 0.7));
    }
  }

  void _paintMouth(Canvas canvas, double y) {
    final fill = Paint()..color = const Color(0xFF4A1F18);
    final line = _stroke(const Color(0xFF4A1F18), 4);

    switch (mood) {
      case MascotMood.hi:
        canvas.drawPath(
          parseSvgPath('M107 ${y}Q120 ${y + 3} 133 ${y}Q131 ${y + 14} 120 ${y + 14}T107 $y Z'),
          fill,
        );
        canvas.drawOval(Rect.fromCenter(center: Offset(120, y + 10), width: 13, height: 7), Paint()..color = const Color(0xFFFF8A7A));
      case MascotMood.think:
        canvas.drawPath(parseSvgPath('M113 ${y + 5}Q120 ${y + 1} 127 ${y + 5}'), line);
      case MascotMood.happy:
        canvas.drawPath(
          parseSvgPath('M102 ${y - 2}Q120 ${y + 3} 138 ${y - 2}Q136 ${y + 18} 120 ${y + 18}T102 ${y - 2}Z'),
          fill,
        );
        canvas.drawOval(Rect.fromCenter(center: Offset(120, y + 13), width: 18, height: 9), Paint()..color = const Color(0xFFFF8A7A));
      case MascotMood.oops:
        canvas.drawPath(parseSvgPath('M109 ${y + 7}Q114.5 $y 120 ${y + 6}T131 ${y + 5}'), line);
      case MascotMood.sleep:
        canvas.drawOval(Rect.fromCenter(center: Offset(120, y + 5), width: 10, height: 9), fill);
    }
  }

  void _paintHat(Canvas canvas) {
    canvas.save();
    canvas.translate(120, 66);
    canvas.scale(0.84);
    canvas.translate(-120, -84);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(120, 82), width: 154, height: 20),
      Paint()..color = const Color(0xFFA86405),
    );

    final cap = parseSvgPath(
      'M120 12C131 39 161 62 199 74C206 77 204 85 195 85Q120 94 45 85C36 85 34 77 41 74C79 62 109 39 120 12Z',
    );
    canvas.drawPath(
      cap,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE9A0), Color(0xFFFFC936), Color(0xFFE58E0B)],
          stops: [0, 0.42, 1],
        ).createShader(cap.getBounds()),
    );

    final rib = Paint()
      ..color = const Color(0xFFA86405).withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (final x in [56.0, 76.0, 98.0, 120.0, 142.0, 164.0, 184.0]) {
      canvas.drawLine(const Offset(120, 12), Offset(x, 92), rib);
    }

    final weave = Paint()
      ..color = const Color(0xFFA86405).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawPath(parseSvgPath('M104 42Q120 49 136 42M86 60Q120 71 154 60M60 74Q120 87 180 74'), weave);
    canvas.drawPath(
      parseSvgPath('M42 82Q120 92 198 82'),
      Paint()
        ..color = const Color(0xFFFFF0B8).withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    canvas.drawPath(
      parseSvgPath('M113 34C104 50 88 62 66 72'),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  void _paintArms(Canvas canvas) {
    final (left, right) = switch (mood) {
      MascotMood.hi => ('M94 224Q76 232 74 248', 'M146 224Q174 220 184 192'),
      MascotMood.think => ('M94 226Q86 250 110 248', 'M146 226Q170 214 150 184'),
      MascotMood.happy => ('M94 224Q64 218 54 190', 'M146 224Q176 218 186 190'),
      MascotMood.oops => ('M94 224Q56 210 66 174', 'M146 224Q184 210 174 174'),
      MascotMood.sleep => ('M94 226Q86 250 111 248', 'M146 226Q154 250 129 248'),
    };

    for (final data in [left, right]) {
      final path = parseSvgPath(data);
      canvas.drawPath(path, _stroke(_dark[2], 19));
      canvas.save();
      canvas.translate(-1, -1.5);
      canvas.drawPath(path, _stroke(_mat[1], 16));
      canvas.restore();
      canvas.save();
      canvas.translate(-3, -4);
      canvas.drawPath(
        path,
        Paint()
          ..color = _mat[0].withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();

      final end = _lastPoint(data);
      canvas.drawCircle(end, 12.5, Paint()..color = _dark[2]);
    }
  }

  Offset _lastPoint(String data) {
    final numbers = RegExp(r'-?\d*\.?\d+').allMatches(data).map((m) => double.parse(m.group(0)!)).toList();
    return Offset(numbers[numbers.length - 2], numbers[numbers.length - 1]);
  }

  @override
  bool shouldRepaint(covariant _LaCaPainter oldDelegate) => oldDelegate.mood != mood;
}
