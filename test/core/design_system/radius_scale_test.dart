import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// MASTER §3.3: bo góc chỉ lấy từ thang `radius.sm/md/lg/full`, không ghi số trong màn.
void main() {
  test('màn trong lib/features không ghi số bo góc, chỉ dùng AppRadius hoặc AppMetrics.pill', () {
    final literal = RegExp(r'((BorderRadius|Radius)\.circular\(|\bborderRadius:)\s*\d');
    final hits = <String>[];
    for (final file in Directory('lib/features').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (literal.hasMatch(lines[i])) hits.add('${file.path}:${i + 1}');
      }
    }
    expect(hits, isEmpty, reason: 'Bo góc ghi số:\n${hits.join('\n')}');
  });
}
