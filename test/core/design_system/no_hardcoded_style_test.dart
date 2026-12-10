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
        for (final banned in ['Color(0x', 'Colors.', 'fontSize:']) {
          if (line.contains(banned)) {
            offenders.add('${entity.path}:${i + 1}: $banned');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
