// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkin_place_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CheckinPlaceDto _$CheckinPlaceDtoFromJson(Map<String, dynamic> json) =>
    _CheckinPlaceDto(
      placeId: json['placeId'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      destinationName: json['destinationName'] as String,
      destinationId: json['destinationId'] as String?,
      address: json['address'] as String?,
      distanceMeters: (json['distanceMeters'] as num?)?.toInt(),
      tripId: json['tripId'] as String?,
      coverPhoto: photoFromJson(json['coverPhoto']),
    );

Map<String, dynamic> _$CheckinPlaceDtoToJson(_CheckinPlaceDto instance) =>
    <String, dynamic>{
      'placeId': instance.placeId,
      'name': instance.name,
      'type': instance.type,
      'destinationName': instance.destinationName,
      'destinationId': instance.destinationId,
      'address': instance.address,
      'distanceMeters': instance.distanceMeters,
      'tripId': instance.tripId,
    };

_CheckinPlaceSuggestionsDto _$CheckinPlaceSuggestionsDtoFromJson(
  Map<String, dynamic> json,
) => _CheckinPlaceSuggestionsDto(
  todayPlaces: (json['todayPlaces'] as List<dynamic>)
      .map((e) => CheckinPlaceDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  nearbyPlaces: (json['nearbyPlaces'] as List<dynamic>)
      .map((e) => CheckinPlaceDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  searchResults: (json['searchResults'] as List<dynamic>)
      .map((e) => CheckinPlaceDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  suggestedTripId: json['suggestedTripId'] as String?,
);

Map<String, dynamic> _$CheckinPlaceSuggestionsDtoToJson(
  _CheckinPlaceSuggestionsDto instance,
) => <String, dynamic>{
  'todayPlaces': instance.todayPlaces,
  'nearbyPlaces': instance.nearbyPlaces,
  'searchResults': instance.searchResults,
  'suggestedTripId': instance.suggestedTripId,
};
