import '../../../network/api_client.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import 'dto/community_dto.dart';
import 'dto/person_profile_dto.dart';

/// Đường dẫn hồ sơ người khác của community-api, gom một chỗ.
abstract final class PeoplePaths {
  static const _base = '/api/app/v1/community/profiles';
  static const search = '$_base/search';
  static String profile(String accountId) => '$_base/${Uri.encodeComponent(accountId)}';
  static String byUsername(String username) => '$_base/by-username/${Uri.encodeComponent(username)}';
  static String sharedTrips(String accountId) => '${profile(accountId)}/shared-trips';
  static String checkIns(String accountId) => '${profile(accountId)}/check-ins';
  static String follow(String accountId) => '${profile(accountId)}/follow';
  static String followers(String accountId) => '${profile(accountId)}/followers';
  static String following(String accountId) => '${profile(accountId)}/following';
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.1 (hồ sơ theo id, theo tên người dùng), §2.2 (theo dõi), §2.6 (chuyến của một người),
/// v0.3 §2.12 (bài check-in của một người) và v0.5 §2.1 (tìm người).
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class PeopleApi {
  const PeopleApi(this._client);

  final ApiClient _client;

  /// Sai hình dạng contract thì `ApiClient` trả `ServerFailure`, không đưa nội dung vào lỗi (NFR-02).
  Future<Result<PersonProfileDto>> profile(String accountId) => _profile(PeoplePaths.profile(accountId));

  Future<Result<PersonProfileDto>> profileByUsername(String username) => _profile(PeoplePaths.byUsername(username));

  Future<Result<PersonProfileDto>> _profile(String path) => _client.get(
        path,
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

  /// Bài sai hình dạng thì bỏ riêng bài đó (TASK-189 §6.1); phần chung sai thì lỗi máy chủ.
  Future<Result<({List<CheckInDto> items, int total})>> checkIns(
    String accountId, {
    required int limit,
    required int offset,
  }) async {
    final result = await _client.getEnvelope(PeoplePaths.checkIns(accountId), query: {'limit': limit, 'offset': offset});
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok((
            items: [for (final row in body['data'] as List) ?_checkIn(row)],
            total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
          ));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  static CheckInDto? _checkIn(Object? row) {
    try {
      return CheckInDto.fromJson(row as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// [path] là [PeoplePaths.followers] hoặc [PeoplePaths.following].
  Future<Result<({List<ProfileSummaryDto> items, int total})>> followList(
    String path, {
    required int limit,
    required int offset,
  }) async =>
      _summaries(await _client.getEnvelope(path, query: {'limit': limit, 'offset': offset}));

  /// [query] dài 2 đến 50 ký tự.
  Future<Result<({List<ProfileSummaryDto> items, int total})>> search(
    String query, {
    required int limit,
    required int offset,
  }) async =>
      _summaries(await _client.getEnvelope(PeoplePaths.search, query: {'q': query, 'limit': limit, 'offset': offset}));

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope.
  static Result<({List<ProfileSummaryDto> items, int total})> _summaries(Result<Map<String, dynamic>> result) {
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
