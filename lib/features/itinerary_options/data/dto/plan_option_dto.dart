import 'package:freezed_annotation/freezed_annotation.dart';

part 'plan_option_dto.freezed.dart';
part 'plan_option_dto.g.dart';

// DTO của `itinerary-api.md` v0.11 §3.2 → §3.4, §3.8 và `place-api.md` §3.1, §3.4.
// Chỉ khai field RD-62 dùng (TASK-022 §5.1); field khác của contract và field lạ bị bỏ qua (rule 04).
// `kind`, `type`, `category` giữ chuỗi để giá trị lạ không làm hỏng cả phương án.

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
  const factory PlanPlaceDto({required String id, required String type, required String name, PlacePriceDto? price}) =
      _PlanPlaceDto;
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
  const factory PlanDayDto({
    required String date,
    required int dayIndex,
    @Default(<PlanActivityDto>[]) List<PlanActivityDto> activities,
  }) = _PlanDayDto;
  factory PlanDayDto.fromJson(Map<String, dynamic> json) => _$PlanDayDtoFromJson(json);
}

@freezed
abstract class CostEstimateDto with _$CostEstimateDto {
  const factory CostEstimateDto({
    required int totalVnd,
    @Default(false) bool isOverBudget,
    @Default(0) int overBudgetVnd,
    @Default(false) bool isIncomplete,
    @Default(false) bool excludesIntercityTransport,
    @Default(<String>[]) List<String> notIncluded,
    required int travelerCountUsed,
    @Default(false) bool isTravelerCountAssumed,
  }) = _CostEstimateDto;
  factory CostEstimateDto.fromJson(Map<String, dynamic> json) => _$CostEstimateDtoFromJson(json);
}

@freezed
abstract class PlanOptionDto with _$PlanOptionDto {
  const factory PlanOptionDto({
    required String id,
    required String jobId,
    required int rank,
    required String kind,
    @Default(<PlanViolationDto>[]) List<PlanViolationDto> violations,
    required int calendarDays,
    @Default(<PlanDayDto>[]) List<PlanDayDto> days,
    required CostEstimateDto costEstimate,
  }) = _PlanOptionDto;
  factory PlanOptionDto.fromJson(Map<String, dynamic> json) => _$PlanOptionDtoFromJson(json);
}
