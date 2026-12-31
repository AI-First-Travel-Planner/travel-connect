// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'destination_order_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DestinationOrderDto _$DestinationOrderDtoFromJson(Map<String, dynamic> json) =>
    _DestinationOrderDto(
      status: json['status'] as String,
      suggestedOrder: (json['suggestedOrder'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      inputTotalTravelMinutes: (json['inputTotalTravelMinutes'] as num?)
          ?.toInt(),
      suggestedTotalTravelMinutes: (json['suggestedTotalTravelMinutes'] as num?)
          ?.toInt(),
      inputLegs: (json['inputLegs'] as List<dynamic>?)
          ?.map((e) => DestinationLegDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      suggestedLegs: (json['suggestedLegs'] as List<dynamic>?)
          ?.map((e) => DestinationLegDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DestinationOrderDtoToJson(
  _DestinationOrderDto instance,
) => <String, dynamic>{
  'status': instance.status,
  'suggestedOrder': instance.suggestedOrder,
  'inputTotalTravelMinutes': instance.inputTotalTravelMinutes,
  'suggestedTotalTravelMinutes': instance.suggestedTotalTravelMinutes,
  'inputLegs': instance.inputLegs,
  'suggestedLegs': instance.suggestedLegs,
};

_DestinationLegDto _$DestinationLegDtoFromJson(Map<String, dynamic> json) =>
    _DestinationLegDto(
      fromDestinationId: json['fromDestinationId'] as String?,
      toDestinationId: json['toDestinationId'] as String?,
      travelMinutes: (json['travelMinutes'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DestinationLegDtoToJson(_DestinationLegDto instance) =>
    <String, dynamic>{
      'fromDestinationId': instance.fromDestinationId,
      'toDestinationId': instance.toDestinationId,
      'travelMinutes': instance.travelMinutes,
    };
