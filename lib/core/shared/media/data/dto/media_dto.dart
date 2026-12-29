import 'package:freezed_annotation/freezed_annotation.dart';

part 'media_dto.freezed.dart';
part 'media_dto.g.dart';

/// `Upload` của `media-api.md` v0.1.1 §3.2. Không sinh `toString`: [fields] là bí mật ngắn hạn.
@Freezed(toStringOverride: false)
abstract class UploadDto with _$UploadDto {
  const factory UploadDto({
    required String url,
    required String method,
    required String fileField,
    required Map<String, String> fields,
    required DateTime expiresAt,
  }) = _UploadDto;
  factory UploadDto.fromJson(Map<String, dynamic> json) => _$UploadDtoFromJson(json);
}

/// `MediaObject` của §3.1, chỉ các field app dùng. Không sinh `toString`: [url], [thumbUrl] là URL ký.
@Freezed(toStringOverride: false)
abstract class MediaDto with _$MediaDto {
  const factory MediaDto({
    required String mediaId,
    required String kind,
    required String status,
    required String moderation,
    String? rejectionReason,
    String? failureReason,
    int? width,
    int? height,
    String? url,
    String? thumbUrl,
    UploadDto? upload,
  }) = _MediaDto;
  factory MediaDto.fromJson(Map<String, dynamic> json) => _$MediaDtoFromJson(json);
}
