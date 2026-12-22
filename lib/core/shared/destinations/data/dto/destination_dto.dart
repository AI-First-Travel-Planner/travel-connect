import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../models/models.dart';

part 'destination_dto.freezed.dart';
part 'destination_dto.g.dart';

// DTO của `trip-api.md` v0.2 §3.1. Chỉ khai field có trong contract; field lạ bị json_serializable bỏ qua (rule 04).

/// `Destination` §3.1. `code` giữ chuỗi, không ép vào enum 6 giá trị: danh mục sẽ thêm nơi (R-11.1).
@freezed
abstract class DestinationDto with _$DestinationDto {
  const factory DestinationDto({
    required String id,
    required String code,
    required String name,
    // App không dùng (luôn `Asia/Ho_Chi_Minh`); thiếu thì không làm hỏng cả danh mục.
    String? timezone,
  }) = _DestinationDto;
  factory DestinationDto.fromJson(Map<String, dynamic> json) => _$DestinationDtoFromJson(json);
}

/// `pagination` nằm ngoài `data` (`_conventions.md`).
@freezed
abstract class DestinationPaginationDto with _$DestinationPaginationDto {
  const factory DestinationPaginationDto({required int limit, required int offset, required int total}) =
      _DestinationPaginationDto;
  factory DestinationPaginationDto.fromJson(Map<String, dynamic> json) => _$DestinationPaginationDtoFromJson(json);
}

extension DestinationDtoMapper on DestinationDto {
  /// Contract không có tỉnh thành và toạ độ: `province` rỗng, `lat`/`lng` null (thời gian di chuyển "chưa xác định").
  Destination toDomain() => Destination(id: id, code: code, name: name, province: '');
}
