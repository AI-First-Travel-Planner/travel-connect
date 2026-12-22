// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'travel_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TravelProfileDto _$TravelProfileDtoFromJson(Map<String, dynamic> json) =>
    _TravelProfileDto(
      age: (json['age'] as num?)?.toInt(),
      interests: (json['interests'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      travelStyle: json['travelStyle'] as String?,
      usualBudgetVnd: (json['usualBudgetVnd'] as num?)?.toInt(),
      preferredTransport: json['preferredTransport'] as String?,
    );

Map<String, dynamic> _$TravelProfileDtoToJson(_TravelProfileDto instance) =>
    <String, dynamic>{
      'age': instance.age,
      'interests': instance.interests,
      'travelStyle': instance.travelStyle,
      'usualBudgetVnd': instance.usualBudgetVnd,
      'preferredTransport': instance.preferredTransport,
    };
