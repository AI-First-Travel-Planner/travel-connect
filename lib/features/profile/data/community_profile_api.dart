import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/community_profile_dto.dart';

/// Đường dẫn community-api cho trang cá nhân của mình, gom một chỗ.
abstract final class CommunityProfilePaths {
  static const _base = '/api/app/v1/community';
  static const me = '$_base/me/profile';
  static const avatar = '$_base/me/profile/avatar';
  static String availability(String username) => '$_base/usernames/${Uri.encodeComponent(username)}/availability';
}

/// Client HTTP typed cho `community-api.md` v0.2 §2.1. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class CommunityProfileApi {
  const CommunityProfileApi(this._client);

  final ApiClient _client;

  Future<Result<CommunityProfileDto>> getMine() => _client.get(CommunityProfilePaths.me, parse: _profile);

  /// PUT thay cả hồ sơ, tự idempotent nên không gửi `Idempotency-Key`. `bio` luôn có khoá, `null` là xoá giới thiệu.
  /// `profileVisibility` `null` thì không có khoá: máy chủ giữ giá trị cũ.
  Future<Result<CommunityProfileDto>> putMine({
    required String displayName,
    required String username,
    String? bio,
    String? profileVisibility,
  }) =>
      _client.put(
        CommunityProfilePaths.me,
        body: <String, Object?>{
          'displayName': displayName,
          'username': username,
          'bio': bio,
          'profileVisibility': ?profileVisibility,
        },
        parse: _profile,
      );

  Future<Result<UsernameAvailabilityDto>> availability(String username) => _client.get(
        CommunityProfilePaths.availability(username),
        parse: (data) => UsernameAvailabilityDto.fromJson(data! as Map<String, dynamic>),
      );

  /// Đặt hoặc đổi ảnh đại diện (TASK-169). `PUT`, `DELETE` tự idempotent nên không gửi `Idempotency-Key`.
  Future<Result<CommunityProfileDto>> putAvatar(String mediaId) =>
      _client.put(CommunityProfilePaths.avatar, body: {'mediaId': mediaId}, parse: _profile);

  Future<Result<CommunityProfileDto>> deleteAvatar() => _client.delete(CommunityProfilePaths.avatar, parse: _profile);

  static CommunityProfileDto _profile(Object? data) => CommunityProfileDto.fromJson(data! as Map<String, dynamic>);
}
