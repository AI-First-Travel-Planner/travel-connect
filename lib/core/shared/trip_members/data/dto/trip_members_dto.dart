import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../community/data/dto/community_dto.dart';
import '../../../trip_list/data/dto/staging_trip_dto.dart';

part 'trip_members_dto.freezed.dart';
part 'trip_members_dto.g.dart';

// DTO của `collab-api.md` v0.1 §3 và phần `Trip` RD-13 dùng. Chỉ khai field app dùng; vai trò, trạng thái giữ chuỗi để
// giá trị lạ không làm hỏng cả danh sách (rule 04). Không sinh `toString`: có tên người, mã tham gia.

@Freezed(toStringOverride: false)
abstract class TripMemberDto with _$TripMemberDto {
  const factory TripMemberDto({
    required String id,
    required String role,
    required String name,
    ProfileSummaryDto? profile,
    @Default(false) bool isMe,
  }) = _TripMemberDto;
  factory TripMemberDto.fromJson(Map<String, dynamic> json) => _$TripMemberDtoFromJson(json);
}

@Freezed(toStringOverride: false)
abstract class TripInvitationDto with _$TripInvitationDto {
  const factory TripInvitationDto({
    required String id,
    required ProfileSummaryDto invitee,
    required String role,
    required String status,
  }) = _TripInvitationDto;
  factory TripInvitationDto.fromJson(Map<String, dynamic> json) => _$TripInvitationDtoFromJson(json);
}

@Freezed(toStringOverride: false)
abstract class TripJoinRequestDto with _$TripJoinRequestDto {
  const factory TripJoinRequestDto({required String id, required ProfileSummaryDto applicant}) = _TripJoinRequestDto;
  factory TripJoinRequestDto.fromJson(Map<String, dynamic> json) => _$TripJoinRequestDtoFromJson(json);
}

@Freezed(toStringOverride: false)
abstract class TripMembersDto with _$TripMembersDto {
  const factory TripMembersDto({
    required String myRole,
    required List<TripMemberDto> members,
    required List<TripInvitationDto> invitations,
    required List<TripJoinRequestDto> joinRequests,
  }) = _TripMembersDto;
  factory TripMembersDto.fromJson(Map<String, dynamic> json) => _$TripMembersDtoFromJson(json);
}

@Freezed(toStringOverride: false)
abstract class TripJoinCodeDto with _$TripJoinCodeDto {
  const factory TripJoinCodeDto({required String code, required String joinUrl, required DateTime expiresAt}) =
      _TripJoinCodeDto;
  factory TripJoinCodeDto.fromJson(Map<String, dynamic> json) => _$TripJoinCodeDtoFromJson(json);
}

@Freezed(toStringOverride: false)
abstract class MyTripInvitationDto with _$MyTripInvitationDto {
  const factory MyTripInvitationDto({
    required String id,
    required String tripTitle,
    required String startDate,
    required String endDate,
    required ProfileSummaryDto inviter,
    required String role,
  }) = _MyTripInvitationDto;
  factory MyTripInvitationDto.fromJson(Map<String, dynamic> json) => _$MyTripInvitationDtoFromJson(json);
}

@Freezed(toStringOverride: false)
abstract class MyJoinRequestDto with _$MyJoinRequestDto {
  const factory MyJoinRequestDto({required String id, required String ownerName}) = _MyJoinRequestDto;
  factory MyJoinRequestDto.fromJson(Map<String, dynamic> json) => _$MyJoinRequestDtoFromJson(json);
}

/// Phần của `Trip` (`trip-api.md` §3.4) mà RD-13 cần.
@Freezed(toStringOverride: false)
abstract class TripPartyDto with _$TripPartyDto {
  const factory TripPartyDto({
    required int version,
    @Default(<StagingTripStopDto>[]) List<StagingTripStopDto> destinations,
    int? travelerCount,
    StagingTripPlanningDto? planning,
  }) = _TripPartyDto;
  factory TripPartyDto.fromJson(Map<String, dynamic> json) => _$TripPartyDtoFromJson(json);
}
