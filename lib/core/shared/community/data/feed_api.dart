import '../../../network/api_client.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import 'dto/community_dto.dart';

/// Đường dẫn bảng tin, thích, lưu của community-api, gom một chỗ.
abstract final class FeedPaths {
  static const _base = '/api/app/v1/community';
  static const feed = '$_base/feed';
  static String like(String postId) => '$_base/posts/${Uri.encodeComponent(postId)}/like';
  static String savedTrip(String sharedTripId) => '$_base/me/saved/shared-trips/${Uri.encodeComponent(sharedTripId)}';
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.7, §2.8 (thích), §2.10.
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class FeedApi {
  const FeedApi(this._client);

  final ApiClient _client;

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope. Mục không phải chuyến chia sẻ thì bỏ qua (rule 04).
  Future<Result<({List<SharedTripSummaryDto> items, int total})>> list({
    required String tab,
    String? destinationId,
    required int limit,
    required int offset,
  }) async {
    final result = await _client.getEnvelope(
      FeedPaths.feed,
      query: {'tab': tab, 'destinationId': ?destinationId, 'limit': limit, 'offset': offset},
    );
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok((
            items: [
              for (final row in (body['data'] as List).cast<Map<String, dynamic>>())
                if (row case {'kind': 'shared_trip', 'sharedTrip': final Map<String, dynamic> trip})
                  SharedTripSummaryDto.fromJson(trip),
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
  Future<Result<({bool isLiked, int likeCount})>> like(String postId) =>
      _client.put(FeedPaths.like(postId), parse: _likeState);

  Future<Result<({bool isLiked, int likeCount})>> unlike(String postId) =>
      _client.delete(FeedPaths.like(postId), parse: _likeState);

  /// `200` là đã lưu; không đọc `data` vì `sharedTrip` có thể `null` (§3.9).
  Future<Result<bool>> save(String sharedTripId) =>
      _client.put(FeedPaths.savedTrip(sharedTripId), parse: (_) => true);

  Future<Result<bool>> unsave(String sharedTripId) => _client.delete(
        FeedPaths.savedTrip(sharedTripId),
        parse: (data) => (data as Map<String, dynamic>)['isSaved'] as bool,
      );

  static ({bool isLiked, int likeCount}) _likeState(Object? data) {
    final json = data as Map<String, dynamic>;
    return (isLiked: json['isLiked'] as bool, likeCount: json['likeCount'] as int);
  }
}
