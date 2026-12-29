import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart' show ImagePickerPlatform;

/// Nơi lấy ảnh.
enum ImageOrigin { gallery, camera }

/// Kết quả một lần mở thư viện hoặc máy ảnh.
sealed class ImagePickOutcome {
  const ImagePickOutcome();
}

/// Có ảnh. [path] là tệp tạm trong cache của app, còn nguyên EXIF: chỉ đưa cho bước làm sạch, không log.
final class ImagePicked extends ImagePickOutcome {
  const ImagePicked(this.path);

  final String path;
}

final class ImagePickCancelled extends ImagePickOutcome {
  const ImagePickCancelled();
}

/// Không mở được (vd máy không có ứng dụng máy ảnh).
final class ImagePickFailed extends ImagePickOutcome {
  const ImagePickFailed();
}

/// Chọn hoặc chụp một ảnh (TASK-151, ADR-AP-03). Không ném lỗi.
abstract interface class ImageSourceClient {
  Future<ImagePickOutcome> pick(ImageOrigin origin);
}

final imageSourceClientProvider = Provider<ImageSourceClient>(
  (ref) => throw UnimplementedError('Gắn ImageSourceClient ở data_overrides.dart'),
);

/// Photo Picker và ứng dụng máy ảnh của Android, không cần quyền nào (NFR-06). File duy nhất import `image_picker`.
class DeviceImageSourceClient implements ImageSourceClient {
  DeviceImageSourceClient() {
    // Từ Android 16 plugin luôn dùng Photo Picker; bản thấp hơn phải bật, nếu không sẽ mở trình chọn tệp chung.
    final platform = ImagePickerPlatform.instance;
    if (platform is ImagePickerAndroid) platform.useAndroidPhotoPicker = true;
  }

  final _picker = ImagePicker();

  @override
  Future<ImagePickOutcome> pick(ImageOrigin origin) async {
    try {
      final file = await _picker.pickImage(
        source: switch (origin) {
          ImageOrigin.gallery => ImageSource.gallery,
          ImageOrigin.camera => ImageSource.camera,
        },
        requestFullMetadata: false,
      );
      return file == null ? const ImagePickCancelled() : ImagePicked(file.path);
    } catch (_) {
      return const ImagePickFailed();
    }
  }
}
