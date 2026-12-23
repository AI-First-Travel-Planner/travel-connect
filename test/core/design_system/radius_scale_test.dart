import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _literal = RegExp(r'((BorderRadius(Directional)?|Radius)\.circular\(|Radius\.elliptical\(|\bborderRadius:)\s*\d');

/// Trả số dòng (tính từ 1) của mỗi chỗ ghi số bo góc trong [source].
List<int> radiusLiterals(String source) => [
      for (final m in _literal.allMatches(source)) '\n'.allMatches(source.substring(0, m.start)).length + 1,
    ];

/// MASTER §3.3: bo góc chỉ lấy từ thang `radius.sm/md/lg/full`, không ghi số trong màn.
void main() {
  group('radiusLiterals bắt mọi dạng ghi số', () {
    for (final (name, src) in [
      ('BorderRadius.circular', 'BorderRadius.circular(12)'),
      ('Radius.circular trong all', 'BorderRadius.all(Radius.circular(12))'),
      ('BorderRadiusDirectional.circular', 'BorderRadiusDirectional.circular(12)'),
      ('Radius.elliptical', 'Radius.elliptical(12, 8)'),
      ('borderRadius: số', 'borderRadius: 12,'),
      ('số xuống dòng', 'BorderRadius.circular(\n  12,\n)'),
    ]) {
      test(name, () => expect(radiusLiterals(src), [1]));
    }

    test('token không bị bắt', () {
      expect(radiusLiterals('BorderRadius.circular(AppRadius.md)\nRadius.circular(AppMetrics.pill)'), isEmpty);
    });

    test('báo đúng số dòng', () {
      expect(radiusLiterals('a\nb\nBorderRadius.circular(8)'), [3]);
    });
  });

  test('màn trong lib/features không ghi số bo góc, chỉ dùng AppRadius hoặc AppMetrics.pill', () {
    final hits = <String>[];
    for (final file in Directory('lib/features').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      for (final line in radiusLiterals(file.readAsStringSync())) {
        hits.add('${file.path}:$line');
      }
    }
    expect(hits, isEmpty, reason: 'Bo góc ghi số:\n${hits.join('\n')}');
  });
}
