// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cost_estimate_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CostEstimateDto _$CostEstimateDtoFromJson(Map<String, dynamic> json) =>
    _CostEstimateDto(
      totalVnd: (json['totalVnd'] as num).toInt(),
      budgetVnd: (json['budgetVnd'] as num).toInt(),
      isOverBudget: json['isOverBudget'] as bool? ?? false,
      overBudgetVnd: (json['overBudgetVnd'] as num?)?.toInt() ?? 0,
      isIncomplete: json['isIncomplete'] as bool? ?? false,
      excludesIntercityTransport:
          json['excludesIntercityTransport'] as bool? ?? false,
      notIncluded:
          (json['notIncluded'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      travelerCountUsed: (json['travelerCountUsed'] as num).toInt(),
      isTravelerCountAssumed: json['isTravelerCountAssumed'] as bool? ?? false,
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => CostCategoryDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CostCategoryDto>[],
    );

Map<String, dynamic> _$CostEstimateDtoToJson(_CostEstimateDto instance) =>
    <String, dynamic>{
      'totalVnd': instance.totalVnd,
      'budgetVnd': instance.budgetVnd,
      'isOverBudget': instance.isOverBudget,
      'overBudgetVnd': instance.overBudgetVnd,
      'isIncomplete': instance.isIncomplete,
      'excludesIntercityTransport': instance.excludesIntercityTransport,
      'notIncluded': instance.notIncluded,
      'travelerCountUsed': instance.travelerCountUsed,
      'isTravelerCountAssumed': instance.isTravelerCountAssumed,
      'categories': instance.categories.map((e) => e.toJson()).toList(),
    };

_CostCategoryDto _$CostCategoryDtoFromJson(Map<String, dynamic> json) =>
    _CostCategoryDto(
      category: json['category'] as String?,
      amountVnd: (json['amountVnd'] as num?)?.toInt(),
      status: json['status'] as String?,
      basedOnTopChoice: json['basedOnTopChoice'] as bool? ?? false,
      sources:
          (json['sources'] as List<dynamic>?)
              ?.map((e) => CostSourceDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CostSourceDto>[],
    );

Map<String, dynamic> _$CostCategoryDtoToJson(_CostCategoryDto instance) =>
    <String, dynamic>{
      'category': instance.category,
      'amountVnd': instance.amountVnd,
      'status': instance.status,
      'basedOnTopChoice': instance.basedOnTopChoice,
      'sources': instance.sources.map((e) => e.toJson()).toList(),
    };

_CostSourceDto _$CostSourceDtoFromJson(Map<String, dynamic> json) =>
    _CostSourceDto(
      name: json['name'] as String,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$CostSourceDtoToJson(_CostSourceDto instance) =>
    <String, dynamic>{'name': instance.name, 'updatedAt': instance.updatedAt};
