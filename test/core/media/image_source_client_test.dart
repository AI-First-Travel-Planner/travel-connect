// TASK-177 · TC-T177-1, 2: đọc quyền máy ảnh qua kênh nền tảng, tách "bị từ chối" khỏi "không mở được".

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:travel_connect/core/media/image_source_client.dart';

class _Platform extends ImagePickerPlatform {
  XFile? file;
  Object? error;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    if (error case final error?) throw error;
    return file;
  }
}

void main() {
  const channel = MethodChannel('vn.travelconnect.app/camera_permission');
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late _Platform platform;

  setUp(() {
    final original = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = platform = _Platform();
    addTearDown(() {
      ImagePickerPlatform.instance = original;
      messenger.setMockMethodCallHandler(channel, null);
    });
  });

  test('TC-T177-1: đọc quyền theo kênh; kênh lỗi hoặc không có thì coi như chưa có quyền', () async {
    final client = DeviceImageSourceClient();
    final calls = <String>[];
    for (final granted in [true, false]) {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return granted;
      });
      expect(await client.hasCameraPermission(), granted);
    }
    expect(calls, ['isGranted', 'isGranted']);

    messenger.setMockMethodCallHandler(channel, (_) async => throw PlatformException(code: 'hong'));
    expect(await client.hasCameraPermission(), isFalse);
    messenger.setMockMethodCallHandler(channel, null);
    expect(await client.hasCameraPermission(), isFalse);
  });

  test('TC-T177-2: bị từ chối, không mở được, huỷ, có ảnh là bốn kết quả khác nhau', () async {
    final client = DeviceImageSourceClient();

    platform.error = PlatformException(code: 'camera_access_denied');
    expect(await client.pick(ImageOrigin.camera), isA<ImagePickDenied>());
    platform.error = PlatformException(code: 'no_available_camera');
    expect(await client.pick(ImageOrigin.camera), isA<ImagePickFailed>());
    platform.error = StateError('hỏng');
    expect(await client.pick(ImageOrigin.camera), isA<ImagePickFailed>());

    platform.error = null;
    expect(await client.pick(ImageOrigin.camera), isA<ImagePickCancelled>());
    platform.file = XFile('/cache/anh.jpg');
    final picked = await client.pick(ImageOrigin.camera);
    expect((picked as ImagePicked).path, '/cache/anh.jpg');
  });
}
