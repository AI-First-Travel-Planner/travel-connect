import 'dart:typed_data';

import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/media_object.dart';
import '../domain/media_repository.dart';
import 'direct_uploader.dart';
import 'dto/media_dto.dart';
import 'media_api.dart';

/// Tải ảnh qua `travel-backend` và kho ảnh (TASK-151, media-api v0.1.1).
class RemoteMediaRepository implements MediaRepository {
  const RemoteMediaRepository({required this._api, required this._uploader});

  final MediaApi _api;
  final DirectUploader _uploader;

  @override
  Future<Result<({MediaObject media, MediaUploadTicket ticket})>> requestUpload({
    required MediaKind kind,
    required String contentType,
    required int sizeBytes,
    required String idempotencyKey,
  }) async {
    final result = await _api.requestUpload(
      kind: kind.wire,
      contentType: contentType,
      sizeBytes: sizeBytes,
      idempotencyKey: idempotencyKey,
    );
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        final upload = value.upload;
        // §2.1 luôn có `upload`; thiếu là sai contract, coi như lỗi máy chủ.
        if (upload == null) return const Err(ServerFailure());
        return Ok((
          media: _toDomain(value),
          ticket: MediaUploadTicket(
            url: upload.url,
            method: upload.method,
            fileField: upload.fileField,
            fields: upload.fields,
            expiresAt: upload.expiresAt,
          ),
        ));
    }
  }

  @override
  Future<MediaUploadError?> sendBytes(MediaUploadTicket ticket, Uint8List bytes) => _uploader.send(ticket, bytes);

  @override
  Future<Result<MediaObject>> complete(String mediaId, {required String idempotencyKey}) async =>
      _map(await _api.complete(mediaId, idempotencyKey: idempotencyKey));

  @override
  Future<Result<MediaObject>> fetch(String mediaId) async => _map(await _api.fetch(mediaId));

  static Result<MediaObject> _map(Result<MediaDto> result) => switch (result) {
    Ok(:final value) => Ok(_toDomain(value)),
    Err(:final failure) => Err(failure),
  };

  static MediaObject _toDomain(MediaDto dto) => MediaObject(
    mediaId: dto.mediaId,
    kind: _known(MediaKind.values, dto.kind, (v) => v.wire),
    // `status` lạ coi như đang kiểm, hỏi tiếp tới hết giờ (§3.3).
    status: _known(MediaStatus.values, dto.status, (v) => v.wire) ?? MediaStatus.processing,
    moderation: _known(ModerationStatus.values, dto.moderation, (v) => v.wire),
    rejectionReason: _known(RejectionReason.values, dto.rejectionReason, (v) => v.wire),
    failureReason: _known(FailureReason.values, dto.failureReason, (v) => v.wire),
    width: dto.width,
    height: dto.height,
    url: dto.url,
    thumbUrl: dto.thumbUrl,
  );

  static T? _known<T>(List<T> values, String? raw, String Function(T value) wire) {
    for (final value in values) {
      if (wire(value) == raw) return value;
    }
    return null;
  }
}
