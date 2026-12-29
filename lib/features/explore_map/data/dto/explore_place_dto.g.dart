// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'explore_place_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExplorePlaceDto _$ExplorePlaceDtoFromJson(Map<String, dynamic> json) =>
    _ExplorePlaceDto(
      id: json['id'] as String,
      type: json['type'] as String,
      name: json['name'] as String,
      address: json['address'] as String?,
      category: json['category'] as String?,
      diningCategory: json['diningCategory'] as String?,
      coordinates: json['coordinates'] == null
          ? null
          : ExploreCoordinatesDto.fromJson(
              json['coordinates'] as Map<String, dynamic>,
            ),
      rating: (json['rating'] as num?)?.toDouble(),
      ratingCount: (json['ratingCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ExplorePlaceDtoToJson(_ExplorePlaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'name': instance.name,
      'address': instance.address,
      'category': instance.category,
      'diningCategory': instance.diningCategory,
      'coordinates': instance.coordinates,
      'rating': instance.rating,
      'ratingCount': instance.ratingCount,
    };

_ExploreCoordinatesDto _$ExploreCoordinatesDtoFromJson(
  Map<String, dynamic> json,
) => _ExploreCoordinatesDto(
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
);

Map<String, dynamic> _$ExploreCoordinatesDtoToJson(
  _ExploreCoordinatesDto instance,
) => <String, dynamic>{'lat': instance.lat, 'lng': instance.lng};
