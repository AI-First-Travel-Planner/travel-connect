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
    );

Map<String, dynamic> _$DestinationOrderDtoToJson(
  _DestinationOrderDto instance,
) => <String, dynamic>{
  'status': instance.status,
  'suggestedOrder': instance.suggestedOrder,
  'inputTotalTravelMinutes': instance.inputTotalTravelMinutes,
  'suggestedTotalTravelMinutes': instance.suggestedTotalTravelMinutes,
};
