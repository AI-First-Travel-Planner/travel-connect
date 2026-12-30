import '../../../core/result/result.dart';
import '../domain/my_profile.dart';
import '../domain/profile_repository.dart';
import 'community_profile_api.dart';
import 'dto/community_profile_dto.dart';

/// Hồ sơ của mình qua `travel-backend` (community-api v0.2, TASK-016, 169).
class RemoteProfileRepository implements ProfileRepository {
  RemoteProfileRepository({required this._api});

  final CommunityProfileApi _api;

  @override
  Future<Result<MyProfile>> fetchMine() async => _map(await _api.getMine());

  @override
  Future<Result<MyProfile>> saveMine(ProfileEdit edit) async => _map(await _api.putMine(
        displayName: edit.displayName,
        username: edit.username,
        bio: edit.bio,
        // Tên enum trùng giá trị của contract: `private`, `public`.
        profileVisibility: edit.visibility?.name,
      ));

  @override
  Future<Result<bool>> isUsernameAvailable(String username) async {
    return switch (await _api.availability(username)) {
      Ok(:final value) => Ok(value.isAvailable),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<MyProfile>> setAvatar(String mediaId) async => _map(await _api.putAvatar(mediaId));

  @override
  Future<Result<MyProfile>> removeAvatar() async => _map(await _api.deleteAvatar());

  static Result<MyProfile> _map(Result<CommunityProfileDto> result) => switch (result) {
        Ok(:final value) => Ok(value.toDomain()),
        Err(:final failure) => Err(failure),
      };
}

extension on CommunityProfileDto {
  MyProfile toDomain() => MyProfile(
        accountId: accountId,
        displayName: displayName,
        username: username,
        bio: bio,
        visibility: profileVisibility == 'public' ? ProfileVisibility.public : ProfileVisibility.private,
        followerCount: followerCount,
        followingCount: followingCount,
        avatar: avatar?.toDomain(),
      );
}

extension on ProfileAvatarDto {
  /// Thiếu một URL thì dùng URL còn lại; thiếu `mediaId` hoặc cả hai URL thì coi như chưa có ảnh.
  ProfileAvatar? toDomain() {
    final id = mediaId;
    final large = url ?? thumbUrl;
    final small = thumbUrl ?? url;
    if (id == null || large == null || small == null) return null;
    return ProfileAvatar(mediaId: id, url: large, thumbUrl: small);
  }
}
