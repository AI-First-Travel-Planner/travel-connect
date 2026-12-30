// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PersonProfileDto _$PersonProfileDtoFromJson(Map<String, dynamic> json) =>
    _PersonProfileDto(
      accountId: json['accountId'] as String,
      displayName: json['displayName'] as String?,
      username: json['username'] as String?,
      bio: json['bio'] as String?,
      profileVisibility: json['profileVisibility'] as String?,
      followerCount: (json['followerCount'] as num?)?.toInt(),
      followingCount: (json['followingCount'] as num?)?.toInt(),
      likeCount: (json['likeCount'] as num?)?.toInt(),
      avatar: json['avatar'] == null
          ? null
          : MediaRefDto.fromJson(json['avatar'] as Map<String, dynamic>),
      isMe: json['isMe'] as bool? ?? false,
      isFollowing: json['isFollowing'] as bool? ?? false,
      isFollowedBy: json['isFollowedBy'] as bool? ?? false,
      isBlocked: json['isBlocked'] as bool? ?? false,
      isAuthorHidden: json['isAuthorHidden'] as bool? ?? false,
    );

Map<String, dynamic> _$PersonProfileDtoToJson(_PersonProfileDto instance) =>
    <String, dynamic>{
      'accountId': instance.accountId,
      'displayName': instance.displayName,
      'username': instance.username,
      'bio': instance.bio,
      'profileVisibility': instance.profileVisibility,
      'followerCount': instance.followerCount,
      'followingCount': instance.followingCount,
      'likeCount': instance.likeCount,
      'avatar': instance.avatar,
      'isMe': instance.isMe,
      'isFollowing': instance.isFollowing,
      'isFollowedBy': instance.isFollowedBy,
      'isBlocked': instance.isBlocked,
      'isAuthorHidden': instance.isAuthorHidden,
    };
