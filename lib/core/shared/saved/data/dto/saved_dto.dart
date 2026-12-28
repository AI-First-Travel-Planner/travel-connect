import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../community/data/dto/community_dto.dart';

part 'saved_dto.freezed.dart';
part 'saved_dto.g.dart';

// DTO của `community-api.md` v0.1.3 §3.9 `SavedItem` và phần `Place` (`place-api.md` v0.5 §3.1) app đọc ở TASK-148 §5.
// Field khác của `Place` bị json_serializable bỏ qua (rule 04).

/// `Place`: chỉ `id`, `type`, `name`, `address`, `category`, `diningCategory`.
@freezed
abstract class SavedPlaceDto with _$SavedPlaceDto {
  const factory SavedPlaceDto({
    required String id,
    required String type,
    required String name,
    String? address,
    String? category,
    String? diningCategory,
  }) = _SavedPlaceDto;
  factory SavedPlaceDto.fromJson(Map<String, dynamic> json) => _$SavedPlaceDtoFromJson(json);
}

/// `SavedItem`. `kind` giữ chuỗi để kind lạ không làm hỏng cả trang.
@freezed
abstract class SavedItemDto with _$SavedItemDto {
  const factory SavedItemDto({
    required String kind,
    required DateTime savedAt,
    String? note,
    SavedPlaceDto? place,
    SharedTripSummaryDto? sharedTrip,
  }) = _SavedItemDto;
  factory SavedItemDto.fromJson(Map<String, dynamic> json) => _$SavedItemDtoFromJson(json);
}
