// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CommunityProfileDto _$CommunityProfileDtoFromJson(Map<String, dynamic> json) =>
    _CommunityProfileDto(
      accountId: json['accountId'] as String,
      displayName: json['displayName'] as String?,
      username: json['username'] as String?,
      bio: json['bio'] as String?,
      profileVisibility: json['profileVisibility'] as String,
      followerCount: (json['followerCount'] as num?)?.toInt(),
      followingCount: (json['followingCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CommunityProfileDtoToJson(
  _CommunityProfileDto instance,
) => <String, dynamic>{
  'accountId': instance.accountId,
  'displayName': instance.displayName,
  'username': instance.username,
  'bio': instance.bio,
  'profileVisibility': instance.profileVisibility,
  'followerCount': instance.followerCount,
  'followingCount': instance.followingCount,
};

_UsernameAvailabilityDto _$UsernameAvailabilityDtoFromJson(
  Map<String, dynamic> json,
) => _UsernameAvailabilityDto(
  username: json['username'] as String,
  isAvailable: json['isAvailable'] as bool,
);

Map<String, dynamic> _$UsernameAvailabilityDtoToJson(
  _UsernameAvailabilityDto instance,
) => <String, dynamic>{
  'username': instance.username,
  'isAvailable': instance.isAvailable,
};
