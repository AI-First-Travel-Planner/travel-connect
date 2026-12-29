import 'dart:typed_data';

import '../../../result/result.dart';
import 'media_object.dart';

/// Bốn bước tải một ảnh (`media-api.md` v0.1.1 §2.1 → §2.3). Thứ tự và thử lại do `MediaUploadController` lo.
abstract interface class MediaRepository {
  Future<Result<({MediaObject media, MediaUploadTicket ticket})>> requestUpload({
    required MediaKind kind,
    required String contentType,
    required int sizeBytes,
    required String idempotencyKey,
  });

  /// Tải thẳng JPEG đã làm sạch lên kho; `null` là xong.
  Future<MediaUploadError?> sendBytes(MediaUploadTicket ticket, Uint8List bytes);

  Future<Result<MediaObject>> complete(String mediaId, {required String idempotencyKey});

  Future<Result<MediaObject>> fetch(String mediaId);
}
