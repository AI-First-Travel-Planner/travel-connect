// TASK-177 · TC-T177-1, 2: đọc quyền máy ảnh qua kênh nền tảng, tách "bị từ chối" khỏi "không mở được".
// TASK-190 · TC-T190-9, 10: chọn nhiều ảnh bằng trình chọn của Android.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:travel_connect/core/media/image_source_client.dart';

class _Platform extends ImagePickerPlatform {
  XFile? file;
  List<XFile> files = const [];
  Object? error;
  final sources = <ImageSource>[];
  final limits = <int?>[];

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    sources.add(source);
    if (error case final error?) throw error;
    return file;
  }

  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async {
    limits.add(options.limit);
    if (error case final error?) throw error;
    return files;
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

  test('TC-T190-9: chọn nhiều gửi đúng giới hạn; có ảnh, đã đóng, không mở được', () async {
    final client = DeviceImageSourceClient();
    platform.files = [XFile('/cache/a.jpg'), XFile('/cache/b.jpg')];
    expect(await client.pickMany(limit: 2), ['/cache/a.jpg', '/cache/b.jpg']);
    expect(platform.limits, [2]);

    platform.files = const [];
    expect(await client.pickMany(limit: 2), isEmpty);
    platform.error = PlatformException(code: 'hong');
    expect(await client.pickMany(limit: 2), isNull);
  });

  test('TC-T190-10: chỉ còn một ảnh thì gọi chọn một ảnh, vì plugin không nhận giới hạn 1', () async {
    final client = DeviceImageSourceClient();
    platform.file = XFile('/cache/a.jpg');
    expect(await client.pickMany(limit: 1), ['/cache/a.jpg']);
    expect(platform.sources, [ImageSource.gallery]);
    expect(platform.limits, isEmpty);

    platform.file = null;
    expect(await client.pickMany(limit: 1), isEmpty);
  });
}
