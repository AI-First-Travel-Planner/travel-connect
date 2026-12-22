// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_input_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripInputDto _$TripInputDtoFromJson(Map<String, dynamic> json) =>
    _TripInputDto(
      destinationIds: (json['destinationIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      startDate: json['startDate'] as String,
      endDate: json['endDate'] as String,
      budgetVnd: (json['budgetVnd'] as num).toInt(),
      departureTime: json['departureTime'] as String?,
      returnTime: json['returnTime'] as String?,
      travelerCount: (json['travelerCount'] as num?)?.toInt(),
      interests: (json['interests'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      preferredTransport: json['preferredTransport'] as String?,
      intercityTransport: json['intercityTransport'] as String?,
    );

Map<String, dynamic> _$TripInputDtoToJson(_TripInputDto instance) =>
    <String, dynamic>{
      'destinationIds': instance.destinationIds,
      'startDate': instance.startDate,
      'endDate': instance.endDate,
      'budgetVnd': instance.budgetVnd,
      'departureTime': instance.departureTime,
      'returnTime': instance.returnTime,
      'travelerCount': instance.travelerCount,
      'interests': instance.interests,
      'preferredTransport': instance.preferredTransport,
      'intercityTransport': instance.intercityTransport,
    };

_TripCreatedDto _$TripCreatedDtoFromJson(Map<String, dynamic> json) =>
    _TripCreatedDto(
      id: json['id'] as String,
      version: (json['version'] as num).toInt(),
    );

Map<String, dynamic> _$TripCreatedDtoToJson(_TripCreatedDto instance) =>
    <String, dynamic>{'id': instance.id, 'version': instance.version};
