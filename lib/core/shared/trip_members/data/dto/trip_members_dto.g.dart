// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_members_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripMemberDto _$TripMemberDtoFromJson(Map<String, dynamic> json) =>
    _TripMemberDto(
      id: json['id'] as String,
      role: json['role'] as String,
      name: json['name'] as String,
      profile: json['profile'] == null
          ? null
          : ProfileSummaryDto.fromJson(json['profile'] as Map<String, dynamic>),
      isMe: json['isMe'] as bool? ?? false,
    );

Map<String, dynamic> _$TripMemberDtoToJson(_TripMemberDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'role': instance.role,
      'name': instance.name,
      'profile': instance.profile,
      'isMe': instance.isMe,
    };

_TripInvitationDto _$TripInvitationDtoFromJson(Map<String, dynamic> json) =>
    _TripInvitationDto(
      id: json['id'] as String,
      invitee: ProfileSummaryDto.fromJson(
        json['invitee'] as Map<String, dynamic>,
      ),
      role: json['role'] as String,
      status: json['status'] as String,
    );

Map<String, dynamic> _$TripInvitationDtoToJson(_TripInvitationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'invitee': instance.invitee,
      'role': instance.role,
      'status': instance.status,
    };

_TripJoinRequestDto _$TripJoinRequestDtoFromJson(Map<String, dynamic> json) =>
    _TripJoinRequestDto(
      id: json['id'] as String,
      applicant: ProfileSummaryDto.fromJson(
        json['applicant'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$TripJoinRequestDtoToJson(_TripJoinRequestDto instance) =>
    <String, dynamic>{'id': instance.id, 'applicant': instance.applicant};

_TripMembersDto _$TripMembersDtoFromJson(Map<String, dynamic> json) =>
    _TripMembersDto(
      myRole: json['myRole'] as String,
      members: (json['members'] as List<dynamic>)
          .map((e) => TripMemberDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      invitations: (json['invitations'] as List<dynamic>)
          .map((e) => TripInvitationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      joinRequests: (json['joinRequests'] as List<dynamic>)
          .map((e) => TripJoinRequestDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TripMembersDtoToJson(_TripMembersDto instance) =>
    <String, dynamic>{
      'myRole': instance.myRole,
      'members': instance.members,
      'invitations': instance.invitations,
      'joinRequests': instance.joinRequests,
    };

_TripJoinCodeDto _$TripJoinCodeDtoFromJson(Map<String, dynamic> json) =>
    _TripJoinCodeDto(
      code: json['code'] as String,
      joinUrl: json['joinUrl'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );

Map<String, dynamic> _$TripJoinCodeDtoToJson(_TripJoinCodeDto instance) =>
    <String, dynamic>{
      'code': instance.code,
      'joinUrl': instance.joinUrl,
      'expiresAt': instance.expiresAt.toIso8601String(),
    };

_MyTripInvitationDto _$MyTripInvitationDtoFromJson(Map<String, dynamic> json) =>
    _MyTripInvitationDto(
      id: json['id'] as String,
      tripTitle: json['tripTitle'] as String,
      startDate: json['startDate'] as String,
      endDate: json['endDate'] as String,
      inviter: ProfileSummaryDto.fromJson(
        json['inviter'] as Map<String, dynamic>,
      ),
      role: json['role'] as String,
    );

Map<String, dynamic> _$MyTripInvitationDtoToJson(
  _MyTripInvitationDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'tripTitle': instance.tripTitle,
  'startDate': instance.startDate,
  'endDate': instance.endDate,
  'inviter': instance.inviter,
  'role': instance.role,
};

_MyJoinRequestDto _$MyJoinRequestDtoFromJson(Map<String, dynamic> json) =>
    _MyJoinRequestDto(
      id: json['id'] as String,
      ownerName: json['ownerName'] as String,
    );

Map<String, dynamic> _$MyJoinRequestDtoToJson(_MyJoinRequestDto instance) =>
    <String, dynamic>{'id': instance.id, 'ownerName': instance.ownerName};

_TripPartyDto _$TripPartyDtoFromJson(Map<String, dynamic> json) =>
    _TripPartyDto(
      version: (json['version'] as num).toInt(),
      destinations:
          (json['destinations'] as List<dynamic>?)
              ?.map(
                (e) => StagingTripStopDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <StagingTripStopDto>[],
      travelerCount: (json['travelerCount'] as num?)?.toInt(),
      planning: json['planning'] == null
          ? null
          : StagingTripPlanningDto.fromJson(
              json['planning'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$TripPartyDtoToJson(_TripPartyDto instance) =>
    <String, dynamic>{
      'version': instance.version,
      'destinations': instance.destinations,
      'travelerCount': instance.travelerCount,
      'planning': instance.planning,
    };
