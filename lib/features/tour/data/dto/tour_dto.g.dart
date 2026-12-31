// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tour_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TourSummaryDto _$TourSummaryDtoFromJson(Map<String, dynamic> json) =>
    _TourSummaryDto(
      id: json['id'] as String,
      destinationId: json['destinationId'] as String,
      name: json['name'] as String,
      providerName: json['providerName'] as String?,
      coverImage: photoFromJson(json['coverImage']),
      price: TourPriceDto.fromJson(json['price'] as Map<String, dynamic>),
      duration: TourDurationDto.fromJson(
        json['duration'] as Map<String, dynamic>,
      ),
      isSample: json['isSample'] as bool,
    );

Map<String, dynamic> _$TourSummaryDtoToJson(_TourSummaryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'destinationId': instance.destinationId,
      'name': instance.name,
      'providerName': instance.providerName,
      'price': instance.price,
      'duration': instance.duration,
      'isSample': instance.isSample,
    };

_TourDto _$TourDtoFromJson(Map<String, dynamic> json) => _TourDto(
  id: json['id'] as String,
  destinationId: json['destinationId'] as String,
  name: json['name'] as String,
  providerName: json['providerName'] as String?,
  providerUrl: json['providerUrl'] as String?,
  images: _photosFromJson(json['images']),
  price: TourPriceDto.fromJson(json['price'] as Map<String, dynamic>),
  duration: TourDurationDto.fromJson(json['duration'] as Map<String, dynamic>),
  includes: (json['includes'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  excludes: (json['excludes'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  isSample: json['isSample'] as bool,
);

Map<String, dynamic> _$TourDtoToJson(_TourDto instance) => <String, dynamic>{
  'id': instance.id,
  'destinationId': instance.destinationId,
  'name': instance.name,
  'providerName': instance.providerName,
  'providerUrl': instance.providerUrl,
  'price': instance.price,
  'duration': instance.duration,
  'includes': instance.includes,
  'excludes': instance.excludes,
  'isSample': instance.isSample,
};

_TourPriceDto _$TourPriceDtoFromJson(Map<String, dynamic> json) =>
    _TourPriceDto(
      amountVnd: (json['amountVnd'] as num?)?.toInt(),
      status: json['status'] as String,
    );

Map<String, dynamic> _$TourPriceDtoToJson(_TourPriceDto instance) =>
    <String, dynamic>{
      'amountVnd': instance.amountVnd,
      'status': instance.status,
    };

_TourDurationDto _$TourDurationDtoFromJson(Map<String, dynamic> json) =>
    _TourDurationDto(
      minutes: (json['minutes'] as num?)?.toInt(),
      status: json['status'] as String,
    );

Map<String, dynamic> _$TourDurationDtoToJson(_TourDurationDto instance) =>
    <String, dynamic>{'minutes': instance.minutes, 'status': instance.status};
