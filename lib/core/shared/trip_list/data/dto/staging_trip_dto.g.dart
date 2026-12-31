// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staging_trip_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StagingTripStopDto _$StagingTripStopDtoFromJson(Map<String, dynamic> json) =>
    _StagingTripStopDto(
      destinationId: json['destinationId'] as String,
      name: json['name'] as String,
      order: (json['order'] as num).toInt(),
    );

Map<String, dynamic> _$StagingTripStopDtoToJson(_StagingTripStopDto instance) =>
    <String, dynamic>{
      'destinationId': instance.destinationId,
      'name': instance.name,
      'order': instance.order,
    };

_StagingTripPlanningDto _$StagingTripPlanningDtoFromJson(
  Map<String, dynamic> json,
) => _StagingTripPlanningDto(
  jobStatus: json['jobStatus'] as String,
  optionsPending: json['optionsPending'] as bool,
);

Map<String, dynamic> _$StagingTripPlanningDtoToJson(
  _StagingTripPlanningDto instance,
) => <String, dynamic>{
  'jobStatus': instance.jobStatus,
  'optionsPending': instance.optionsPending,
};

_StagingTripSummaryDto _$StagingTripSummaryDtoFromJson(
  Map<String, dynamic> json,
) => _StagingTripSummaryDto(
  id: json['id'] as String,
  destinations: (json['destinations'] as List<dynamic>)
      .map((e) => StagingTripStopDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  startDate: json['startDate'] as String?,
  endDate: json['endDate'] as String?,
  calendarDays: (json['calendarDays'] as num?)?.toInt(),
  hasItinerary: json['hasItinerary'] as bool,
  itineraryMismatch: json['itineraryMismatch'] as bool,
  planning: json['planning'] == null
      ? null
      : StagingTripPlanningDto.fromJson(
          json['planning'] as Map<String, dynamic>,
        ),
  updatedAt: json['updatedAt'] as String?,
  myRole: json['myRole'] as String?,
  memberCount: (json['memberCount'] as num?)?.toInt(),
);

Map<String, dynamic> _$StagingTripSummaryDtoToJson(
  _StagingTripSummaryDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'destinations': instance.destinations,
  'startDate': instance.startDate,
  'endDate': instance.endDate,
  'calendarDays': instance.calendarDays,
  'hasItinerary': instance.hasItinerary,
  'itineraryMismatch': instance.itineraryMismatch,
  'planning': instance.planning,
  'updatedAt': instance.updatedAt,
  'myRole': instance.myRole,
  'memberCount': instance.memberCount,
};

_StagingTripStateDto _$StagingTripStateDtoFromJson(Map<String, dynamic> json) =>
    _StagingTripStateDto(
      id: json['id'] as String,
      hasItinerary: json['hasItinerary'] as bool,
      planning: json['planning'] == null
          ? null
          : StagingTripPlanningDto.fromJson(
              json['planning'] as Map<String, dynamic>,
            ),
      memberCount: (json['memberCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$StagingTripStateDtoToJson(
  _StagingTripStateDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'hasItinerary': instance.hasItinerary,
  'planning': instance.planning,
  'memberCount': instance.memberCount,
};

_StagingTripDeletedDto _$StagingTripDeletedDtoFromJson(
  Map<String, dynamic> json,
) => _StagingTripDeletedDto(
  id: json['id'] as String,
  deletedAt: json['deletedAt'] as String,
);

Map<String, dynamic> _$StagingTripDeletedDtoToJson(
  _StagingTripDeletedDto instance,
) => <String, dynamic>{'id': instance.id, 'deletedAt': instance.deletedAt};

_StagingPaginationDto _$StagingPaginationDtoFromJson(
  Map<String, dynamic> json,
) => _StagingPaginationDto(
  limit: (json['limit'] as num).toInt(),
  offset: (json['offset'] as num).toInt(),
  total: (json['total'] as num).toInt(),
);

Map<String, dynamic> _$StagingPaginationDtoToJson(
  _StagingPaginationDto instance,
) => <String, dynamic>{
  'limit': instance.limit,
  'offset': instance.offset,
  'total': instance.total,
};
