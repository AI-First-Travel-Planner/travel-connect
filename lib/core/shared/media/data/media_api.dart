import '../../../network/api_client.dart';
import '../../../result/result.dart';
import 'dto/media_dto.dart';

/// Đường dẫn của media-api, gom một chỗ.
abstract final class MediaPaths {
  static const uploads = '/api/app/v1/media/uploads';
  static String complete(String mediaId) => '/api/app/v1/media/uploads/${Uri.encodeComponent(mediaId)}/complete';
  static String media(String mediaId) => '/api/app/v1/media/${Uri.encodeComponent(mediaId)}';
}

/// Client HTTP typed cho `media-api.md` v0.1.1 §2.1 → §2.3 (TASK-151). Chỉ tầng `data` gọi lớp này (rule 03 luật 2).
class MediaApi {
  const MediaApi(this._client);

  final ApiClient _client;

  Future<Result<MediaDto>> requestUpload({
    required String kind,
    required String contentType,
    required int sizeBytes,
    required String idempotencyKey,
  }) => _client.post(
    MediaPaths.uploads,
    body: {'kind': kind, 'contentType': contentType, 'sizeBytes': sizeBytes},
    idempotencyKey: idempotencyKey,
    parse: _media,
  );

  Future<Result<MediaDto>> complete(String mediaId, {required String idempotencyKey}) => _client.post(
    MediaPaths.complete(mediaId),
    body: const <String, dynamic>{},
    idempotencyKey: idempotencyKey,
    parse: _media,
  );

  Future<Result<MediaDto>> fetch(String mediaId) => _client.get(MediaPaths.media(mediaId), parse: _media);

  static MediaDto _media(Object? data) => MediaDto.fromJson(data as Map<String, dynamic>);
}
