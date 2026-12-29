import 'package:freezed_annotation/freezed_annotation.dart';

part 'explore_place_dto.freezed.dart';
part 'explore_place_dto.g.dart';

// `place-api.md` v0.6 §3.1, chỉ khai field RD-02 dùng (TASK-133 §5). `coverPhoto` chưa đọc: ảnh chờ chỗ ghi công ở
// RD-06 (TASK-138, §11 A7).

@freezed
abstract class ExplorePlaceDto with _$ExplorePlaceDto {
  const factory ExplorePlaceDto({
    required String id,
    required String type,
    required String name,
    String? address,
    String? category,
    String? diningCategory,
    ExploreCoordinatesDto? coordinates,
    double? rating,
    int? ratingCount,
  }) = _ExplorePlaceDto;
  factory ExplorePlaceDto.fromJson(Map<String, dynamic> json) => _$ExplorePlaceDtoFromJson(json);
}

@freezed
abstract class ExploreCoordinatesDto with _$ExploreCoordinatesDto {
  const factory ExploreCoordinatesDto({required double lat, required double lng}) = _ExploreCoordinatesDto;
  factory ExploreCoordinatesDto.fromJson(Map<String, dynamic> json) => _$ExploreCoordinatesDtoFromJson(json);
}
