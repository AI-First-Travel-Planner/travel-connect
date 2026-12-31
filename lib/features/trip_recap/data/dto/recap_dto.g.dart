// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recap_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecapMapDto _$RecapMapDtoFromJson(Map<String, dynamic> json) => _RecapMapDto(
  itineraryVersion: (json['itineraryVersion'] as num).toInt(),
  polylineEncoding: json['polylineEncoding'] as String?,
  days:
      (json['days'] as List<dynamic>?)
          ?.map((e) => RecapMapDayDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <RecapMapDayDto>[],
);

Map<String, dynamic> _$RecapMapDtoToJson(_RecapMapDto instance) =>
    <String, dynamic>{
      'itineraryVersion': instance.itineraryVersion,
      'polylineEncoding': instance.polylineEncoding,
      'days': instance.days,
    };

_RecapMapDayDto _$RecapMapDayDtoFromJson(Map<String, dynamic> json) =>
    _RecapMapDayDto(
      date: json['date'] as String,
      points:
          (json['points'] as List<dynamic>?)
              ?.map((e) => RecapPointDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RecapPointDto>[],
      segments:
          (json['segments'] as List<dynamic>?)
              ?.map((e) => RecapSegmentDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RecapSegmentDto>[],
    );

Map<String, dynamic> _$RecapMapDayDtoToJson(_RecapMapDayDto instance) =>
    <String, dynamic>{
      'date': instance.date,
      'points': instance.points,
      'segments': instance.segments,
    };

_RecapPointDto _$RecapPointDtoFromJson(Map<String, dynamic> json) =>
    _RecapPointDto(
      order: (json['order'] as num).toInt(),
      activityId: json['activityId'] as String,
      name: json['name'] as String,
      coordinates: json['coordinates'] == null
          ? null
          : RecapCoordinatesDto.fromJson(
              json['coordinates'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$RecapPointDtoToJson(_RecapPointDto instance) =>
    <String, dynamic>{
      'order': instance.order,
      'activityId': instance.activityId,
      'name': instance.name,
      'coordinates': instance.coordinates,
    };

_RecapCoordinatesDto _$RecapCoordinatesDtoFromJson(Map<String, dynamic> json) =>
    _RecapCoordinatesDto(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );

Map<String, dynamic> _$RecapCoordinatesDtoToJson(
  _RecapCoordinatesDto instance,
) => <String, dynamic>{'lat': instance.lat, 'lng': instance.lng};

_RecapSegmentDto _$RecapSegmentDtoFromJson(Map<String, dynamic> json) =>
    _RecapSegmentDto(
      fromActivityId: json['fromActivityId'] as String?,
      toActivityId: json['toActivityId'] as String?,
      status: json['status'] as String?,
      encodedPolyline: json['encodedPolyline'] as String?,
    );

Map<String, dynamic> _$RecapSegmentDtoToJson(_RecapSegmentDto instance) =>
    <String, dynamic>{
      'fromActivityId': instance.fromActivityId,
      'toActivityId': instance.toActivityId,
      'status': instance.status,
      'encodedPolyline': instance.encodedPolyline,
    };

_RecapItineraryDto _$RecapItineraryDtoFromJson(Map<String, dynamic> json) =>
    _RecapItineraryDto(
      version: (json['version'] as num).toInt(),
      days:
          (json['days'] as List<dynamic>?)
              ?.map(
                (e) => RecapItineraryDayDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <RecapItineraryDayDto>[],
    );

Map<String, dynamic> _$RecapItineraryDtoToJson(_RecapItineraryDto instance) =>
    <String, dynamic>{'version': instance.version, 'days': instance.days};

_RecapItineraryDayDto _$RecapItineraryDayDtoFromJson(
  Map<String, dynamic> json,
) => _RecapItineraryDayDto(
  date: json['date'] as String,
  dayIndex: (json['dayIndex'] as num?)?.toInt(),
  destinationId: json['destinationId'] as String?,
  activities:
      (json['activities'] as List<dynamic>?)
          ?.map((e) => RecapActivityDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <RecapActivityDto>[],
  legs:
      (json['legs'] as List<dynamic>?)
          ?.map((e) => RecapLegDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <RecapLegDto>[],
);

Map<String, dynamic> _$RecapItineraryDayDtoToJson(
  _RecapItineraryDayDto instance,
) => <String, dynamic>{
  'date': instance.date,
  'dayIndex': instance.dayIndex,
  'destinationId': instance.destinationId,
  'activities': instance.activities,
  'legs': instance.legs,
};

_RecapActivityDto _$RecapActivityDtoFromJson(Map<String, dynamic> json) =>
    _RecapActivityDto(
      id: json['id'] as String,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      place: json['place'] == null
          ? null
          : RecapPlaceDto.fromJson(json['place'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RecapActivityDtoToJson(_RecapActivityDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'place': instance.place,
    };

_RecapPlaceDto _$RecapPlaceDtoFromJson(Map<String, dynamic> json) =>
    _RecapPlaceDto(
      id: json['id'] as String?,
      origin: json['origin'] as String?,
      address: json['address'] as String?,
      coverPhoto: recapPhotoOrNull(json['coverPhoto']),
    );

Map<String, dynamic> _$RecapPlaceDtoToJson(_RecapPlaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'origin': instance.origin,
      'address': instance.address,
    };

_RecapPhotoDto _$RecapPhotoDtoFromJson(Map<String, dynamic> json) =>
    _RecapPhotoDto(
      url: json['url'] as String,
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      author: json['author'] as String,
      license: json['license'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
    );

Map<String, dynamic> _$RecapPhotoDtoToJson(_RecapPhotoDto instance) =>
    <String, dynamic>{
      'url': instance.url,
      'width': instance.width,
      'height': instance.height,
      'author': instance.author,
      'license': instance.license,
      'sourceUrl': instance.sourceUrl,
    };

_RecapLegDto _$RecapLegDtoFromJson(Map<String, dynamic> json) => _RecapLegDto(
  fromActivityId: json['fromActivityId'] as String?,
  toActivityId: json['toActivityId'] as String?,
  transportMode: json['transportMode'] as String?,
  duration: json['duration'] == null
      ? null
      : RecapLegDurationDto.fromJson(json['duration'] as Map<String, dynamic>),
  distance: json['distance'] == null
      ? null
      : RecapLegDistanceDto.fromJson(json['distance'] as Map<String, dynamic>),
  source: json['source'] == null
      ? null
      : RecapLegSourceDto.fromJson(json['source'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RecapLegDtoToJson(_RecapLegDto instance) =>
    <String, dynamic>{
      'fromActivityId': instance.fromActivityId,
      'toActivityId': instance.toActivityId,
      'transportMode': instance.transportMode,
      'duration': instance.duration,
      'distance': instance.distance,
      'source': instance.source,
    };

_RecapLegDurationDto _$RecapLegDurationDtoFromJson(Map<String, dynamic> json) =>
    _RecapLegDurationDto(minutes: (json['minutes'] as num?)?.toInt());

Map<String, dynamic> _$RecapLegDurationDtoToJson(
  _RecapLegDurationDto instance,
) => <String, dynamic>{'minutes': instance.minutes};

_RecapLegDistanceDto _$RecapLegDistanceDtoFromJson(Map<String, dynamic> json) =>
    _RecapLegDistanceDto(meters: (json['meters'] as num?)?.toInt());

Map<String, dynamic> _$RecapLegDistanceDtoToJson(
  _RecapLegDistanceDto instance,
) => <String, dynamic>{'meters': instance.meters};

_RecapLegSourceDto _$RecapLegSourceDtoFromJson(Map<String, dynamic> json) =>
    _RecapLegSourceDto(name: json['name'] as String?);

Map<String, dynamic> _$RecapLegSourceDtoToJson(_RecapLegSourceDto instance) =>
    <String, dynamic>{'name': instance.name};
