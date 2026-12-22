// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_job_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlanJobFailureDto _$PlanJobFailureDtoFromJson(Map<String, dynamic> json) =>
    _PlanJobFailureDto(
      code: json['code'] as String,
      messageVi: json['messageVi'] as String?,
      messageEn: json['messageEn'] as String?,
    );

Map<String, dynamic> _$PlanJobFailureDtoToJson(_PlanJobFailureDto instance) =>
    <String, dynamic>{
      'code': instance.code,
      'messageVi': instance.messageVi,
      'messageEn': instance.messageEn,
    };

_PlanJobDto _$PlanJobDtoFromJson(Map<String, dynamic> json) => _PlanJobDto(
  id: json['id'] as String,
  tripId: json['tripId'] as String,
  kind: json['kind'] as String,
  status: json['status'] as String,
  stage: json['stage'] as String?,
  optionCount: (json['optionCount'] as num?)?.toInt(),
  failure: json['failure'] == null
      ? null
      : PlanJobFailureDto.fromJson(json['failure'] as Map<String, dynamic>),
  cancelReason: json['cancelReason'] as String?,
);

Map<String, dynamic> _$PlanJobDtoToJson(_PlanJobDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tripId': instance.tripId,
      'kind': instance.kind,
      'status': instance.status,
      'stage': instance.stage,
      'optionCount': instance.optionCount,
      'failure': instance.failure,
      'cancelReason': instance.cancelReason,
    };
