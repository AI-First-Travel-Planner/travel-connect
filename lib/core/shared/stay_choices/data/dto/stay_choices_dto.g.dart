// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stay_choices_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LodgingOptionsDto _$LodgingOptionsDtoFromJson(Map<String, dynamic> json) =>
    _LodgingOptionsDto(
      destinationId: json['destinationId'] as String?,
      choices: (json['choices'] as List<dynamic>?)
          ?.map((e) => StayChoiceDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$LodgingOptionsDtoToJson(_LodgingOptionsDto instance) =>
    <String, dynamic>{
      'destinationId': instance.destinationId,
      'choices': instance.choices?.map((e) => e.toJson()).toList(),
    };

_StayChoiceDto _$StayChoiceDtoFromJson(Map<String, dynamic> json) =>
    _StayChoiceDto(
      rank: (json['rank'] as num?)?.toInt(),
      meal: json['meal'] as String?,
      isSelected: json['isSelected'] as bool?,
      isUsedForCost: json['isUsedForCost'] as bool?,
      place: json['place'] == null
          ? null
          : StayPlaceDto.fromJson(json['place'] as Map<String, dynamic>),
      distance: json['distance'] == null
          ? null
          : StayDistanceDto.fromJson(json['distance'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$StayChoiceDtoToJson(_StayChoiceDto instance) =>
    <String, dynamic>{
      'rank': instance.rank,
      'meal': instance.meal,
      'isSelected': instance.isSelected,
      'isUsedForCost': instance.isUsedForCost,
      'place': instance.place?.toJson(),
      'distance': instance.distance?.toJson(),
    };

_StayPlaceDto _$StayPlaceDtoFromJson(Map<String, dynamic> json) =>
    _StayPlaceDto(
      id: json['id'] as String?,
      name: json['name'] as String?,
      price: json['price'] == null
          ? null
          : StayPriceDto.fromJson(json['price'] as Map<String, dynamic>),
      rating: (json['rating'] as num?)?.toDouble(),
      ratingCount: (json['ratingCount'] as num?)?.toInt(),
      address: json['address'] as String?,
      coordinates: json['coordinates'] == null
          ? null
          : PlaceCoordinatesDto.fromJson(
              json['coordinates'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$StayPlaceDtoToJson(_StayPlaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'price': instance.price?.toJson(),
      'rating': instance.rating,
      'ratingCount': instance.ratingCount,
      'address': instance.address,
      'coordinates': instance.coordinates?.toJson(),
    };

_PlaceCoordinatesDto _$PlaceCoordinatesDtoFromJson(Map<String, dynamic> json) =>
    _PlaceCoordinatesDto(
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PlaceCoordinatesDtoToJson(
  _PlaceCoordinatesDto instance,
) => <String, dynamic>{'lat': instance.lat, 'lng': instance.lng};

_StayPriceDto _$StayPriceDtoFromJson(Map<String, dynamic> json) =>
    _StayPriceDto(
      amountVnd: (json['amountVnd'] as num?)?.toInt(),
      status: json['status'] as String?,
      unit: json['unit'] as String?,
    );

Map<String, dynamic> _$StayPriceDtoToJson(_StayPriceDto instance) =>
    <String, dynamic>{
      'amountVnd': instance.amountVnd,
      'status': instance.status,
      'unit': instance.unit,
    };

_StayDistanceDto _$StayDistanceDtoFromJson(Map<String, dynamic> json) =>
    _StayDistanceDto(
      meters: (json['meters'] as num?)?.toInt(),
      status: json['status'] as String?,
    );

Map<String, dynamic> _$StayDistanceDtoToJson(_StayDistanceDto instance) =>
    <String, dynamic>{'meters': instance.meters, 'status': instance.status};
