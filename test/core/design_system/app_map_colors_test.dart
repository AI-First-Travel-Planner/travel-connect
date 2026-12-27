// TASK-143 · TC-02, TC-14 — ba màu bản đồ (số trên ghim, viền ghim, viền tuyến) và tương phản bản tối.
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_map_colors.dart';

import 'contrast_test.dart' show contrastRatio;

void main() {
  test('TC-02 bản tối: số trên ghim #0B1828, viền ghim #EEF4FB, viền tuyến #0B1828', () {
    final c = AppMapColors.of(Brightness.dark);
    expect(c.mapOnDay, const Color(0xFF0B1828));
    expect(c.mapRing, const Color(0xFFEEF4FB));
    expect(c.mapCasing, const Color(0xFF0B1828));
  });

  test('TC-02 bản sáng: cả ba màu trắng', () {
    final c = AppMapColors.of(Brightness.light);
    expect(c.mapOnDay, const Color(0xFFFFFFFF));
    expect(c.mapRing, const Color(0xFFFFFFFF));
    expect(c.mapCasing, const Color(0xFFFFFFFF));
  });

  group('TC-14 bản tối', () {
    const mapBackground = Color(0xFF101C2C);
    final days = AppColorPalette.dark.mapDay;
    final onDay = AppMapColors.of(Brightness.dark).mapOnDay;

    for (var i = 0; i < days.length; i++) {
      test('màu ngày ${i + 1}: số trên ghim ≥ 4,5:1 và màu ngày trên nền bản đồ ≥ 3:1', () {
        expect(contrastRatio(onDay, days[i]), greaterThanOrEqualTo(4.5), reason: 'số trên ghim');
        expect(contrastRatio(days[i], mapBackground), greaterThanOrEqualTo(3.0), reason: 'ghim, tuyến trên nền');
      });
    }
  });
}
