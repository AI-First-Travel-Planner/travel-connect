// TASK-031 · TC-46, TC-49, TC-50: đọc thẳng tệp nguồn, không cần build.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('TC-46 chỉ vietmap_app_map.dart import vietmap_flutter_gl; lib/ không còn chữ mapbox', () {
    final importers = <String>[];
    final mentions = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final text = f.readAsStringSync();
      final path = f.path.replaceAll(r'\', '/');
      if (text.contains('package:vietmap_flutter_gl')) importers.add(path);
      if (text.toLowerCase().contains('mapbox')) mentions.add(path);
    }

    expect(importers, ['lib/core/map/vietmap_app_map.dart']);
    expect(mentions, isEmpty);
  });

  // TASK-160, theo TASK-031 AC-25 (ADR-AP-04): mở vị trí lúc dùng, thêm chặn quyền nền. TASK-191 §11 A1 mở mức chính xác.
  test('TC-49, TC-T191-18 manifest gỡ quyền không dùng, giữ hai quyền vị trí lúc dùng, R8 có luật, không mã Android riêng cho bản đồ', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    for (final permission in [
      'ACCESS_WIFI_STATE',
      'ACCESS_BACKGROUND_LOCATION',
    ]) {
      expect(
        manifest,
        matches(
          RegExp(
            'android:name="android\\.permission\\.$permission"\\s+tools:node="remove"',
          ),
        ),
        reason: 'chưa gỡ $permission',
      );
    }
    for (final permission in ['ACCESS_COARSE_LOCATION', 'ACCESS_FINE_LOCATION']) {
      expect(manifest, contains('<uses-permission android:name="android.permission.$permission" />'));
    }
    expect(
      manifest,
      matches(
        RegExp(
          r'<service\s+android:name="com\.baseflow\.geolocator\.GeolocatorLocationService"\s+tools:node="remove"',
        ),
      ),
    );

    final rules = _read('android/app/proguard-rules.pro');
    for (final lib in [
      'org.bouncycastle.jsse',
      'org.conscrypt',
      'org.openjsse',
    ]) {
      expect(rules, contains('-dontwarn $lib.**'));
    }
    expect(
      rules,
      matches(
        RegExp(
          r'-assumenosideeffects class android\.util\.Log\s*\{[^}]*\bv\(\.\.\.\)[^}]*\bd\(\.\.\.\)',
        ),
      ),
    );

    final main = Directory('android/app/src/main')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('MainActivity.kt'))
        .map((f) => f.readAsStringSync());
    for (final text in main) {
      expect(text, isNot(contains('vn.travelconnect.app/map')));
    }
    expect(
      _read('android/app/build.gradle.kts'),
      isNot(contains('com.mapbox')),
    );
  });

  test('TC-50 pubspec ghim đúng, lock có ba gói, không còn mapbox, khoá không vào staging.json', () {
    expect(
      _read('pubspec.yaml'),
      matches(RegExp(r'^  vietmap_flutter_gl: 4\.1\.3\s*$', multiLine: true)),
    );

    final lock = _read('pubspec.lock');
    for (final entry in {
      'vietmap_flutter_gl': '4.1.3',
      'vietmap_gl_platform_interface': '1.1.0-pre.2',
      'vietmap_flutter_gl_web': '0.0.2-pre.2',
    }.entries) {
      expect(
        lock,
        matches(
          RegExp(
            '  ${entry.key}:\\r?\\n(?:    .*\\r?\\n)*?    version: "${RegExp.escape(entry.value)}"',
          ),
        ),
        reason: '${entry.key} ${entry.value}',
      );
    }
    expect(lock, isNot(contains('mapbox_maps_flutter')));
    expect(_read('config/staging.json'), isNot(contains('VIETMAP_TILE_KEY')));
    expect(_read('.gitignore'), contains('config/vietmap.local.json'));
  });
}
