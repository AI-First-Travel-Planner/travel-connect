// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_map_dto.freezed.dart';
part 'trip_map_dto.g.dart';

// DTO chỉ đọc đúng các field ở TASK-086 §5: `route-api.md` v0.2 §3.1 (`ItineraryMap`) và phần `MapItineraryDto` của
// `itinerary-api.md` v0.11 §2.7. Field khác bỏ qua. Enum giữ dạng chuỗi để mapper đổi giá trị lạ thành `null`.
// Feature `map` có DTO riêng, không import DTO của feature `itinerary` (rule 03 luật 3).

@freezed
abstract class ItineraryMapDto with _$ItineraryMapDto {
  @JsonSerializable(explicitToJson: true)
  const factory ItineraryMapDto({
    required int itineraryVersion,
    String? polylineEncoding,
    @Default(<MapDayDto>[]) List<MapDayDto> days,
  }) = _ItineraryMapDto;
  factory ItineraryMapDto.fromJson(Map<String, dynamic> json) => _$ItineraryMapDtoFromJson(json);
}

@freezed
abstract class MapDayDto with _$MapDayDto {
  @JsonSerializable(explicitToJson: true)
  const factory MapDayDto({
    required String date,
    @Default(<MapPointDto>[]) List<MapPointDto> points,
    @Default(<MapUnlocatableDto>[]) List<MapUnlocatableDto> unlocatable,
    @Default(<MapSegmentDto>[]) List<MapSegmentDto> segments,
  }) = _MapDayDto;
  factory MapDayDto.fromJson(Map<String, dynamic> json) => _$MapDayDtoFromJson(json);
}

@freezed
abstract class MapPointDto with _$MapPointDto {
  @JsonSerializable(explicitToJson: true)
  const factory MapPointDto({
    required int order,
    required String activityId,
    String? placeId,
    required String name,
    String? type,
    MapCoordinatesDto? coordinates,
  }) = _MapPointDto;
  factory MapPointDto.fromJson(Map<String, dynamic> json) => _$MapPointDtoFromJson(json);
}

@freezed
abstract class MapCoordinatesDto with _$MapCoordinatesDto {
  const factory MapCoordinatesDto({required double lat, required double lng}) = _MapCoordinatesDto;
  factory MapCoordinatesDto.fromJson(Map<String, dynamic> json) => _$MapCoordinatesDtoFromJson(json);
}

@freezed
abstract class MapUnlocatableDto with _$MapUnlocatableDto {
  const factory MapUnlocatableDto({
    required int order,
    required String activityId,
    String? placeId,
    required String name,
    String? type,
  }) = _MapUnlocatableDto;
  factory MapUnlocatableDto.fromJson(Map<String, dynamic> json) => _$MapUnlocatableDtoFromJson(json);
}

@freezed
abstract class MapSegmentDto with _$MapSegmentDto {
  const factory MapSegmentDto({
    String? legId,
    String? fromActivityId,
    String? toActivityId,
    String? status,
    String? encodedPolyline,
  }) = _MapSegmentDto;
  factory MapSegmentDto.fromJson(Map<String, dynamic> json) => _$MapSegmentDtoFromJson(json);
}

@freezed
abstract class MapItineraryDto with _$MapItineraryDto {
  @JsonSerializable(explicitToJson: true)
  const factory MapItineraryDto({
    required int version,
    @Default(<MapItineraryDayDto>[]) List<MapItineraryDayDto> days,
  }) = _MapItineraryDto;
  factory MapItineraryDto.fromJson(Map<String, dynamic> json) => _$MapItineraryDtoFromJson(json);
}

@freezed
abstract class MapItineraryDayDto with _$MapItineraryDayDto {
  @JsonSerializable(explicitToJson: true)
  const factory MapItineraryDayDto({
    required String date,
    int? dayIndex,
    @Default(<MapActivityDto>[]) List<MapActivityDto> activities,
    @Default(<MapLegDto>[]) List<MapLegDto> legs,
  }) = _MapItineraryDayDto;
  factory MapItineraryDayDto.fromJson(Map<String, dynamic> json) => _$MapItineraryDayDtoFromJson(json);
}

@freezed
abstract class MapActivityDto with _$MapActivityDto {
  @JsonSerializable(explicitToJson: true)
  const factory MapActivityDto({required String id, String? startTime, MapPlaceDto? place}) = _MapActivityDto;
  factory MapActivityDto.fromJson(Map<String, dynamic> json) => _$MapActivityDtoFromJson(json);
}

@freezed
abstract class MapPlaceDto with _$MapPlaceDto {
  const factory MapPlaceDto({String? address, double? rating, int? ratingCount}) = _MapPlaceDto;
  factory MapPlaceDto.fromJson(Map<String, dynamic> json) => _$MapPlaceDtoFromJson(json);
}

@freezed
abstract class MapLegDto with _$MapLegDto {
  @JsonSerializable(explicitToJson: true)
  const factory MapLegDto({
    required String id,
    String? fromActivityId,
    String? toActivityId,
    String? transportMode,
    MapLegDurationDto? duration,
    MapLegDistanceDto? distance,
    MapLegSourceDto? source,
  }) = _MapLegDto;
  factory MapLegDto.fromJson(Map<String, dynamic> json) => _$MapLegDtoFromJson(json);
}

@freezed
abstract class MapLegDurationDto with _$MapLegDurationDto {
  const factory MapLegDurationDto({int? minutes}) = _MapLegDurationDto;
  factory MapLegDurationDto.fromJson(Map<String, dynamic> json) => _$MapLegDurationDtoFromJson(json);
}

@freezed
abstract class MapLegDistanceDto with _$MapLegDistanceDto {
  const factory MapLegDistanceDto({int? meters}) = _MapLegDistanceDto;
  factory MapLegDistanceDto.fromJson(Map<String, dynamic> json) => _$MapLegDistanceDtoFromJson(json);
}

@freezed
abstract class MapLegSourceDto with _$MapLegSourceDto {
  const factory MapLegSourceDto({String? name, bool? isEstimate}) = _MapLegSourceDto;
  factory MapLegSourceDto.fromJson(Map<String, dynamic> json) => _$MapLegSourceDtoFromJson(json);
}
