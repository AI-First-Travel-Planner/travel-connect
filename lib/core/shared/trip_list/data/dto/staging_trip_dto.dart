import 'package:freezed_annotation/freezed_annotation.dart';

part 'staging_trip_dto.freezed.dart';
part 'staging_trip_dto.g.dart';

// DTO của `trip-api.md` v0.2 (staging). Tách khỏi `trip_manage_dto.dart` (nháp RD) để fixture giả giữ nguyên.
// Chỉ khai field có trong contract; field lạ bị json_serializable bỏ qua (rule 04).

@freezed
abstract class StagingTripStopDto with _$StagingTripStopDto {
  const factory StagingTripStopDto({
    required String destinationId,
    required String name,
    required int order,
  }) = _StagingTripStopDto;
  factory StagingTripStopDto.fromJson(Map<String, dynamic> json) => _$StagingTripStopDtoFromJson(json);
}

/// `PlanningSummary` §3.4. `jobStatus` giữ chuỗi: giá trị lạ phải thành `unknown`, không làm hỏng cả trang.
@freezed
abstract class StagingTripPlanningDto with _$StagingTripPlanningDto {
  const factory StagingTripPlanningDto({
    required String jobStatus,
    required bool optionsPending,
  }) = _StagingTripPlanningDto;
  factory StagingTripPlanningDto.fromJson(Map<String, dynamic> json) => _$StagingTripPlanningDtoFromJson(json);
}

/// `TripSummary` §3.5.
@freezed
abstract class StagingTripSummaryDto with _$StagingTripSummaryDto {
  const factory StagingTripSummaryDto({
    required String id,
    required List<StagingTripStopDto> destinations,
    String? startDate,
    String? endDate,
    int? calendarDays,
    required bool hasItinerary,
    required bool itineraryMismatch,
    StagingTripPlanningDto? planning,
    String? updatedAt,
    // v0.6: vắng ở máy chủ cũ.
    String? myRole,
    int? memberCount,
  }) = _StagingTripSummaryDto;
  factory StagingTripSummaryDto.fromJson(Map<String, dynamic> json) => _$StagingTripSummaryDtoFromJson(json);
}

/// Phần của `Trip` §3.4 mà hộp xác nhận xoá cần.
@freezed
abstract class StagingTripStateDto with _$StagingTripStateDto {
  const factory StagingTripStateDto({
    required String id,
    required bool hasItinerary,
    StagingTripPlanningDto? planning,
    int? memberCount,
  }) = _StagingTripStateDto;
  factory StagingTripStateDto.fromJson(Map<String, dynamic> json) => _$StagingTripStateDtoFromJson(json);
}

/// `{ id, deletedAt }` của `DELETE` §2.6.
@freezed
abstract class StagingTripDeletedDto with _$StagingTripDeletedDto {
  const factory StagingTripDeletedDto({required String id, required String deletedAt}) = _StagingTripDeletedDto;
  factory StagingTripDeletedDto.fromJson(Map<String, dynamic> json) => _$StagingTripDeletedDtoFromJson(json);
}

@freezed
abstract class StagingPaginationDto with _$StagingPaginationDto {
  const factory StagingPaginationDto({required int limit, required int offset, required int total}) =
      _StagingPaginationDto;
  factory StagingPaginationDto.fromJson(Map<String, dynamic> json) => _$StagingPaginationDtoFromJson(json);
}
