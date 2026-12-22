// TASK-001 · TC-09 — màu sáng còn tạm có nhãn "⏳ chờ brand"; đủ 17 token màu
// cho cả bảng sáng và bảng tối (FR-T001-1).
import 'dart:io';

import 'dart:ui' show Brightness;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';

void main() {
  final src = File('lib/core/design_system/tokens/app_colors.dart').readAsLinesSync();

  List<String> paletteLines(String name) {
    final start = src.indexWhere((l) => l.contains('static const $name = AppColorPalette('));
    expect(start, isNot(-1), reason: name);
    final end = src.indexWhere((l) => l.trim() == ');', start);
    return src.sublist(start, end);
  }

  test('bảng sáng: mỗi dòng khai báo Color(0x…) còn nhãn "⏳ chờ brand" hoặc đúng mã token của design system', () {
    final tokens = File('spikes/design/design-system/tokens.css').readAsStringSync().toUpperCase();
    final colorLines = paletteLines('light').where((l) => l.contains('Color(0x')).toList();
    expect(colorLines, isNotEmpty);
    for (final l in colorLines) {
      if (l.contains('⏳ chờ brand')) continue;
      final hex = RegExp(r'0x([0-9A-Fa-f]{6,8})').firstMatch(l)!.group(1)!.toUpperCase();
      expect(tokens.contains(hex.substring(hex.length - 6)), isTrue, reason: l);
    }
  });

  test('mỗi bảng đủ 18 màu đơn + map.day', () {
    for (final name in ['light', 'dark']) {
      final lines = paletteLines(name);
      final singles = lines.where((l) => RegExp(r'^\s+\w+: Color\(0x').hasMatch(l)).length;
      final lists = lines.where((l) => l.contains('mapDay: [')).length;
      expect(singles, 18, reason: name);
      expect(lists, 1, reason: name);
    }
  });

  test('map.day có đúng 14 màu ở cả hai bảng', () {
    expect(AppColorPalette.light.mapDay.length, 14);
    expect(AppColorPalette.dark.mapDay.length, 14);
    AppColors.reset();
    expect(AppColors.mapDay.length, 14);
    AppColors.apply(Brightness.dark);
    expect(AppColors.mapDay.length, 14);
    AppColors.reset();
  });

  test('đổi giao diện thì token màu đổi theo', () {
    AppColors.reset();
    final lightText = AppColors.textPrimary;
    AppColors.apply(Brightness.dark);
    expect(AppColors.textPrimary, isNot(lightText));
    expect(AppColors.background, AppColorPalette.dark.background);
    AppColors.reset();
    expect(AppColors.background, AppColorPalette.light.background);
  });
}
