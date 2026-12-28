// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SavedPlaceDto _$SavedPlaceDtoFromJson(Map<String, dynamic> json) =>
    _SavedPlaceDto(
      id: json['id'] as String,
      type: json['type'] as String,
      name: json['name'] as String,
      address: json['address'] as String?,
      category: json['category'] as String?,
      diningCategory: json['diningCategory'] as String?,
    );

Map<String, dynamic> _$SavedPlaceDtoToJson(_SavedPlaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'name': instance.name,
      'address': instance.address,
      'category': instance.category,
      'diningCategory': instance.diningCategory,
    };

_SavedItemDto _$SavedItemDtoFromJson(Map<String, dynamic> json) =>
    _SavedItemDto(
      kind: json['kind'] as String,
      savedAt: DateTime.parse(json['savedAt'] as String),
      note: json['note'] as String?,
      place: json['place'] == null
          ? null
          : SavedPlaceDto.fromJson(json['place'] as Map<String, dynamic>),
      sharedTrip: json['sharedTrip'] == null
          ? null
          : SharedTripSummaryDto.fromJson(
              json['sharedTrip'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$SavedItemDtoToJson(_SavedItemDto instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'savedAt': instance.savedAt.toIso8601String(),
      'note': instance.note,
      'place': instance.place,
      'sharedTrip': instance.sharedTrip,
    };
