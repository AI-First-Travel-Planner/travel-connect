import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../links/external_link_opener.dart' show isOpenableLink;
import '../../../../models/models.dart';

part 'destination_dto.freezed.dart';
part 'destination_dto.g.dart';

// DTO của `trip-api.md` v0.5 §3.1. Chỉ khai field có trong contract; field lạ bị json_serializable bỏ qua (rule 04).

/// `Destination` §3.1. `code` giữ chuỗi, không ép vào enum 6 giá trị: danh mục sẽ thêm nơi (R-11.1).
@freezed
abstract class DestinationDto with _$DestinationDto {
  const factory DestinationDto({
    required String id,
    required String code,
    required String name,
    // App không dùng (luôn `Asia/Ho_Chi_Minh`); thiếu thì không làm hỏng cả danh mục.
    String? timezone,
    @Default(<DestinationPhotoDto>[]) @JsonKey(fromJson: _photosFromJson) List<DestinationPhotoDto> photos,
    @JsonKey(fromJson: _photoFromJson) DestinationPhotoDto? coverPhoto,
  }) = _DestinationDto;
  factory DestinationDto.fromJson(Map<String, dynamic> json) => _$DestinationDtoFromJson(json);
}

/// `Photo` (`place-api.md` §3.7).
@freezed
abstract class DestinationPhotoDto with _$DestinationPhotoDto {
  const factory DestinationPhotoDto({
    required String url,
    required int width,
    required int height,
    required String author,
    String? license,
    String? licenseUrl,
    String? sourceUrl,
  }) = _DestinationPhotoDto;
  factory DestinationPhotoDto.fromJson(Map<String, dynamic> json) => _$DestinationPhotoDtoFromJson(json);
}

/// Ảnh sai hình dạng chỉ mất ảnh đó, không làm hỏng cả danh mục (TASK-180 AC-T180-6).
DestinationPhotoDto? _photoFromJson(Object? json) {
  if (json is! Map<String, dynamic>) return null;
  try {
    return DestinationPhotoDto.fromJson(json);
  } catch (_) {
    return null;
  }
}

List<DestinationPhotoDto> _photosFromJson(Object? json) => [
  if (json is List)
    for (final item in json) ?_photoFromJson(item),
];

/// `pagination` nằm ngoài `data` (`_conventions.md`).
@freezed
abstract class DestinationPaginationDto with _$DestinationPaginationDto {
  const factory DestinationPaginationDto({required int limit, required int offset, required int total}) =
      _DestinationPaginationDto;
  factory DestinationPaginationDto.fromJson(Map<String, dynamic> json) => _$DestinationPaginationDtoFromJson(json);
}

extension DestinationDtoMapper on DestinationDto {
  /// Contract không có tỉnh thành và toạ độ: `province` rỗng, `lat`/`lng` null (thời gian di chuyển "chưa xác định").
  Destination toDomain() => Destination(
    id: id,
    code: code,
    name: name,
    province: '',
    photos: [for (final photo in photos) ?_photo(photo)].take(_maxPhotos).toList(),
    coverPhoto: _photo(coverPhoto),
  );
}

/// `Photo` nhúng trong contract khác: thiếu, sai hình dạng hoặc trượt một luật của [_photo] thì `null`.
DestinationPhoto? photoFromJson(Object? json) => _photo(_photoFromJson(json));

/// Trần số ảnh của một nơi theo contract §3.1.
const _maxPhotos = 4;

/// Ảnh trượt một luật thì bỏ (TASK-180 §6.1). Thiếu tác giả cũng bỏ: ảnh không ghi công được thì không được hiện.
DestinationPhoto? _photo(DestinationPhotoDto? dto) {
  if (dto == null) return null;
  final url = Uri.tryParse(dto.url);
  final author = dto.author.trim();
  if (url == null || url.scheme != 'https' || url.host.isEmpty) return null;
  if (author.isEmpty || dto.width <= 0 || dto.height <= 0) return null;
  final license = dto.license?.trim() ?? '';
  return DestinationPhoto(
    url: url,
    width: dto.width,
    height: dto.height,
    author: author,
    license: license.isEmpty ? null : license,
    licenseUrl: _link(dto.licenseUrl),
    sourceUrl: _link(dto.sourceUrl),
  );
}

Uri? _link(String? value) {
  final uri = value == null ? null : Uri.tryParse(value);
  return uri != null && isOpenableLink(uri) ? uri : null;
}
