// TASK-001 · TC-08 — một nguồn duy nhất cho giá trị token (FR-T001-6).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ngoài lib/core/design_system/tokens/ không có màu, cỡ chữ cứng', () {
    final tokensDir = 'lib/core/design_system/tokens/'.replaceAll('/', Platform.pathSeparator);
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.contains(tokensDir)) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        // `\bColors\.` = bảng màu của Flutter; không khớp `AppColors.` (token của dự án).
        for (final banned in [
          RegExp(r'\bColor\(0x'),
          RegExp(r'\bColors\.'),
          RegExp(r'\bfontSize:'),
        ]) {
          if (banned.hasMatch(line)) {
            offenders.add('${entity.path}:${i + 1}: ${banned.pattern}');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
