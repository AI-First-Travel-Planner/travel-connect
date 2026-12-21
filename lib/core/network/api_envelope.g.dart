// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_envelope.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApiErrorEnvelopeDto _$ApiErrorEnvelopeDtoFromJson(Map<String, dynamic> json) =>
    _ApiErrorEnvelopeDto(
      success: json['success'] as bool,
      error: ApiErrorDto.fromJson(json['error'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ApiErrorEnvelopeDtoToJson(
  _ApiErrorEnvelopeDto instance,
) => <String, dynamic>{'success': instance.success, 'error': instance.error};

_ApiErrorDto _$ApiErrorDtoFromJson(Map<String, dynamic> json) => _ApiErrorDto(
  code: json['code'] as String,
  messageVi: json['messageVi'] as String?,
  messageEn: json['messageEn'] as String?,
  details: json['details'] == null
      ? null
      : ErrorDetailsDto.fromJson(json['details'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ApiErrorDtoToJson(_ApiErrorDto instance) =>
    <String, dynamic>{
      'code': instance.code,
      'messageVi': instance.messageVi,
      'messageEn': instance.messageEn,
      'details': instance.details,
    };

_ErrorDetailsDto _$ErrorDetailsDtoFromJson(Map<String, dynamic> json) =>
    _ErrorDetailsDto(
      correlationId: json['correlationId'] as String?,
      reason: json['reason'] as String?,
      fieldErrors: (json['fieldErrors'] as List<dynamic>?)
          ?.map((e) => FieldErrorDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ErrorDetailsDtoToJson(_ErrorDetailsDto instance) =>
    <String, dynamic>{
      'correlationId': instance.correlationId,
      'reason': instance.reason,
      'fieldErrors': instance.fieldErrors,
    };

_FieldErrorDto _$FieldErrorDtoFromJson(Map<String, dynamic> json) =>
    _FieldErrorDto(
      field: json['field'] as String,
      code: json['code'] as String,
      messageVi: json['messageVi'] as String,
    );

Map<String, dynamic> _$FieldErrorDtoToJson(_FieldErrorDto instance) =>
    <String, dynamic>{
      'field': instance.field,
      'code': instance.code,
      'messageVi': instance.messageVi,
    };
