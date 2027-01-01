// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_memory_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripMemoryDto _$TripMemoryDtoFromJson(Map<String, dynamic> json) =>
    _TripMemoryDto(
      id: json['id'] as String,
      source: json['source'] as String,
      visitedOn: DateTime.parse(json['visitedOn'] as String),
      createdBy: ProfileSummaryDto.fromJson(
        json['createdBy'] as Map<String, dynamic>,
      ),
      photo: json['photo'] == null
          ? null
          : MediaRefDto.fromJson(json['photo'] as Map<String, dynamic>),
      checkInId: json['checkInId'] as String?,
      placeName: json['placeName'] as String?,
    );

Map<String, dynamic> _$TripMemoryDtoToJson(_TripMemoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'source': instance.source,
      'visitedOn': instance.visitedOn.toIso8601String(),
      'createdBy': instance.createdBy,
      'photo': instance.photo,
      'checkInId': instance.checkInId,
      'placeName': instance.placeName,
    };
