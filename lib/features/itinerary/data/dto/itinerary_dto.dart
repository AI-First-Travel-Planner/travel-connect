// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/shared/stay_choices/data/dto/stay_choices_dto.dart';
import '../../../../core/shared/trip_cost/data/dto/cost_estimate_dto.dart';

part 'itinerary_dto.freezed.dart';
part 'itinerary_dto.g.dart';

// DTO đọc đúng các field TASK-028 §5, TASK-029 §5 dùng từ `itinerary.md` v0.1-draft; field khác bỏ qua.
// Enum giữ dạng chuỗi để mapper đổi giá trị lạ thành "chưa xác định" thay vì lỗi.
// `itinerary-api.md` v0.11 (backend đang chạy) chưa có `version`, `position`, `kind`, `durationMinutes`, `backup`,
// `note`, `budgetVnd` của hoạt động: đọc là tuỳ chọn, mapper suy khi vắng (TASK-051 FR-T051-1).

@freezed
abstract class ItineraryDto with _$ItineraryDto {
  @JsonSerializable(explicitToJson: true)
  const factory ItineraryDto({
    required String tripId,
    required int version,
    @Default(<ItineraryDayDto>[]) List<ItineraryDayDto> days,
    List<LodgingOptionsDto>? lodgingOptions,
    CostEstimateDto? costEstimate,
    String? timezone,
    ItineraryMismatchDto? mismatch,

    /// Giữ phần tử thô: `PlaceDto` bắt buộc `id` và `name`, một dòng thiếu thì parse thẳng sẽ làm hỏng cả lịch.
    /// Mapper đọc từng dòng và bỏ dòng hỏng (TASK-088 FR-T088-1). Schema staging chỉ ghi `JsonNode`.
    @Default(<Object?>[]) List<Object?> unscheduledSuggestions,
  }) = _ItineraryDto;
  factory ItineraryDto.fromJson(Map<String, dynamic> json) => _$ItineraryDtoFromJson(json);
}

/// `Itinerary.mismatch` (§3.9): app chỉ đọc `isMismatched`, không đọc `reasons` (TASK-123 FR-T123-1).
@freezed
abstract class ItineraryMismatchDto with _$ItineraryMismatchDto {
  const factory ItineraryMismatchDto({@Default(false) bool isMismatched}) = _ItineraryMismatchDto;
  factory ItineraryMismatchDto.fromJson(Map<String, dynamic> json) => _$ItineraryMismatchDtoFromJson(json);
}

@freezed
abstract class ItineraryDayDto with _$ItineraryDayDto {
  @JsonSerializable(explicitToJson: true)
  const factory ItineraryDayDto({
    required String date,
    required int dayIndex,
    required String destinationId,
    @Default(<ActivityDto>[]) List<ActivityDto> activities,
    @Default(<LegDto>[]) List<LegDto> legs,
    List<StayChoiceDto>? diningOptions,
  }) = _ItineraryDayDto;
  factory ItineraryDayDto.fromJson(Map<String, dynamic> json) => _$ItineraryDayDtoFromJson(json);
}

@freezed
abstract class ActivityDto with _$ActivityDto {
  @JsonSerializable(explicitToJson: true)
  const factory ActivityDto({
    required String id,
    int? version,
    int? position,
    String? kind,
    required String date,
    required String startTime,
    required String endTime,
    int? durationMinutes,
    required PlaceDto place,
    required bool isPinned,
    @Default(false) bool isManuallyEdited,
    @Default(<ActivityWarningDto>[]) List<ActivityWarningDto> warnings,
    ActivityBackupDto? backup,
    String? note,
    int? budgetVnd,
  }) = _ActivityDto;
  factory ActivityDto.fromJson(Map<String, dynamic> json) => _$ActivityDtoFromJson(json);
}

@freezed
abstract class ActivityBackupDto with _$ActivityBackupDto {
  @JsonSerializable(explicitToJson: true)
  const factory ActivityBackupDto({required PlaceDto place}) = _ActivityBackupDto;
  factory ActivityBackupDto.fromJson(Map<String, dynamic> json) => _$ActivityBackupDtoFromJson(json);
}

@freezed
abstract class PlaceDto with _$PlaceDto {
  @JsonSerializable(explicitToJson: true)
  const factory PlaceDto({
    required String id,
    String? origin,
    String? type,
    required String name,
    String? destinationId,
    double? rating,
    int? ratingCount,
    OpeningHoursDto? openingHours,
    PriceDto? price,
    String? providerUrl,
    VisitDurationDto? visitDuration,
    String? address,
    PlaceCoordinatesDto? coordinates,

    /// URL ký không được ghi ra JSON (TASK-142 FR-T142-1).
    @JsonKey(fromJson: _coverPhotoOrNull, includeToJson: false) CoverPhotoDto? coverPhoto,
  }) = _PlaceDto;
  factory PlaceDto.fromJson(Map<String, dynamic> json) => _$PlaceDtoFromJson(json);
}

/// `Photo` (`place-api.md` §3.7), chỉ field thẻ RD-57 dùng; giấy phép và ảnh gốc hiện ở RD-06.
@freezed
abstract class CoverPhotoDto with _$CoverPhotoDto {
  const factory CoverPhotoDto({
    required String url,
    required int width,
    required int height,
    required String author,
  }) = _CoverPhotoDto;
  factory CoverPhotoDto.fromJson(Map<String, dynamic> json) => _$CoverPhotoDtoFromJson(json);
}

