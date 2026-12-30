import 'package:freezed_annotation/freezed_annotation.dart';

import 'community_dto.dart';

part 'person_profile_dto.freezed.dart';
part 'person_profile_dto.g.dart';

/// `Profile` của `community-api.md` v0.1.3 §3.1, xem từ phía người khác (RD-08, TASK-111).
/// Đang chặn người này thì máy chủ chỉ trả `accountId`, `displayName`, `username`, `isBlocked` (§2.1), nên mọi field
/// trừ `accountId` đều tuỳ chọn. `profileVisibility` giữ chuỗi: vắng hoặc giá trị lạ đọc thành riêng tư.
/// Trùng phần lớn `features/profile/data/dto/community_profile_dto.dart` vì `core` không import feature (§11 A5).
@freezed
abstract class PersonProfileDto with _$PersonProfileDto {
  const factory PersonProfileDto({
    required String accountId,
    String? displayName,
    String? username,
    String? bio,
    String? profileVisibility,
    int? followerCount,
    int? followingCount,
    int? likeCount,
    MediaRefDto? avatar,
    @Default(false) bool isMe,
    @Default(false) bool isFollowing,
    @Default(false) bool isFollowedBy,
    @Default(false) bool isBlocked,
    @Default(false) bool isAuthorHidden,
  }) = _PersonProfileDto;
  factory PersonProfileDto.fromJson(Map<String, dynamic> json) => _$PersonProfileDtoFromJson(json);
}
