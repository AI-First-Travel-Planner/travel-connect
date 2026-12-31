import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/shared/stay_choices/data/dto/stay_choices_dto.dart';
import '../../../../core/shared/trip_cost/data/dto/cost_estimate_dto.dart';

part 'plan_option_dto.freezed.dart';
part 'plan_option_dto.g.dart';

// DTO của `itinerary-api.md` v0.11 §3.2 → §3.4, §3.7, §3.8 và `place-api.md` §3.1, §3.4.
// Chỉ khai field RD-62, RD-63e, RD-64 dùng (TASK-022 §5.1, TASK-097 §5); field khác và field lạ bị bỏ qua (rule 04).
// Chi phí, quán ăn, chỗ ở dùng DTO chung với lịch đã lưu (TASK-095, TASK-096).
// `kind`, `type`, `category`, `pace` giữ chuỗi để giá trị lạ không làm hỏng cả phương án; `pace` từ v0.14 (TASK-156).

@freezed
abstract class PlanViolationDto with _$PlanViolationDto {
  const factory PlanViolationDto({required String activityId, required String type}) = _PlanViolationDto;
  factory PlanViolationDto.fromJson(Map<String, dynamic> json) => _$PlanViolationDtoFromJson(json);
}

@freezed
abstract class PlacePriceDto with _$PlacePriceDto {
  const factory PlacePriceDto({int? amountVnd, String? status}) = _PlacePriceDto;
  factory PlacePriceDto.fromJson(Map<String, dynamic> json) => _$PlacePriceDtoFromJson(json);
}

@freezed
abstract class PlanPlaceDto with _$PlanPlaceDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory PlanPlaceDto({
    required String id,
    required String type,
    required String name,
    PlacePriceDto? price,
    String? address,
    PlaceCoordinatesDto? coordinates,

    /// `place-api.md` §3.1 (v0.7): khác `catalog` là nơi tự thêm.
    String? origin,
  }) = _PlanPlaceDto;
  factory PlanPlaceDto.fromJson(Map<String, dynamic> json) => _$PlanPlaceDtoFromJson(json);
}

@freezed
abstract class PlanActivityDto with _$PlanActivityDto {
  const factory PlanActivityDto({
    required String id,
    required String startTime,
    required String endTime,
    required PlanPlaceDto place,
    @Default(false) bool isPinned,
  }) = _PlanActivityDto;
  factory PlanActivityDto.fromJson(Map<String, dynamic> json) => _$PlanActivityDtoFromJson(json);
}

@freezed
abstract class PlanDayDto with _$PlanDayDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory PlanDayDto({
    required String date,
    required int dayIndex,
    String? destinationId,
    @Default(<PlanActivityDto>[]) List<PlanActivityDto> activities,
    List<StayChoiceDto>? diningOptions,
  }) = _PlanDayDto;
  factory PlanDayDto.fromJson(Map<String, dynamic> json) => _$PlanDayDtoFromJson(json);
}

@freezed
abstract class PlanOptionDto with _$PlanOptionDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory PlanOptionDto({
    required String id,
    required String jobId,
    required int rank,
    required String kind,
    // ignore: invalid_annotation_target
    @JsonKey(fromJson: _stringOrNull) String? pace,
    @Default(<PlanViolationDto>[]) List<PlanViolationDto> violations,
    required int calendarDays,
    @Default(<PlanDayDto>[]) List<PlanDayDto> days,
    List<LodgingOptionsDto>? lodgingOptions,
    required CostEstimateDto costEstimate,
  }) = _PlanOptionDto;
  factory PlanOptionDto.fromJson(Map<String, dynamic> json) => _$PlanOptionDtoFromJson(json);
}

/// `pace` không phải chuỗi (số, object) coi như `null`, không làm hỏng cả phương án (TASK-156 §7).
String? _stringOrNull(Object? value) => value is String ? value : null;
