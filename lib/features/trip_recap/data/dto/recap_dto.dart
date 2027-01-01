// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'recap_dto.freezed.dart';
part 'recap_dto.g.dart';

// DTO chỉ đọc đúng các field ở TASK-043 §5 và TASK-223 §5: `route-api.md` v0.3 §3.1, `itinerary-api.md` v0.22 §2.7,
// `Photo` ở `place-api.md` v0.11 §3.7. Field khác bỏ qua.
// Feature có DTO riêng, không import DTO của `map` hay `itinerary` (rule 03 luật 3).

@freezed
abstract class RecapMapDto with _$RecapMapDto {
  const factory RecapMapDto({
    required int itineraryVersion,
    String? polylineEncoding,
    @Default(<RecapMapDayDto>[]) List<RecapMapDayDto> days,
  }) = _RecapMapDto;
  factory RecapMapDto.fromJson(Map<String, dynamic> json) => _$RecapMapDtoFromJson(json);
}

@freezed
abstract class RecapMapDayDto with _$RecapMapDayDto {
  const factory RecapMapDayDto({
    required String date,
    @Default(<RecapPointDto>[]) List<RecapPointDto> points,
    @Default(<RecapSegmentDto>[]) List<RecapSegmentDto> segments,
  }) = _RecapMapDayDto;
  factory RecapMapDayDto.fromJson(Map<String, dynamic> json) => _$RecapMapDayDtoFromJson(json);
}

@freezed
abstract class RecapPointDto with _$RecapPointDto {
  const factory RecapPointDto({
    required int order,
    required String activityId,
    required String name,
    RecapCoordinatesDto? coordinates,
  }) = _RecapPointDto;
  factory RecapPointDto.fromJson(Map<String, dynamic> json) => _$RecapPointDtoFromJson(json);
}

@freezed
abstract class RecapCoordinatesDto with _$RecapCoordinatesDto {
  const factory RecapCoordinatesDto({required double lat, required double lng}) = _RecapCoordinatesDto;
  factory RecapCoordinatesDto.fromJson(Map<String, dynamic> json) => _$RecapCoordinatesDtoFromJson(json);
}

@freezed
abstract class RecapSegmentDto with _$RecapSegmentDto {
  const factory RecapSegmentDto({
    String? fromActivityId,
    String? toActivityId,
    String? status,
    String? encodedPolyline,
  }) = _RecapSegmentDto;
  factory RecapSegmentDto.fromJson(Map<String, dynamic> json) => _$RecapSegmentDtoFromJson(json);
}

@freezed
abstract class RecapItineraryDto with _$RecapItineraryDto {
  const factory RecapItineraryDto({
    required int version,
    @Default(<RecapItineraryDayDto>[]) List<RecapItineraryDayDto> days,
  }) = _RecapItineraryDto;
  factory RecapItineraryDto.fromJson(Map<String, dynamic> json) => _$RecapItineraryDtoFromJson(json);
}

@freezed
abstract class RecapItineraryDayDto with _$RecapItineraryDayDto {
  const factory RecapItineraryDayDto({
    required String date,
    int? dayIndex,
    String? destinationId,
    @Default(<RecapActivityDto>[]) List<RecapActivityDto> activities,
    @Default(<RecapLegDto>[]) List<RecapLegDto> legs,
  }) = _RecapItineraryDayDto;
  factory RecapItineraryDayDto.fromJson(Map<String, dynamic> json) => _$RecapItineraryDayDtoFromJson(json);
}

@freezed
abstract class RecapActivityDto with _$RecapActivityDto {
  const factory RecapActivityDto({required String id, String? startTime, String? endTime, RecapPlaceDto? place}) =
      _RecapActivityDto;
  factory RecapActivityDto.fromJson(Map<String, dynamic> json) => _$RecapActivityDtoFromJson(json);
}

@freezed
abstract class RecapPlaceDto with _$RecapPlaceDto {
  const factory RecapPlaceDto({
    String? id,
    String? origin,
    String? address,

    /// URL ký không được ghi ra JSON (ADR-E11 mục 5).
    @JsonKey(fromJson: recapPhotoOrNull, includeToJson: false) RecapPhotoDto? coverPhoto,
  }) = _RecapPlaceDto;
  factory RecapPlaceDto.fromJson(Map<String, dynamic> json) => _$RecapPlaceDtoFromJson(json);
}

@freezed
abstract class RecapPhotoDto with _$RecapPhotoDto {
  const factory RecapPhotoDto({
    required String url,
    required int width,
    required int height,
    required String author,
    String? license,
    String? sourceUrl,
  }) = _RecapPhotoDto;
  factory RecapPhotoDto.fromJson(Map<String, dynamic> json) => _$RecapPhotoDtoFromJson(json);
}

/// Ảnh sai hình dạng chỉ mất ảnh đó, không làm hỏng cả phim. Nhận `Object?`: khai `Map` thì mã sinh ép kiểu bên ngoài
/// hàm này và ném lỗi trước khi vào đây.
RecapPhotoDto? recapPhotoOrNull(Object? json) {
  if (json is! Map<String, dynamic>) return null;
  try {
    return RecapPhotoDto.fromJson(json);
  } catch (_) {
    return null;
  }
}

@freezed
abstract class RecapLegDto with _$RecapLegDto {
  const factory RecapLegDto({
    String? fromActivityId,
    String? toActivityId,
    String? transportMode,
    RecapLegDurationDto? duration,
    RecapLegDistanceDto? distance,
    RecapLegSourceDto? source,
  }) = _RecapLegDto;
  factory RecapLegDto.fromJson(Map<String, dynamic> json) => _$RecapLegDtoFromJson(json);
}

@freezed
abstract class RecapLegDurationDto with _$RecapLegDurationDto {
  const factory RecapLegDurationDto({int? minutes}) = _RecapLegDurationDto;
  factory RecapLegDurationDto.fromJson(Map<String, dynamic> json) => _$RecapLegDurationDtoFromJson(json);
}

@freezed
abstract class RecapLegDistanceDto with _$RecapLegDistanceDto {
  const factory RecapLegDistanceDto({int? meters}) = _RecapLegDistanceDto;
  factory RecapLegDistanceDto.fromJson(Map<String, dynamic> json) => _$RecapLegDistanceDtoFromJson(json);
}

@freezed
abstract class RecapLegSourceDto with _$RecapLegSourceDto {
  const factory RecapLegSourceDto({String? name}) = _RecapLegSourceDto;
  factory RecapLegSourceDto.fromJson(Map<String, dynamic> json) => _$RecapLegSourceDtoFromJson(json);
}
