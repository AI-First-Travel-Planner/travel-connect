// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_manage_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripDestinationDto _$TripDestinationDtoFromJson(Map<String, dynamic> json) =>
    _TripDestinationDto(
      destinationId: json['destinationId'] as String,
      name: json['name'] as String,
      order: (json['order'] as num).toInt(),
    );

Map<String, dynamic> _$TripDestinationDtoToJson(_TripDestinationDto instance) =>
    <String, dynamic>{
      'destinationId': instance.destinationId,
      'name': instance.name,
      'order': instance.order,
    };

_TripMembershipDto _$TripMembershipDtoFromJson(Map<String, dynamic> json) =>
    _TripMembershipDto(
      status: json['status'] as String,
      ownerDisplayName: json['ownerDisplayName'] as String?,
    );

Map<String, dynamic> _$TripMembershipDtoToJson(_TripMembershipDto instance) =>
    <String, dynamic>{
      'status': instance.status,
      'ownerDisplayName': instance.ownerDisplayName,
    };

_TripNextActivityDto _$TripNextActivityDtoFromJson(Map<String, dynamic> json) =>
    _TripNextActivityDto(
      activityId: json['activityId'] as String?,
      date: json['date'] as String?,
      startTime: json['startTime'] as String?,
      placeName: json['placeName'] as String?,
    );

Map<String, dynamic> _$TripNextActivityDtoToJson(
  _TripNextActivityDto instance,
) => <String, dynamic>{
  'activityId': instance.activityId,
  'date': instance.date,
  'startTime': instance.startTime,
  'placeName': instance.placeName,
};

_TripSummaryDto _$TripSummaryDtoFromJson(Map<String, dynamic> json) =>
    _TripSummaryDto(
      id: json['id'] as String,
      title: json['title'] as String?,
      destinations: (json['destinations'] as List<dynamic>?)
          ?.map((e) => TripDestinationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      calendarDays: (json['calendarDays'] as num?)?.toInt(),
      phase: json['phase'] as String?,
      scheduleStatus: json['scheduleStatus'] as String?,
      itineraryMismatch: json['itineraryMismatch'] as bool?,
      coverImageUrl: json['coverImageUrl'] as String?,
      memberCount: (json['memberCount'] as num?)?.toInt(),
      myRole: json['myRole'] as String?,
      membership: TripMembershipDto.fromJson(
        json['membership'] as Map<String, dynamic>,
      ),
      nextActivity: json['nextActivity'] == null
          ? null
          : TripNextActivityDto.fromJson(
              json['nextActivity'] as Map<String, dynamic>,
            ),
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$TripSummaryDtoToJson(_TripSummaryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'destinations': instance.destinations,
      'startDate': instance.startDate,
      'endDate': instance.endDate,
      'calendarDays': instance.calendarDays,
      'phase': instance.phase,
      'scheduleStatus': instance.scheduleStatus,
      'itineraryMismatch': instance.itineraryMismatch,
      'coverImageUrl': instance.coverImageUrl,
      'memberCount': instance.memberCount,
      'myRole': instance.myRole,
      'membership': instance.membership,
      'nextActivity': instance.nextActivity,
      'updatedAt': instance.updatedAt,
    };

_TripWillDeleteDto _$TripWillDeleteDtoFromJson(Map<String, dynamic> json) =>
    _TripWillDeleteDto(
      itinerary: json['itinerary'] as bool,
      activityCount: (json['activityCount'] as num).toInt(),
      expenseCount: (json['expenseCount'] as num).toInt(),
      memoryCount: (json['memoryCount'] as num).toInt(),
      noteCount: (json['noteCount'] as num).toInt(),
      pollCount: (json['pollCount'] as num).toInt(),
    );

Map<String, dynamic> _$TripWillDeleteDtoToJson(_TripWillDeleteDto instance) =>
    <String, dynamic>{
      'itinerary': instance.itinerary,
      'activityCount': instance.activityCount,
      'expenseCount': instance.expenseCount,
      'memoryCount': instance.memoryCount,
      'noteCount': instance.noteCount,
      'pollCount': instance.pollCount,
    };

_TripDeletionPreviewDto _$TripDeletionPreviewDtoFromJson(
  Map<String, dynamic> json,
) => _TripDeletionPreviewDto(
  tripId: json['tripId'] as String,
  willDelete: TripWillDeleteDto.fromJson(
    json['willDelete'] as Map<String, dynamic>,
  ),
  otherMemberCount: (json['otherMemberCount'] as num).toInt(),
  planningInProgress: json['planningInProgress'] as bool,
);

Map<String, dynamic> _$TripDeletionPreviewDtoToJson(
  _TripDeletionPreviewDto instance,
) => <String, dynamic>{
  'tripId': instance.tripId,
  'willDelete': instance.willDelete,
  'otherMemberCount': instance.otherMemberCount,
  'planningInProgress': instance.planningInProgress,
};

_TripDeletedDto _$TripDeletedDtoFromJson(Map<String, dynamic> json) =>
    _TripDeletedDto(
      id: json['id'] as String,
      deletedAt: json['deletedAt'] as String,
    );

Map<String, dynamic> _$TripDeletedDtoToJson(_TripDeletedDto instance) =>
    <String, dynamic>{'id': instance.id, 'deletedAt': instance.deletedAt};

_TripPaginationDto _$TripPaginationDtoFromJson(Map<String, dynamic> json) =>
    _TripPaginationDto(
      limit: (json['limit'] as num).toInt(),
      offset: (json['offset'] as num).toInt(),
      total: (json['total'] as num).toInt(),
    );

Map<String, dynamic> _$TripPaginationDtoToJson(_TripPaginationDto instance) =>
    <String, dynamic>{
      'limit': instance.limit,
      'offset': instance.offset,
      'total': instance.total,
    };

_TripCountsDto _$TripCountsDtoFromJson(Map<String, dynamic> json) =>
    _TripCountsDto(
      ongoing: (json['ongoing'] as num).toInt(),
      upcoming: (json['upcoming'] as num).toInt(),
      past: (json['past'] as num).toInt(),
    );

Map<String, dynamic> _$TripCountsDtoToJson(_TripCountsDto instance) =>
    <String, dynamic>{
      'ongoing': instance.ongoing,
      'upcoming': instance.upcoming,
      'past': instance.past,
    };

_TripListEnvelopeDto _$TripListEnvelopeDtoFromJson(Map<String, dynamic> json) =>
    _TripListEnvelopeDto(
      success: json['success'] as bool,
      data: (json['data'] as List<dynamic>)
          .map((e) => TripSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: TripPaginationDto.fromJson(
        json['pagination'] as Map<String, dynamic>,
      ),
      counts: TripCountsDto.fromJson(json['counts'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TripListEnvelopeDtoToJson(
  _TripListEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'data': instance.data,
  'pagination': instance.pagination,
  'counts': instance.counts,
};
