// Phiên đăng nhập (Firebase) nằm trong dữ liệu app nên phải tắt sao lưu tự động và chuyển máy
// (rule 02, "Lưu trữ và bảo mật": tắt sao lưu tự động cho vùng chứa phiên bằng dataExtractionRules).
// Test đọc thẳng tệp nguồn Android; không cần build.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _main = 'android/app/src/main';
const _domains = ['root', 'file', 'database', 'sharedpref', 'external'];

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('manifest gắn dataExtractionRules (Android 12+) và fullBackupContent (Android 8–11)', () {
    final manifest = _read('$_main/AndroidManifest.xml');

    expect(manifest, contains('android:dataExtractionRules="@xml/data_extraction_rules"'));
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
  });

  test('quy tắc Android 12+ loại mọi vùng dữ liệu khỏi sao lưu đám mây và chuyển máy', () {
    final rules = _read('$_main/res/xml/data_extraction_rules.xml');

    for (final section in ['cloud-backup', 'device-transfer']) {
      final body = RegExp('<$section[^>]*>([\\s\\S]*?)</$section>').firstMatch(rules)?.group(1);
      expect(body, isNotNull, reason: 'thiếu mục <$section>');
      for (final domain in _domains) {
        expect(body, contains('<exclude domain="$domain" path="." />'), reason: '$section chưa loại $domain');
      }
    }
  });

  test('quy tắc Android 8–11 loại mọi vùng dữ liệu khỏi sao lưu', () {
    final rules = _read('$_main/res/xml/backup_rules.xml');

    expect(rules, contains('<full-backup-content>'));
    for (final domain in _domains) {
      expect(rules, contains('<exclude domain="$domain" path="." />'), reason: 'chưa loại $domain');
    }
  });
}
