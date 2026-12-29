import 'dart:math';

import 'package:flutter/material.dart';


class Rd50FilterDef {
  const Rd50FilterDef(this.index, this.group, this.name, this.css, {this.icon});

  final int index;
  final int group;
  final String name;
  final IconData? icon;
  final String css;
}

abstract final class Rd50Filters {
  static final list = <Rd50FilterDef>[
    const Rd50FilterDef(0, -1, 'Gốc', '', icon: Icons.block),
    const Rd50FilterDef(1, 0, 'Biển', 'saturate(1.35) hue-rotate(-8deg) brightness(1.05)', icon: Icons.waves),
    const Rd50FilterDef(2, 0, 'Đà Lạt', 'saturate(.8) hue-rotate(10deg) brightness(1.08)', icon: Icons.terrain),
    const Rd50FilterDef(3, 0, 'Phố cổ', 'sepia(.3) saturate(1.45) contrast(1.05)', icon: Icons.account_balance),
    const Rd50FilterDef(4, 0, 'Món ngon', 'saturate(1.5) brightness(1.08) contrast(1.06)', icon: Icons.restaurant),
    const Rd50FilterDef(5, 1, 'Ấm', 'sepia(.28) saturate(1.25)'),
    const Rd50FilterDef(6, 1, 'Lạnh', 'hue-rotate(12deg) saturate(.85) brightness(1.04)'),
    const Rd50FilterDef(7, 1, 'Tươi', 'saturate(1.7) contrast(1.06)'),
    const Rd50FilterDef(8, 1, 'Trong', 'brightness(1.14) contrast(.94)'),
    const Rd50FilterDef(9, 2, 'Phim cũ', 'sepia(.45) contrast(.92) brightness(1.06)'),
    const Rd50FilterDef(10, 2, 'Phai màu', 'saturate(.55) contrast(.86) brightness(1.12)'),
    const Rd50FilterDef(11, 2, 'Đêm', 'contrast(1.25) brightness(.82) saturate(1.2)'),
    const Rd50FilterDef(12, 3, 'Đen trắng', 'grayscale(1)'),
    const Rd50FilterDef(13, 3, 'Tương phản', 'grayscale(1) contrast(1.4)'),
    const Rd50FilterDef(14, 3, 'Nâu xưa', 'grayscale(1) sepia(.5)'),
  ];

  static final Map<int, List<double>> _cache = {};

  static List<double> of(int index) => _cache.putIfAbsent(index, () {
        for (final f in list) {
          if (f.index == index) return _parse(f.css);
        }
        return identity;
      });

  static String nameOf(int index) {
    for (final f in list) {
      if (f.index == index) return f.name;
    }
    return 'Gốc';
  }

  static List<Rd50FilterDef> forGroup(int group) =>
      list.where((f) => f.group < 0 || f.group == group).toList();

  static ColorFilter? colorFilterOf(int index) =>
      index == 0 ? null : ColorFilter.matrix(of(index));

  static const lumR = 0.2126;
  static const lumG = 0.7152;
  static const lumB = 0.0722;

  static const List<double> identity = [
    1, 0, 0, 0, 0,
    0, 1, 0, 0, 0,
    0, 0, 1, 0, 0,
    0, 0, 0, 1, 0,
  ];

  static const _sepia = [
    [0.393, 0.769, 0.189],
    [0.349, 0.686, 0.168],
    [0.272, 0.534, 0.131],
  ];

  static List<double> _flat(List<List<double>> m) => [for (final row in m) ...row];

  static List<List<double>> _scale(List<List<double>> a, double k) =>
      [for (final row in a) [for (final v in row) v * k]];

  static List<List<double>> _add(List<List<double>> a, List<List<double>> b) => [
        for (var i = 0; i < 3; i++)
          [for (var j = 0; j < 3; j++) a[i][j] + b[i][j]],
      ];

