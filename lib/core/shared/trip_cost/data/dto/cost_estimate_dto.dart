import 'package:freezed_annotation/freezed_annotation.dart';

part 'cost_estimate_dto.freezed.dart';
part 'cost_estimate_dto.g.dart';

// `CostEstimate` của `itinerary-api.md` §3.8, dùng chung cho lịch đã lưu và phương án.
// Enum giữ dạng chuỗi để mapper xử lý giá trị lạ thay vì lỗi. `isEstimate`, `calculatedAt` không đọc.

@freezed
abstract class CostEstimateDto with _$CostEstimateDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory CostEstimateDto({
    required int totalVnd,
    required int budgetVnd,
    @Default(false) bool isOverBudget,
    @Default(0) int overBudgetVnd,
    @Default(false) bool isIncomplete,
    @Default(false) bool excludesIntercityTransport,
    @Default(<String>[]) List<String> notIncluded,
    required int travelerCountUsed,
    @Default(false) bool isTravelerCountAssumed,
    @Default(<CostCategoryDto>[]) List<CostCategoryDto> categories,
  }) = _CostEstimateDto;
  factory CostEstimateDto.fromJson(Map<String, dynamic> json) => _$CostEstimateDtoFromJson(json);
}

@freezed
abstract class CostCategoryDto with _$CostCategoryDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory CostCategoryDto({
    String? category,
    int? amountVnd,
    String? status,
    @Default(false) bool basedOnTopChoice,
    @Default(<CostSourceDto>[]) List<CostSourceDto> sources,
  }) = _CostCategoryDto;
  factory CostCategoryDto.fromJson(Map<String, dynamic> json) => _$CostCategoryDtoFromJson(json);
}

@freezed
abstract class CostSourceDto with _$CostSourceDto {
  const factory CostSourceDto({required String name, String? updatedAt}) = _CostSourceDto;
  factory CostSourceDto.fromJson(Map<String, dynamic> json) => _$CostSourceDtoFromJson(json);
}
