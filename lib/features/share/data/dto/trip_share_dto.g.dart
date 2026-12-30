// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_share_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripShareDto _$TripShareDtoFromJson(Map<String, dynamic> json) =>
    _TripShareDto(
      tripId: json['tripId'] as String,
      sharedTripId: json['sharedTripId'] as String?,
      level: json['level'] as String,
      linkUrl: json['linkUrl'] as String?,
      showDates: json['showDates'] as bool,
      showCost: json['showCost'] as bool,
      caption: json['caption'] as String?,
      publishedAt: json['publishedAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$TripShareDtoToJson(_TripShareDto instance) =>
    <String, dynamic>{
      'tripId': instance.tripId,
      'sharedTripId': instance.sharedTripId,
      'level': instance.level,
      'linkUrl': instance.linkUrl,
      'showDates': instance.showDates,
      'showCost': instance.showCost,
      'caption': instance.caption,
      'publishedAt': instance.publishedAt,
      'updatedAt': instance.updatedAt,
    };

_MyTripShareDto _$MyTripShareDtoFromJson(Map<String, dynamic> json) =>
    _MyTripShareDto(
      tripId: json['tripId'] as String,
      sharedTripId: json['sharedTripId'] as String,
      level: json['level'] as String,
    );

Map<String, dynamic> _$MyTripShareDtoToJson(_MyTripShareDto instance) =>
    <String, dynamic>{
      'tripId': instance.tripId,
      'sharedTripId': instance.sharedTripId,
      'level': instance.level,
    };
