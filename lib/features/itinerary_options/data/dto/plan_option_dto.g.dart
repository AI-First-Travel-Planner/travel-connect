// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_option_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlanViolationDto _$PlanViolationDtoFromJson(Map<String, dynamic> json) =>
    _PlanViolationDto(
      activityId: json['activityId'] as String,
      type: json['type'] as String,
    );

Map<String, dynamic> _$PlanViolationDtoToJson(_PlanViolationDto instance) =>
    <String, dynamic>{'activityId': instance.activityId, 'type': instance.type};

_PlacePriceDto _$PlacePriceDtoFromJson(Map<String, dynamic> json) =>
    _PlacePriceDto(
      amountVnd: (json['amountVnd'] as num?)?.toInt(),
      status: json['status'] as String?,
    );

Map<String, dynamic> _$PlacePriceDtoToJson(_PlacePriceDto instance) =>
    <String, dynamic>{
      'amountVnd': instance.amountVnd,
      'status': instance.status,
    };

_PlanPlaceDto _$PlanPlaceDtoFromJson(Map<String, dynamic> json) =>
    _PlanPlaceDto(
      id: json['id'] as String,
      type: json['type'] as String,
      name: json['name'] as String,
      price: json['price'] == null
          ? null
          : PlacePriceDto.fromJson(json['price'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PlanPlaceDtoToJson(_PlanPlaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'name': instance.name,
      'price': instance.price,
    };

_PlanActivityDto _$PlanActivityDtoFromJson(Map<String, dynamic> json) =>
    _PlanActivityDto(
      id: json['id'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      place: PlanPlaceDto.fromJson(json['place'] as Map<String, dynamic>),
      isPinned: json['isPinned'] as bool? ?? false,
    );

Map<String, dynamic> _$PlanActivityDtoToJson(_PlanActivityDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'place': instance.place,
      'isPinned': instance.isPinned,
    };

_PlanDayDto _$PlanDayDtoFromJson(Map<String, dynamic> json) => _PlanDayDto(
  date: json['date'] as String,
  dayIndex: (json['dayIndex'] as num).toInt(),
  activities:
      (json['activities'] as List<dynamic>?)
          ?.map((e) => PlanActivityDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PlanActivityDto>[],
);

Map<String, dynamic> _$PlanDayDtoToJson(_PlanDayDto instance) =>
    <String, dynamic>{
      'date': instance.date,
      'dayIndex': instance.dayIndex,
      'activities': instance.activities,
    };

_CostEstimateDto _$CostEstimateDtoFromJson(Map<String, dynamic> json) =>
    _CostEstimateDto(
      totalVnd: (json['totalVnd'] as num).toInt(),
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
    );

Map<String, dynamic> _$CostEstimateDtoToJson(_CostEstimateDto instance) =>
    <String, dynamic>{
      'totalVnd': instance.totalVnd,
      'isOverBudget': instance.isOverBudget,
      'overBudgetVnd': instance.overBudgetVnd,
      'isIncomplete': instance.isIncomplete,
      'excludesIntercityTransport': instance.excludesIntercityTransport,
      'notIncluded': instance.notIncluded,
      'travelerCountUsed': instance.travelerCountUsed,
      'isTravelerCountAssumed': instance.isTravelerCountAssumed,
    };

_PlanOptionDto _$PlanOptionDtoFromJson(Map<String, dynamic> json) =>
    _PlanOptionDto(
      id: json['id'] as String,
      jobId: json['jobId'] as String,
      rank: (json['rank'] as num).toInt(),
      kind: json['kind'] as String,
      violations:
          (json['violations'] as List<dynamic>?)
              ?.map((e) => PlanViolationDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PlanViolationDto>[],
      calendarDays: (json['calendarDays'] as num).toInt(),
      days:
          (json['days'] as List<dynamic>?)
              ?.map((e) => PlanDayDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PlanDayDto>[],
      costEstimate: CostEstimateDto.fromJson(
        json['costEstimate'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$PlanOptionDtoToJson(_PlanOptionDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'jobId': instance.jobId,
      'rank': instance.rank,
      'kind': instance.kind,
      'violations': instance.violations,
      'calendarDays': instance.calendarDays,
      'days': instance.days,
      'costEstimate': instance.costEstimate,
    };