  static List<List<double>> _mul(List<List<double>> a, List<List<double>> b) => [
        for (var i = 0; i < 3; i++)
          [
            for (var j = 0; j < 3; j++)
              a[i][0] * b[0][j] + a[i][1] * b[1][j] + a[i][2] * b[2][j],
          ],
      ];

  static List<double> _vecMul(List<List<double>> a, List<double> v) => [
        for (var i = 0; i < 3; i++) a[i][0] * v[0] + a[i][1] * v[1] + a[i][2] * v[2],
      ];

  static List<double> _parse(String css) {
    var m = _flat([
      [1, 0, 0],
      [0, 1, 0],
      [0, 0, 1],
    ]);
    var offset = <double>[0, 0, 0];
    final ops = css.trim().isEmpty ? const <String>[] : css.split(')');
    for (final raw in ops) {
      final op = raw.trim();
      if (op.isEmpty) continue;
      final open = op.indexOf('(');
      final name = op.substring(0, open);
      final arg = double.tryParse(op.substring(open + 1).replaceAll('deg', '')) ?? 1;
      final (om, oo) = switch (name) {
        'saturate' => (
            _flat(_add(_scale([
              [lumR, lumG, lumB],
              [lumR, lumG, lumB],
              [lumR, lumG, lumB],
            ], 1 - arg), _scale([
              [1, 0, 0],
              [0, 1, 0],
              [0, 0, 1],
            ], arg))),
            <double>[0, 0, 0],
          ),
        'grayscale' => (
            _flat(_add(_scale([
              [lumR, lumG, lumB],
              [lumR, lumG, lumB],
              [lumR, lumG, lumB],
            ], arg), _scale([
              [1, 0, 0],
              [0, 1, 0],
              [0, 0, 1],
            ], 1 - arg))),
            <double>[0, 0, 0],
          ),
        'sepia' => (
            _flat(_add(_scale(_sepia, arg), _scale([
              [1, 0, 0],
              [0, 1, 0],
              [0, 0, 1],
            ], 1 - arg))),
            <double>[0, 0, 0],
          ),
        'hue-rotate' => (_hue(arg), <double>[0, 0, 0]),
        'brightness' => (
            _flat([
              [arg, 0, 0],
              [0, arg, 0],
              [0, 0, arg],
            ]),
            <double>[0, 0, 0],
          ),
        'contrast' => (
            _flat([
              [arg, 0, 0],
              [0, arg, 0],
              [0, 0, arg],
            ]),
            <double>[(1 - arg) * 127.5, (1 - arg) * 127.5, (1 - arg) * 127.5],
          ),
        _ => (<double>[1, 0, 0, 0, 1, 0, 0, 0, 1], <double>[0, 0, 0]),
      };
      final nextM = _mul(_to3(om), _to3(m));
      final nextOffset = _vecMul(_to3(om), offset);
      m = _flat(nextM);
      offset = [nextOffset[0] + oo[0], nextOffset[1] + oo[1], nextOffset[2] + oo[2]];
    }
    return [
      m[0], m[1], m[2], 0, offset[0],
      m[3], m[4], m[5], 0, offset[1],
      m[6], m[7], m[8], 0, offset[2],
      0, 0, 0, 1, 0,
    ];
  }

  static List<List<double>> _to3(List<double> flat) => [
        flat.sublist(0, 3),
        flat.sublist(3, 6),
        flat.sublist(6, 9),
      ];

  static List<double> _hue(double deg) {
    final rad = deg * 3.141592653589793 / 180;
    final c = cos(rad);
    final s = sin(rad);
    return _flat([
      [0.213 + c * 0.787 - s * 0.213, 0.715 - c * 0.715 - s * 0.715, 0.072 - c * 0.072 + s * 0.928],
      [0.213 - c * 0.213 + s * 0.143, 0.715 + c * 0.285 + s * 0.140, 0.072 - c * 0.072 - s * 0.283],
      [0.213 - c * 0.213 - s * 0.787, 0.715 - c * 0.715 + s * 0.715, 0.072 + c * 0.928 + s * 0.072],
    ]);
  }
}
