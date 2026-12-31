import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/media/image_sanitizer.dart';
import '../domain/photo_look.dart';
import '../domain/photo_painter.dart';

/// Dựng ảnh cuối cùng có bộ lọc và khung ngay trên máy (TASK-194). Không ném lỗi.
abstract interface class PhotoRenderer {
  /// [source] là JPEG đã làm sạch. Trả JPEG sẵn sàng tải; dựng không được thì `unsupported`.
  Future<ImageSanitizeOutcome> render(Uint8List source, {required PhotoLook look, required PhotoCaption caption});
}

final photoRendererProvider = Provider<PhotoRenderer>(
  (ref) => DevicePhotoRenderer(ref.watch(imageSanitizerProvider)),
);

class DevicePhotoRenderer implements PhotoRenderer {
  const DevicePhotoRenderer(this._sanitizer);

  final ImageSanitizer _sanitizer;

  @override
  Future<ImageSanitizeOutcome> render(
    Uint8List source, {
    required PhotoLook look,
    required PhotoCaption caption,
  }) async {
    try {
      return await _sanitizer.encode(await _draw(source, look, caption));
    } catch (_) {
      return const ImageNotSanitized(ImageSanitizeError.unsupported);
    }
  }

  static Future<Uint8List> _draw(Uint8List source, PhotoLook look, PhotoCaption caption) async {
    final codec = await ui.instantiateImageCodec(source);
    ui.Image? photo, drawn;
    ui.Picture? picture;
    try {
      photo = (await codec.getNextFrame()).image;
      final size = photoLookSize(ui.Size(photo.width.toDouble(), photo.height.toDouble()), look.frame);
      final (width, height) = (size.width.round(), size.height.round());
      final recorder = ui.PictureRecorder();
      paintPhotoLook(
        ui.Canvas(recorder),
        ui.Size(width.toDouble(), height.toDouble()),
        image: photo,
        look: look,
        caption: caption,
      );
      picture = recorder.endRecording();
      drawn = await picture.toImage(width, height);
      final bytes = await drawn.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
    } finally {
      codec.dispose();
      photo?.dispose();
      picture?.dispose();
      drawn?.dispose();
    }
  }
}
