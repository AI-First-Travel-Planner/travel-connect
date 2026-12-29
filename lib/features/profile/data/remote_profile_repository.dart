import '../../../core/result/result.dart';
import '../domain/my_profile.dart';
import '../domain/profile_repository.dart';
import 'community_profile_api.dart';
import 'dto/community_profile_dto.dart';

/// Hồ sơ của mình qua `travel-backend` (community-api v0.1.3, TASK-016).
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
      );
}
