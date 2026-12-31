// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_detail_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripDetailPlanningDto _$TripDetailPlanningDtoFromJson(
  Map<String, dynamic> json,
) => _TripDetailPlanningDto(
  jobId: json['jobId'] as String,
  jobStatus: json['jobStatus'] as String,
  optionsPending: json['optionsPending'] as bool,
);

Map<String, dynamic> _$TripDetailPlanningDtoToJson(
  _TripDetailPlanningDto instance,
) => <String, dynamic>{
  'jobId': instance.jobId,
  'jobStatus': instance.jobStatus,
  'optionsPending': instance.optionsPending,
};

_TripDetailDto _$TripDetailDtoFromJson(Map<String, dynamic> json) =>
    _TripDetailDto(
      id: json['id'] as String,
      version: (json['version'] as num).toInt(),
      destinations: (json['destinations'] as List<dynamic>)
          .map((e) => StagingTripStopDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      startDate: json['startDate'] as String,
      endDate: json['endDate'] as String,
      budgetVnd: (json['budgetVnd'] as num).toInt(),
      departureTime: json['departureTime'] as String?,
      returnTime: json['returnTime'] as String?,
      travelerCount: (json['travelerCount'] as num?)?.toInt(),
      interests: (json['interests'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      preferredTransport: json['preferredTransport'] as String?,
      intercityTransport: json['intercityTransport'] as String?,
      hasItinerary: json['hasItinerary'] as bool,
      itineraryMismatch: json['itineraryMismatch'] as bool,
      planning: json['planning'] == null
          ? null
          : TripDetailPlanningDto.fromJson(
              json['planning'] as Map<String, dynamic>,
            ),
      myRole: json['myRole'] as String?,
    );

Map<String, dynamic> _$TripDetailDtoToJson(_TripDetailDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'version': instance.version,
      'destinations': instance.destinations,
      'startDate': instance.startDate,
      'endDate': instance.endDate,
      'budgetVnd': instance.budgetVnd,
      'departureTime': instance.departureTime,
      'returnTime': instance.returnTime,
      'travelerCount': instance.travelerCount,
      'interests': instance.interests,
      'preferredTransport': instance.preferredTransport,
      'intercityTransport': instance.intercityTransport,
      'hasItinerary': instance.hasItinerary,
      'itineraryMismatch': instance.itineraryMismatch,
      'planning': instance.planning,
      'myRole': instance.myRole,
    };
