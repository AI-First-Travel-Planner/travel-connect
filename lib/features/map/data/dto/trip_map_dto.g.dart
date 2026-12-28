// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_map_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItineraryMapDto _$ItineraryMapDtoFromJson(Map<String, dynamic> json) =>
    _ItineraryMapDto(
      itineraryVersion: (json['itineraryVersion'] as num).toInt(),
      polylineEncoding: json['polylineEncoding'] as String?,
      days:
          (json['days'] as List<dynamic>?)
              ?.map((e) => MapDayDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MapDayDto>[],
    );

Map<String, dynamic> _$ItineraryMapDtoToJson(_ItineraryMapDto instance) =>
    <String, dynamic>{
      'itineraryVersion': instance.itineraryVersion,
      'polylineEncoding': instance.polylineEncoding,
      'days': instance.days.map((e) => e.toJson()).toList(),
    };

_MapDayDto _$MapDayDtoFromJson(Map<String, dynamic> json) => _MapDayDto(
  date: json['date'] as String,
  points:
      (json['points'] as List<dynamic>?)
          ?.map((e) => MapPointDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <MapPointDto>[],
  unlocatable:
      (json['unlocatable'] as List<dynamic>?)
          ?.map((e) => MapUnlocatableDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <MapUnlocatableDto>[],
  segments:
      (json['segments'] as List<dynamic>?)
          ?.map((e) => MapSegmentDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <MapSegmentDto>[],
);

Map<String, dynamic> _$MapDayDtoToJson(_MapDayDto instance) =>
    <String, dynamic>{
      'date': instance.date,
      'points': instance.points.map((e) => e.toJson()).toList(),
      'unlocatable': instance.unlocatable.map((e) => e.toJson()).toList(),
      'segments': instance.segments.map((e) => e.toJson()).toList(),
    };

_MapPointDto _$MapPointDtoFromJson(Map<String, dynamic> json) => _MapPointDto(
  order: (json['order'] as num).toInt(),
  activityId: json['activityId'] as String,
  placeId: json['placeId'] as String?,
  name: json['name'] as String,
  type: json['type'] as String?,
  coordinates: json['coordinates'] == null
      ? null
      : MapCoordinatesDto.fromJson(json['coordinates'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MapPointDtoToJson(_MapPointDto instance) =>
    <String, dynamic>{
      'order': instance.order,
      'activityId': instance.activityId,
      'placeId': instance.placeId,
      'name': instance.name,
      'type': instance.type,
      'coordinates': instance.coordinates?.toJson(),
    };

_MapCoordinatesDto _$MapCoordinatesDtoFromJson(Map<String, dynamic> json) =>
    _MapCoordinatesDto(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );

Map<String, dynamic> _$MapCoordinatesDtoToJson(_MapCoordinatesDto instance) =>
    <String, dynamic>{'lat': instance.lat, 'lng': instance.lng};

_MapUnlocatableDto _$MapUnlocatableDtoFromJson(Map<String, dynamic> json) =>
    _MapUnlocatableDto(
      order: (json['order'] as num).toInt(),
      activityId: json['activityId'] as String,
      placeId: json['placeId'] as String?,
      name: json['name'] as String,
      type: json['type'] as String?,
    );

Map<String, dynamic> _$MapUnlocatableDtoToJson(_MapUnlocatableDto instance) =>
    <String, dynamic>{
      'order': instance.order,
      'activityId': instance.activityId,
      'placeId': instance.placeId,
      'name': instance.name,
      'type': instance.type,
    };

_MapSegmentDto _$MapSegmentDtoFromJson(Map<String, dynamic> json) =>
    _MapSegmentDto(
      legId: json['legId'] as String?,
      fromActivityId: json['fromActivityId'] as String?,
      toActivityId: json['toActivityId'] as String?,
      status: json['status'] as String?,
      encodedPolyline: json['encodedPolyline'] as String?,
    );

Map<String, dynamic> _$MapSegmentDtoToJson(_MapSegmentDto instance) =>
    <String, dynamic>{
      'legId': instance.legId,
      'fromActivityId': instance.fromActivityId,
      'toActivityId': instance.toActivityId,
      'status': instance.status,
      'encodedPolyline': instance.encodedPolyline,
    };

_MapItineraryDto _$MapItineraryDtoFromJson(Map<String, dynamic> json) =>
    _MapItineraryDto(
      version: (json['version'] as num).toInt(),
      days:
          (json['days'] as List<dynamic>?)
              ?.map(
                (e) => MapItineraryDayDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <MapItineraryDayDto>[],
    );

Map<String, dynamic> _$MapItineraryDtoToJson(_MapItineraryDto instance) =>
    <String, dynamic>{
      'version': instance.version,
      'days': instance.days.map((e) => e.toJson()).toList(),
    };

_MapItineraryDayDto _$MapItineraryDayDtoFromJson(Map<String, dynamic> json) =>
    _MapItineraryDayDto(
      date: json['date'] as String,
      dayIndex: (json['dayIndex'] as num?)?.toInt(),
      activities:
          (json['activities'] as List<dynamic>?)
              ?.map((e) => MapActivityDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MapActivityDto>[],
      legs:
          (json['legs'] as List<dynamic>?)
              ?.map((e) => MapLegDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MapLegDto>[],
    );

Map<String, dynamic> _$MapItineraryDayDtoToJson(_MapItineraryDayDto instance) =>
    <String, dynamic>{
      'date': instance.date,
      'dayIndex': instance.dayIndex,
      'activities': instance.activities.map((e) => e.toJson()).toList(),
      'legs': instance.legs.map((e) => e.toJson()).toList(),
    };

_MapActivityDto _$MapActivityDtoFromJson(Map<String, dynamic> json) =>
    _MapActivityDto(
      id: json['id'] as String,
      startTime: json['startTime'] as String?,
      place: json['place'] == null
          ? null
          : MapPlaceDto.fromJson(json['place'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MapActivityDtoToJson(_MapActivityDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'startTime': instance.startTime,
      'place': instance.place?.toJson(),
    };

_MapPlaceDto _$MapPlaceDtoFromJson(Map<String, dynamic> json) => _MapPlaceDto(
  address: json['address'] as String?,
  rating: (json['rating'] as num?)?.toDouble(),
  ratingCount: (json['ratingCount'] as num?)?.toInt(),
);

Map<String, dynamic> _$MapPlaceDtoToJson(_MapPlaceDto instance) =>
    <String, dynamic>{
      'address': instance.address,
      'rating': instance.rating,
      'ratingCount': instance.ratingCount,
    };

_MapLegDto _$MapLegDtoFromJson(Map<String, dynamic> json) => _MapLegDto(
  id: json['id'] as String,
  fromActivityId: json['fromActivityId'] as String?,
  toActivityId: json['toActivityId'] as String?,
  transportMode: json['transportMode'] as String?,
  duration: json['duration'] == null
      ? null
      : MapLegDurationDto.fromJson(json['duration'] as Map<String, dynamic>),
  distance: json['distance'] == null
      ? null
      : MapLegDistanceDto.fromJson(json['distance'] as Map<String, dynamic>),
  source: json['source'] == null
      ? null
      : MapLegSourceDto.fromJson(json['source'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MapLegDtoToJson(_MapLegDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fromActivityId': instance.fromActivityId,
      'toActivityId': instance.toActivityId,
      'transportMode': instance.transportMode,
      'duration': instance.duration?.toJson(),
      'distance': instance.distance?.toJson(),
      'source': instance.source?.toJson(),
    };

_MapLegDurationDto _$MapLegDurationDtoFromJson(Map<String, dynamic> json) =>
    _MapLegDurationDto(minutes: (json['minutes'] as num?)?.toInt());

Map<String, dynamic> _$MapLegDurationDtoToJson(_MapLegDurationDto instance) =>
    <String, dynamic>{'minutes': instance.minutes};

_MapLegDistanceDto _$MapLegDistanceDtoFromJson(Map<String, dynamic> json) =>
    _MapLegDistanceDto(meters: (json['meters'] as num?)?.toInt());

Map<String, dynamic> _$MapLegDistanceDtoToJson(_MapLegDistanceDto instance) =>
    <String, dynamic>{'meters': instance.meters};

_MapLegSourceDto _$MapLegSourceDtoFromJson(Map<String, dynamic> json) =>
    _MapLegSourceDto(
      name: json['name'] as String?,
      isEstimate: json['isEstimate'] as bool?,
    );

Map<String, dynamic> _$MapLegSourceDtoToJson(_MapLegSourceDto instance) =>
    <String, dynamic>{'name': instance.name, 'isEstimate': instance.isEstimate};
