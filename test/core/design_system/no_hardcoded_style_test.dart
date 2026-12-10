// TASK-001 · TC-08 — một nguồn duy nhất cho giá trị token (FR-T001-6).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Chỉ `Colors.` cần khớp nguyên từ: `AppColors.` là token của dự án.
/// Các mẫu còn lại khớp chuỗi con để bắt cả `MaterialColor(0x…`.
final bannedPatterns = [
  RegExp(r'Color\(0x'),
  RegExp(r'Color\.from(ARGB|RGBO)\('),
  RegExp(r'\bColors\.'),
  RegExp(r'fontSize:'),
];

bool isBanned(String line) => bannedPatterns.any((p) => p.hasMatch(line));

void main() {
  test('bộ quét bắt đúng mẫu cấm, không bắt nhầm token', () {
    for (final bad in [
      'color: Color(0xFF000000),',
      'MaterialColor(0xFF673AB7, swatch)',
      'Color.fromARGB(255, 0, 0, 0)',
      'Color.fromRGBO(0, 0, 0, 1)',
      'seedColor: Colors.deepPurple',
      'TextStyle(fontSize: 12)',
    ]) {
      expect(isBanned(bad), isTrue, reason: bad);
    }
    expect(isBanned('color: AppColors.primary,'), isFalse);
  });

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
        for (final banned in bannedPatterns) {
          if (banned.hasMatch(line)) {
            offenders.add('${entity.path}:${i + 1}: ${banned.pattern}');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
