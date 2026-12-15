import 'dart:ui';

/// Dựng [Path] từ chuỗi `d` của SVG (M, L, H, V, C, S, Q, T, Z và bản tương đối).
Path parseSvgPath(String data) {
  final path = Path();
  final tokens = RegExp(r'[MmLlHhVvCcSsQqTtZz]|-?\d*\.?\d+(?:e[-+]?\d+)?')
      .allMatches(data)
      .map((m) => m.group(0)!)
      .toList();

  var i = 0;
  var command = '';
  var current = Offset.zero;
  var start = Offset.zero;
  Offset? lastCubic;
  Offset? lastQuad;

  double next() => double.parse(tokens[i++]);
  bool hasNumber() => i < tokens.length && double.tryParse(tokens[i]) != null;

  while (i < tokens.length) {
    if (double.tryParse(tokens[i]) == null) {
      command = tokens[i++];
    } else if (command.isEmpty) {
      i++;
      continue;
    }

    final relative = command == command.toLowerCase();
    final origin = relative ? current : Offset.zero;

    switch (command.toUpperCase()) {
      case 'M':
        current = origin + Offset(next(), next());
        start = current;
        path.moveTo(current.dx, current.dy);
        command = relative ? 'l' : 'L';
        lastCubic = lastQuad = null;
      case 'L':
        current = origin + Offset(next(), next());
        path.lineTo(current.dx, current.dy);
        lastCubic = lastQuad = null;
      case 'H':
        final x = next();
        current = Offset(relative ? current.dx + x : x, current.dy);
        path.lineTo(current.dx, current.dy);
        lastCubic = lastQuad = null;
      case 'V':
        final y = next();
        current = Offset(current.dx, relative ? current.dy + y : y);
        path.lineTo(current.dx, current.dy);
        lastCubic = lastQuad = null;
      case 'C':
        final c1 = origin + Offset(next(), next());
        final c2 = origin + Offset(next(), next());
        final end = origin + Offset(next(), next());
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
        current = end;
        lastCubic = c2;
        lastQuad = null;
      case 'S':
        final c1 = lastCubic == null ? current : current * 2 - lastCubic;
        final c2 = origin + Offset(next(), next());
        final end = origin + Offset(next(), next());
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
        current = end;
        lastCubic = c2;
        lastQuad = null;
      case 'Q':
        final c = origin + Offset(next(), next());
        final end = origin + Offset(next(), next());
        path.quadraticBezierTo(c.dx, c.dy, end.dx, end.dy);
        current = end;
        lastQuad = c;
        lastCubic = null;
      case 'T':
        final c = lastQuad == null ? current : current * 2 - lastQuad;
        final end = origin + Offset(next(), next());
        path.quadraticBezierTo(c.dx, c.dy, end.dx, end.dy);
        current = end;
        lastQuad = c;
        lastCubic = null;
      case 'Z':
        path.close();
        current = start;
        lastCubic = lastQuad = null;
        if (!hasNumber()) command = '';
      default:
        i++;
    }
  }
  return path;
}
