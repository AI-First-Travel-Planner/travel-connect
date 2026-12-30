import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../design_system/tokens/app_illustration.dart';
import 'mascot_pose.dart';
import 'motion_clock.dart';
import 'svg_path.dart';

export 'mascot_pose.dart' show MascotMood, MascotMotion;

/// Nhân vật La Cà (hươu chibi, nón lá, khăn xanh) vẽ lại từ SVG trong
/// `spikes/design/brand/mascot/mascots.js`.
class AppMascot extends StatelessWidget {
  const AppMascot({super.key, this.size = 104, this.mood = MascotMood.hi, this.motion = MascotMotion.once});

  final double size;
  final MascotMood mood;
  final MascotMotion motion;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 320 / 280,
      child: MotionClock(
        key: ValueKey((mood, motion)),
        length: motion == MascotMotion.once ? MascotPose.lengthOf(mood) : null,
        builder: (_, seconds, _) => CustomPaint(
          size: Size.infinite,
          painter: _LaCaPainter(mood, seconds == null ? MascotPose.rest : _poseAt(seconds)),
        ),
      ),
    );
  }

  MascotPose _poseAt(double seconds) => switch (motion) {
    MascotMotion.once => MascotPose.once(mood, seconds),
    MascotMotion.lively => MascotPose.lively(seconds),
    MascotMotion.waiting => MascotPose.waiting(seconds),
  };
}

