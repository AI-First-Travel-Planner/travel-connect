/// Token khoảng cách, bo góc, độ nổi, kích thước — MASTER §3.3 (giá trị đề xuất, dp).
abstract final class AppSpace {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 24;
  static const double s6 = 32;
}

abstract final class AppRadius {
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 16;
  static const double card = 24;
  static const double sheet = 28;
  static const double pill = 24;
}

abstract final class AppElevation {
  static const double card = 1;
  static const double sheet = 3;
  static const double dialog = 6;
}

abstract final class AppSize {
  /// `size.touch.min` — vùng chạm tối thiểu (NFR-AP-04).
  static const double touchMin = 48;

  /// `layout.gutter` — lề hai bên màn.
  static const double layoutGutter = 16;
}
