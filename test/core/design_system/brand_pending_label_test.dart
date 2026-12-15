// TASK-001 · TC-09 — mọi màu tạm có nhãn "⏳ chờ brand"; đủ 17 token màu (FR-T001-1).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';

void main() {
  final src = File('lib/core/design_system/tokens/app_colors.dart').readAsLinesSync();

  test('mỗi dòng khai báo Color(0x…) có nhãn "⏳ chờ brand"', () {
    final colorLines = src.where((l) => l.contains('Color(0x')).toList();
    expect(colorLines, isNotEmpty);
    for (final l in colorLines) {
      expect(l, contains('⏳ chờ brand'), reason: l);
    }
  });

  test('đủ 17 token màu: 16 màu đơn + map.day', () {
    final singles = src.where((l) => l.contains('static const Color ')).length;
    final lists = src.where((l) => l.contains('static const List<Color> mapDay')).length;
    expect(singles, 16);
    expect(lists, 1);
  });

  test('map.day có đúng 14 màu', () => expect(AppColors.mapDay.length, 14));
}