/// Nhún cả hình theo nhịp của La Cà nổi, cho các tư thế chỉ có ảnh (kéo vali, xem bản đồ).
class MascotBob extends StatelessWidget {
  const MascotBob({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MotionClock(
    builder: (_, seconds, child) {
      final up = seconds == null ? null : MascotPose.bob(seconds);
      final stretch = up == null
          ? const Offset(1, 1)
          : Offset.lerp(const Offset(1.03, 0.96), const Offset(0.985, 1.02), up)!;
      return Transform.translate(
        offset: Offset(0, -9 * (up ?? 0)),
        child: Transform.scale(
          scaleX: stretch.dx,
          scaleY: stretch.dy,
          alignment: Alignment.bottomCenter,
          child: child,
        ),
      );
    },
    child: child,
  );
}

class _LaCaPainter extends CustomPainter {
  const _LaCaPainter(this.mood, this.pose);

  final MascotMood mood;
  final MascotPose pose;

  /// Giữ đường đã phân tích để không đọc lại chuỗi SVG mỗi khung hình.
  static final _paths = <String, Path>{};
  static Path _path(String data) => _paths[data] ??= parseSvgPath(data);
  static final _ends = <String, Offset>{};

  // Khớp xoay, theo toạ độ bản vẽ.
  static const _feet = Offset(120, 290);
  static const _shadowCenter = Offset(120, 291);
  static const _shoulder = Offset(146, 224);
  static const _eyes = Offset(120, 123);
  static const _hat = Offset(120, 53);
  static const _earRoot = Offset(56, 113);

  static void _around(Canvas canvas, Offset pivot, {double degrees = 0, double scaleX = 1, double scaleY = 1}) {
    canvas.translate(pivot.dx, pivot.dy);
    if (degrees != 0) canvas.rotate(degrees * math.pi / 180);
    canvas.scale(scaleX, scaleY);
    canvas.translate(-pivot.dx, -pivot.dy);
  }

  static const _vbLeft = -20.0;
  static const _vbTop = -16.0;
  static const _vbWidth = 280.0;

  static const _mat = AppIllustration.mascotMat;
  static const _dom = AppIllustration.mascotDom;
  static const _cream = AppIllustration.mascotCream;
  static const _dark = AppIllustration.mascotDark;
  static const _red = AppIllustration.mascotRed;
  static const _pink = AppIllustration.mascotPink;
  static const _ink = AppIllustration.mascotInk;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _vbWidth;
    canvas.save();
    canvas.scale(scale);
    canvas.translate(-_vbLeft, -_vbTop);

    final shadow = Paint()..color = AppIllustration.shadow.withValues(alpha: 0.16);
    canvas.drawOval(
      Rect.fromCenter(center: _shadowCenter, width: 124 * pose.shadow, height: 14 * pose.shadow),
      shadow,
    );

    canvas.translate(pose.shift, -pose.lift);
    _around(canvas, _feet, degrees: pose.turn, scaleX: pose.stretch.dx, scaleY: pose.stretch.dy);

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

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _paintUnder(Canvas canvas) {
    final tail = Paint()
      ..color = AppIllustration.tail
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      _path('M152 260Q182 264 182 242'),
      tail,
    );
    canvas.drawPath(
      _path('M182 246Q170 234 181 221Q194 233 182 246Z'),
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

    final bodyPath = _path('M120 206C148 206 160 232 158 251Q156 276 120 276T82 251C80 232 92 206 120 206Z');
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

    final neckPath = _path('M98 160Q100 196 92 212Q120 228 148 212Q140 196 142 160Z');
    canvas.drawPath(neckPath, _tone(_mat, neckPath.getBounds()));
    canvas.save();
    canvas.clipPath(neckPath);
    canvas.drawOval(Rect.fromCenter(center: const Offset(106, 196), width: 12, height: 10), Paint()..color = _dom[1]);
    canvas.drawOval(Rect.fromCenter(center: const Offset(133, 191), width: 14, height: 12), Paint()..color = _dom[1]);
    canvas.restore();
    canvas.drawPath(
      _path('M102 180Q120 190 138 180L140 170H100Z'),
      Paint()..color = AppIllustration.neckShade.withValues(alpha: 0.3),
    );

    canvas.save();
    canvas.translate(120, 209);
    canvas.scale(0.8);
    canvas.translate(-120, -180);
    canvas.drawPicture(_scarf);
    canvas.restore();
  }

  /// Khăn không đổi theo tư thế nên chỉ dựng một lần, khỏi vẽ lại cả trăm sọc mỗi khung hình.
  static final ui.Picture _scarf = _recordScarf();

  static ui.Picture _recordScarf() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    _paintGingham(canvas, _path('M84 172Q120 198 156 172L160 184Q120 212 80 184Z'));
    _paintGingham(canvas, _path('M112 192L100 222L113 217L121 226L127 194Z'));
    _paintGingham(canvas, _knot);
    return recorder.endRecording();
  }

  static final _knot = Path()..addOval(Rect.fromCenter(center: const Offset(119, 194), width: 18, height: 16));

  /// Vải caro trắng xanh, sọc 4,5 cách nhau 9 và nghiêng 38 độ như mẫu `ran` của bản vẽ gốc.
  static void _paintGingham(Canvas canvas, Path shape) {
    const step = 9.0;
    const reach = 81.0;
    final stripe = Paint()
      ..color = AppIllustration.scarf.withValues(alpha: 0.62)
      ..strokeWidth = step / 2;
    canvas.save();
    canvas.clipPath(shape);
    canvas.drawPath(shape, Paint()..color = _cream[0]);
    _around(canvas, const Offset(120, 199), degrees: 38);
    canvas.translate(120, 199);
    for (var at = -reach; at <= reach; at += step) {
      canvas.drawLine(Offset(at, -reach), Offset(at, reach), stripe);
      canvas.drawLine(Offset(-reach, at), Offset(reach, at), stripe);
    }
    canvas.restore();
    canvas.drawPath(shape, _stroke(AppIllustration.scarfKnot.withValues(alpha: 0.4), 1.5));
  }

  void _paintHead(Canvas canvas) {
    final antler = Paint()
      ..color = AppIllustration.mascotMat[2]
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;
    final antlerLight = Paint()
      ..color = AppIllustration.mascotMat[1]
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;

    for (final side in [1.0, -1.0]) {
      canvas.save();
      if (side < 0) {
        canvas.translate(240, 0);
        canvas.scale(-1, 1);
      }
      canvas.drawPath(_path('M90 62Q88 38 82 18'), antler);
      canvas.drawPath(_path('M88 62Q86 38 80 18'), antlerLight);
      canvas.drawCircle(const Offset(80, 13), 14, Paint()..color = _dark[2]);
      _around(canvas, _earRoot, degrees: pose.ear);
      final ear = _path('M56 104C40 76 14 72 4 82C4 106 30 124 56 120Z');
      canvas.drawPath(ear, _tone(_mat, ear.getBounds()));
      canvas.drawPath(
        _path('M50 105C36 88 22 84 14 88C18 102 34 113 50 113Z'),
        Paint()..color = _pink[1],
      );
      canvas.restore();
    }

    final headPath = _path(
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
      Paint()..color = AppIllustration.mascotDark[2].withValues(alpha: 0.2),
    );
    canvas.restore();

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(120, 153), width: 66, height: 40),
      _tone(_cream, const Rect.fromLTWH(87, 133, 66, 40)),
    );
    final nostril = Paint()..color = AppIllustration.nose;
    canvas.drawOval(Rect.fromCenter(center: const Offset(112, 144), width: 5.6, height: 4), nostril);
    canvas.drawOval(Rect.fromCenter(center: const Offset(128, 144), width: 5.6, height: 4), nostril);

    canvas.save();
    canvas.translate(pose.look.dx, pose.look.dy);
    _around(canvas, _eyes, scaleY: pose.eyeOpen);
    _paintEyes(canvas, _eyes.dy, 40);
    canvas.restore();

    for (final side in [1.0, -1.0]) {
      canvas.save();
      if (side < 0) {
        canvas.translate(240, 0);
        canvas.scale(-1, 1);
      }
      canvas.drawPath(
        _path('M67 99Q78 92 91 96'),
        _stroke(AppIllustration.brow, 6),
      );
      canvas.restore();
    }

