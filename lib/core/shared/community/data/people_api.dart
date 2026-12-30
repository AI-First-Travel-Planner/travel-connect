import '../../../network/api_client.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/community_repository.dart' show FollowListKind;
import 'dto/community_dto.dart';
import 'dto/person_profile_dto.dart';

/// Đường dẫn hồ sơ người khác của community-api, gom một chỗ.
abstract final class PeoplePaths {
  static const _base = '/api/app/v1/community/profiles';
  static String profile(String accountId) => '$_base/${Uri.encodeComponent(accountId)}';
  static String sharedTrips(String accountId) => '${profile(accountId)}/shared-trips';
  static String follow(String accountId) => '${profile(accountId)}/follow';
  static String followList(String accountId, FollowListKind kind) => switch (kind) {
        FollowListKind.followers => '${profile(accountId)}/followers',
        FollowListKind.following => '${profile(accountId)}/following',
      };
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.1 (hồ sơ theo id), §2.2 (theo dõi), §2.6 (chuyến của một người).
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class PeopleApi {
  const PeopleApi(this._client);

  final ApiClient _client;

  /// Sai hình dạng contract thì `ApiClient` trả `ServerFailure`, không đưa nội dung vào lỗi (NFR-02).
  Future<Result<PersonProfileDto>> profile(String accountId) => _client.get(
        PeoplePaths.profile(accountId),
        parse: (data) => PersonProfileDto.fromJson(data as Map<String, dynamic>),
      );

  /// Chỉ đọc `data`; trang sau chưa dùng (§11 A1).
  Future<Result<List<SharedTripSummaryDto>>> sharedTrips(
    String accountId, {
    required int limit,
    required int offset,
  }) async {
    final result =
        await _client.getEnvelope(PeoplePaths.sharedTrips(accountId), query: {'limit': limit, 'offset': offset});
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok([
            for (final row in (body['data'] as List).cast<Map<String, dynamic>>()) SharedTripSummaryDto.fromJson(row),
          ]);
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope.
  Future<Result<({List<ProfileSummaryDto> items, int total})>> followList(
    String accountId,
    FollowListKind kind, {
    required int limit,
    required int offset,
  }) async {
    final result =
        await _client.getEnvelope(PeoplePaths.followList(accountId, kind), query: {'limit': limit, 'offset': offset});
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok((
            items: [
              for (final row in body['data'] as List) ProfileSummaryDto.fromJson(row as Map<String, dynamic>),
            ],
            total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
          ));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  // PUT, DELETE tự idempotent nên không gửi `Idempotency-Key`.
  Future<Result<({bool isFollowing, int? followerCount})>> follow(String accountId) =>
      _client.put(PeoplePaths.follow(accountId), parse: _followState);

  Future<Result<({bool isFollowing, int? followerCount})>> unfollow(String accountId) =>
      _client.delete(PeoplePaths.follow(accountId), parse: _followState);

  static ({bool isFollowing, int? followerCount}) _followState(Object? data) {
    final json = data as Map<String, dynamic>;
    return (isFollowing: json['isFollowing'] as bool, followerCount: json['followerCount'] as int?);
  }
}
