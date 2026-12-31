import '../../../l10n/strings.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';
import 'community_mapper.dart';
import 'dto/community_dto.dart';
import 'dto/person_profile_dto.dart';
import 'people_api.dart';

/// Trang người khác (RD-08): hồ sơ, chuyến, bài check-in của họ, theo dõi qua `travel-backend` (community-api v0.1.3,
/// TASK-111; v0.3 §2.12, TASK-189), tìm người (v0.5 §2.1, TASK-187).
/// Việc staging chưa có thì trả [UnsupportedFailure], không gọi mạng.
class RemotePeopleRepository implements PeopleRepository {
  const RemotePeopleRepository(this._api);

  /// Interface chưa có trang (§11 A1): lấy 50 bài đầu mỗi loại, mức tối đa của route.
  static const _postLimit = 50;

  final PeopleApi _api;

  @override
  Future<Result<PersonProfile>> fetchProfile(String accountId) async => switch (await _api.profile(accountId)) {
        Ok(:final value) => Ok(_toProfile(value)),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<PersonProfile?>> findByUsername(String username) async =>
      switch (await _api.profileByUsername(username)) {
        Ok(:final value) => Ok(value.isBlocked ? null : _toProfile(value, largeAvatar: false)),
        Err(failure: ApiFailure(code: 'COMMUNITY_PROFILE_NOT_FOUND')) => const Ok(null),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<CommunityPage<AuthorRef>>> searchPeople(String query, {int limit = 20, int offset = 0}) async =>
      _toAuthors(await _api.search(query, limit: limit, offset: offset));

  @override
  Future<Result<List<FeedPost>>> fetchPosts(String accountId) async =>
      switch (await _api.sharedTrips(accountId, limit: _postLimit, offset: 0)) {
        Ok(:final value) => Ok([for (final trip in value) toFeedPost(trip)]),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) async =>
      switch (await _api.checkIns(accountId, limit: _postLimit, offset: 0)) {
        Ok(:final value) =>
          Ok(CommunityPage(items: [for (final dto in value.items) toCheckin(dto)], total: value.total)),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<({bool isFollowing, int? followerCount})>> setFollowing(String accountId, bool following) =>
      following ? _api.follow(accountId) : _api.unfollow(accountId);

  @override
  Future<Result<CommunityPage<AuthorRef>>> fetchFollowList(
    String accountId,
    FollowListKind kind, {
    int limit = 20,
    int offset = 0,
  }) async {
    final result = await switch (kind) {
      FollowListKind.followers => _api.followList(PeoplePaths.followers(accountId), limit: limit, offset: offset),
      FollowListKind.following => _api.followList(PeoplePaths.following(accountId), limit: limit, offset: offset),
    };
    return _toAuthors(result);
  }

  static Result<CommunityPage<AuthorRef>> _toAuthors(Result<({List<ProfileSummaryDto> items, int total})> result) =>
      switch (result) {
        Ok(:final value) => Ok(CommunityPage(items: [for (final p in value.items) toAuthor(p)], total: value.total)),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<List<TogetherTrip>>> fetchTripsTogether(String accountId) async => const Err(UnsupportedFailure());

  @override
  Future<Result<List<TripPick>>> fetchTripsToInvite(String accountId) async => const Err(UnsupportedFailure());

  @override
  Future<Result<void>> inviteToTrip({
    required String accountId,
    required String tripId,
    required String idempotencyKey,
  }) async =>
      const Err(UnsupportedFailure());

  @override
  Future<Result<void>> cancelInvite({required String accountId, required String tripId}) async =>
      const Err(UnsupportedFailure());
}

/// Tên trống thì "Người dùng"; `profileVisibility` khác `public` (kể cả vắng) là riêng tư, chọn phía an toàn (§6.3).
/// Số đếm giữ `null`, không đổi thành 0 (rule 04). Hồ sơ riêng tư vẫn có ảnh; bị chặn thì máy chủ trả `null` (TASK-170).
PersonProfile _toProfile(PersonProfileDto dto, {bool largeAvatar = true}) {
  final name = dto.displayName?.trim();
  return PersonProfile(
    accountId: dto.accountId,
    displayName: name == null || name.isEmpty ? L10n.meUnnamed : name,
    username: dto.username,
    bio: dto.bio,
    isPrivate: dto.profileVisibility != 'public',
    followerCount: dto.followerCount,
    followingCount: dto.followingCount,
    likeCount: dto.likeCount,
    isMe: dto.isMe,
    isFollowing: dto.isFollowing,
    isFollowedBy: dto.isFollowedBy,
    isBlocked: dto.isBlocked,
    isAuthorHidden: dto.isAuthorHidden,
    avatar: toPhoto(dto.avatar, large: largeAvatar),
  );
}
