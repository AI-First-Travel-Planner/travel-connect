// TASK-177 · TC-T177-10: đọc thẳng tệp nguồn, không cần build.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TC-T177-10: khai quyền CAMERA, máy ảnh không bắt buộc để máy không có máy ảnh vẫn cài được', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('<uses-permission android:name="android.permission.CAMERA" />'));
    for (final feature in ['android.hardware.camera', 'android.hardware.camera.autofocus']) {
      expect(
        manifest,
        contains('<uses-feature android:name="$feature" android:required="false" />'),
        reason: feature,
      );
    }
  });
}
