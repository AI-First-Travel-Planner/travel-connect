// TASK-177 · TC-T177-10, TASK-178 · TC-T178-14: đọc thẳng tệp nguồn, không cần build.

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

  test('TC-T178-14: khai hai quyền xem ảnh, không khai quyền video và vị trí của ảnh', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    for (final name in ['READ_MEDIA_IMAGES', 'READ_MEDIA_VISUAL_USER_SELECTED']) {
      expect(manifest, contains('<uses-permission android:name="android.permission.$name" />'), reason: name);
    }
    for (final name in ['READ_MEDIA_VIDEO', 'ACCESS_MEDIA_LOCATION']) {
      expect(manifest, isNot(contains(name)), reason: name);
    }
  });
}
