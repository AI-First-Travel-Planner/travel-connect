import 'dart:ui';

/// Màu của lớp phủ bản đồ (MASTER §3.1 `color.map-on-day`, `map-ring`, `map-casing`; bản tối ở §3.1b).
/// Đặt riêng khỏi `AppColorPalette` vì bảng đó có số màu cố định đã được test khoá (TASK-001 TC-09).
/// Màu ngày vẫn đọc ở `AppColors.mapDay`.
class AppMapColors {
  const AppMapColors({
    required this.mapOnDay,
    required this.mapRing,
    required this.mapCasing,
    required this.mapSky,
  });

  /// Số trên ghim.
  final Color mapOnDay;

  /// Viền quanh ghim.
  final Color mapRing;

  /// Viền dưới nét tuyến, để tuyến rõ trên mọi nền bản đồ.
  final Color mapCasing;

  /// Dải trời ở mép trên khung bản đồ nghiêng (phim RD-15, TASK-222).
  final Color mapSky;

  static const light = AppMapColors(
    mapOnDay: Color(0xFFFFFFFF),
    mapRing: Color(0xFFFFFFFF),
    mapCasing: Color(0xFFFFFFFF),
    mapSky: Color(0xFFCFE7FB),
  );

  static const dark = AppMapColors(
    mapOnDay: Color(0xFF0B1828),
    mapRing: Color(0xFFEEF4FB),
    mapCasing: Color(0xFF0B1828),
    mapSky: Color(0xFF0B1828),
  );

  static AppMapColors of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}