/// Ảnh sai hình dạng chỉ mất ảnh đó, không làm hỏng cả lịch. Nhận `Object?`: khai `Map` thì mã sinh ép kiểu bên ngoài
/// hàm này và ném lỗi trước khi vào đây.
CoverPhotoDto? _coverPhotoOrNull(Object? json) {
  if (json is! Map<String, dynamic>) return null;
  try {
    return CoverPhotoDto.fromJson(json);
  } catch (_) {
    return null;
  }
}

/// `VisitDuration` (`place-api.md` §3.3): `minutes = null`, `status = unknown` là chưa biết thời lượng.
@freezed
abstract class VisitDurationDto with _$VisitDurationDto {
  const factory VisitDurationDto({int? minutes, required String status}) = _VisitDurationDto;
  factory VisitDurationDto.fromJson(Map<String, dynamic> json) => _$VisitDurationDtoFromJson(json);
}

@freezed
abstract class OpeningHoursDto with _$OpeningHoursDto {
  @JsonSerializable(explicitToJson: true)
  const factory OpeningHoursDto({
    required String status,
    List<OpeningDayDto>? weekly,
    @Default(<String>[]) List<String> closedDates,
  }) = _OpeningHoursDto;
  factory OpeningHoursDto.fromJson(Map<String, dynamic> json) => _$OpeningHoursDtoFromJson(json);
}

@freezed
abstract class OpeningDayDto with _$OpeningDayDto {
  @JsonSerializable(explicitToJson: true)
  const factory OpeningDayDto({
    required int dayOfWeek,
    required bool isClosed,
    @Default(<OpeningPeriodDto>[]) List<OpeningPeriodDto> periods,
  }) = _OpeningDayDto;
  factory OpeningDayDto.fromJson(Map<String, dynamic> json) => _$OpeningDayDtoFromJson(json);
}

@freezed
abstract class OpeningPeriodDto with _$OpeningPeriodDto {
  const factory OpeningPeriodDto({required String open, required String close}) = _OpeningPeriodDto;
  factory OpeningPeriodDto.fromJson(Map<String, dynamic> json) => _$OpeningPeriodDtoFromJson(json);
}

@freezed
abstract class PriceDto with _$PriceDto {
  const factory PriceDto({int? amountVnd, required String status}) = _PriceDto;
  factory PriceDto.fromJson(Map<String, dynamic> json) => _$PriceDtoFromJson(json);
}

@freezed
abstract class ActivityWarningDto with _$ActivityWarningDto {
  const factory ActivityWarningDto({
    required String type,
    String? relatedActivityId,
    String? suggestedStartTime,
  }) = _ActivityWarningDto;
  factory ActivityWarningDto.fromJson(Map<String, dynamic> json) => _$ActivityWarningDtoFromJson(json);
}

@freezed
abstract class LegDto with _$LegDto {
  const factory LegDto({
    required String id,
    String? fromActivityId,
    String? toActivityId,
    String? transportMode,
    String? scope,
    LegDurationDto? duration,
    LegDistanceDto? distance,
    LegCostDto? cost,
    LegSourceDto? source,
  }) = _LegDto;
  factory LegDto.fromJson(Map<String, dynamic> json) => _$LegDtoFromJson(json);
}

/// `Leg.duration` (§3.6): `minutes = null`, `status = unknown` là chưa biết thời gian.
@freezed
abstract class LegDurationDto with _$LegDurationDto {
  const factory LegDurationDto({int? minutes, required String status}) = _LegDurationDto;
  factory LegDurationDto.fromJson(Map<String, dynamic> json) => _$LegDurationDtoFromJson(json);
}

/// `Leg.cost` (§3.6), cho cả nhóm: `amountVnd = null`, `status = unknown` là chưa biết chi phí.
@freezed
abstract class LegCostDto with _$LegCostDto {
  const factory LegCostDto({int? amountVnd, required String status}) = _LegCostDto;
  factory LegCostDto.fromJson(Map<String, dynamic> json) => _$LegCostDtoFromJson(json);
}

/// `Leg.source` (§3.6): app chỉ dùng `isEstimate`.
@freezed
abstract class LegSourceDto with _$LegSourceDto {
  const factory LegSourceDto({@Default(false) bool isEstimate}) = _LegSourceDto;
  factory LegSourceDto.fromJson(Map<String, dynamic> json) => _$LegSourceDtoFromJson(json);
}

/// `Leg.distance` (§3.6): `meters = null`, `status = unknown` là chưa biết quãng đường.
@freezed
abstract class LegDistanceDto with _$LegDistanceDto {
  const factory LegDistanceDto({int? meters, required String status}) = _LegDistanceDto;
  factory LegDistanceDto.fromJson(Map<String, dynamic> json) => _$LegDistanceDtoFromJson(json);
}

/// Một dòng của §2.2 (`PlaceSearchResult` §3.4): đúng một trong `place`, `tour` khác `null`.
/// App chỉ dùng dòng là nơi; `tour` không đọc (dự phòng là nơi, §2.4 quy tắc 4).
@freezed
abstract class PlaceSearchResultDto with _$PlaceSearchResultDto {
  @JsonSerializable(explicitToJson: true)
  const factory PlaceSearchResultDto({required String kind, PlaceDto? place}) = _PlaceSearchResultDto;
  factory PlaceSearchResultDto.fromJson(Map<String, dynamic> json) => _$PlaceSearchResultDtoFromJson(json);
}
