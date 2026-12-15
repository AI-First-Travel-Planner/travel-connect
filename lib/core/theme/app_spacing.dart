import 'package:flutter/material.dart';

/// Lưới khoảng cách, bo góc, kích thước và chuyển động, chuyển từ `tokens.css`.
abstract final class AppSpace {
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s5 = 24.0;
  static const s6 = 32.0;
  static const s7 = 48.0;

  static const gutter = 16.0;
}

abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const full = 999.0;
}

abstract final class AppSize {
  static const touchMin = 48.0;
  static const field = 56.0;
  static const icon = 24.0;
  static const bottomNav = 78.0;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 420);
  static const route = Duration(milliseconds: 900);
  static const spring = Duration(milliseconds: 500);

  static const easeStandard = Cubic(0.2, 0, 0, 1);
  static const easeExit = Cubic(0.3, 0, 1, 1);
}

abstract final class AppElevation {
  static const card = [
    BoxShadow(color: Color(0x0F0D3064), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x140D3064), offset: Offset(0, 4), blurRadius: 14),
  ];
  static const sheet = [
    BoxShadow(color: Color(0x290D3064), offset: Offset(0, -2), blurRadius: 24),
  ];
  static const dialog = [
    BoxShadow(color: Color(0x420D3064), offset: Offset(0, 12), blurRadius: 40),
  ];
}