    final blush = Paint()..color = AppIllustration.blush.withValues(alpha: 0.34);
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
        colors: [AppIllustration.irisTop, AppIllustration.irisBottom],
        stops: [0.35, 1],
      ).createShader(Rect.fromCenter(center: Offset(0, y), width: 24, height: 28));

    for (final x in xs) {
      final rect = Rect.fromCenter(center: Offset(x, y), width: 31, height: 37);
      canvas.drawOval(rect, iris);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + 4, y - 7.5), width: 12, height: 14),
        Paint()..color = AppIllustration.mascotCream[0],
      );
      canvas.drawCircle(Offset(x - 5.5, y + 8), 3.5, Paint()..color = AppIllustration.mascotCream[0].withValues(alpha: 0.92));
      canvas.drawCircle(Offset(x + 6, y + 9), 1.8, Paint()..color = AppIllustration.mascotCream[0].withValues(alpha: 0.7));
    }
  }

  void _paintMouth(Canvas canvas, double y) {
    final fill = Paint()..color = AppIllustration.mouth;
    final line = _stroke(AppIllustration.mouth, 4);

    switch (mood) {
      case MascotMood.hi:
        canvas.drawPath(
          _path('M107 ${y}Q120 ${y + 3} 133 ${y}Q131 ${y + 14} 120 ${y + 14}T107 $y Z'),
          fill,
        );
        canvas.drawOval(Rect.fromCenter(center: Offset(120, y + 10), width: 13, height: 7), Paint()..color = AppIllustration.tongue);
      case MascotMood.think:
        canvas.drawPath(_path('M113 ${y + 5}Q120 ${y + 1} 127 ${y + 5}'), line);
      case MascotMood.happy:
        canvas.drawPath(
          _path('M102 ${y - 2}Q120 ${y + 3} 138 ${y - 2}Q136 ${y + 18} 120 ${y + 18}T102 ${y - 2}Z'),
          fill,
        );
        canvas.drawOval(Rect.fromCenter(center: Offset(120, y + 13), width: 18, height: 9), Paint()..color = AppIllustration.tongue);
      case MascotMood.oops:
        canvas.drawPath(_path('M109 ${y + 7}Q114.5 $y 120 ${y + 6}T131 ${y + 5}'), line);
      case MascotMood.sleep:
        canvas.drawOval(Rect.fromCenter(center: Offset(120, y + 5), width: 10, height: 9), fill);
    }
  }

  void _paintHat(Canvas canvas) {
    canvas.save();
    canvas.translate(120, 66);
    canvas.scale(0.84);
    canvas.translate(-120, -84);
    // Có lỗi thì nón lệch, như bản vẽ gốc.
    if (mood == MascotMood.oops) _around(canvas, const Offset(120, 80), degrees: 8);
    canvas.translate(0, -pose.hatLift);
    _around(canvas, _hat, degrees: pose.hatTurn);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(120, 82), width: 154, height: 20),
      Paint()..color = AppIllustration.hatBase,
    );

    final cap = _path(
      'M120 12C131 39 161 62 199 74C206 77 204 85 195 85Q120 94 45 85C36 85 34 77 41 74C79 62 109 39 120 12Z',
    );
    canvas.drawPath(
      cap,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppIllustration.hatCap,
          stops: [0, 0.42, 1],
        ).createShader(cap.getBounds()),
    );

    final rib = Paint()
      ..color = AppIllustration.hatBase.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (final x in [56.0, 76.0, 98.0, 120.0, 142.0, 164.0, 184.0]) {
      canvas.drawLine(const Offset(120, 12), Offset(x, 92), rib);
    }

    final weave = Paint()
      ..color = AppIllustration.hatBase.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawPath(_path('M104 42Q120 49 136 42M86 60Q120 71 154 60M60 74Q120 87 180 74'), weave);
    canvas.drawPath(
      _path('M42 82Q120 92 198 82'),
      Paint()
        ..color = AppIllustration.hatHighlight.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    canvas.drawPath(
      _path('M113 34C104 50 88 62 66 72'),
      Paint()
        ..color = AppIllustration.mascotCream[0].withValues(alpha: 0.5)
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
      canvas.save();
      if (data == right) _around(canvas, _shoulder, degrees: pose.arm);
      final path = _path(data);
      canvas.drawPath(path, _stroke(_mat[2], 19));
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
      canvas.restore();
    }
  }

  Offset _lastPoint(String data) => _ends[data] ??= _parseLastPoint(data);

  static Offset _parseLastPoint(String data) {
    final numbers = RegExp(r'-?\d*\.?\d+').allMatches(data).map((m) => double.parse(m.group(0)!)).toList();
    return Offset(numbers[numbers.length - 2], numbers[numbers.length - 1]);
  }

  @override
  bool shouldRepaint(covariant _LaCaPainter oldDelegate) => oldDelegate.mood != mood || oldDelegate.pose != pose;
}
