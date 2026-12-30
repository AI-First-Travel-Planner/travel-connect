import 'package:freezed_annotation/freezed_annotation.dart';

part 'community_profile_dto.freezed.dart';
part 'community_profile_dto.g.dart';

// DTO của `community-api.md` v0.2. Chỉ khai field RD-36 dùng; `likeCount`, `isMe`, `isFollowing`… và field lạ
// bị json_serializable bỏ qua (rule 04).

/// `MediaRef` của `media-api.md` §3.1. Mọi field cho phép thiếu: ảnh hỏng không làm hỏng cả hồ sơ.
/// Không sinh `toString` vì URL ký không được vào nhật ký.
@Freezed(toStringOverride: false)
abstract class ProfileAvatarDto with _$ProfileAvatarDto {
  const factory ProfileAvatarDto({String? mediaId, String? url, String? thumbUrl}) = _ProfileAvatarDto;
  factory ProfileAvatarDto.fromJson(Map<String, dynamic> json) => _$ProfileAvatarDtoFromJson(json);
}

/// `Profile` §3.1. `profileVisibility` giữ chuỗi: giá trị lạ đọc thành riêng tư, không làm hỏng cả màn.
@freezed
abstract class CommunityProfileDto with _$CommunityProfileDto {
  const factory CommunityProfileDto({
    required String accountId,
    String? displayName,
    String? username,
    String? bio,
    required String profileVisibility,
    int? followerCount,
    int? followingCount,
    ProfileAvatarDto? avatar,
  }) = _CommunityProfileDto;
  factory CommunityProfileDto.fromJson(Map<String, dynamic> json) => _$CommunityProfileDtoFromJson(json);
}

/// `{ username, isAvailable }` của §2.1 availability.
@freezed
abstract class UsernameAvailabilityDto with _$UsernameAvailabilityDto {
  const factory UsernameAvailabilityDto({required String username, required bool isAvailable}) =
      _UsernameAvailabilityDto;
  factory UsernameAvailabilityDto.fromJson(Map<String, dynamic> json) => _$UsernameAvailabilityDtoFromJson(json);
}
