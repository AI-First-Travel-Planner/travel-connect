import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';
import 'community_mapper.dart';
import 'dto/community_dto.dart';
import 'feed_api.dart';

/// Bảng tin, mở bài, thích, lưu qua `travel-backend` (community-api v0.3, TASK-109, 188).
/// Việc staging chưa có thì trả [UnsupportedFailure], không gọi mạng.
class RemoteFeedRepository implements FeedRepository {
  RemoteFeedRepository({required this._feed});

  final FeedApi _feed;

  @override
  Future<Result<CommunityPage<FeedPost>>> fetchFeed(
    FeedTab tab, {
    String? destinationId,
    int limit = 20,
    int offset = 0,
  }) async {
    final name = switch (tab) {
      FeedTab.forYou => 'for_you',
      FeedTab.following => 'following',
      FeedTab.nearby => null,
    };
    if (name == null) return const Err(UnsupportedFailure());
    return switch (await _feed.list(tab: name, destinationId: destinationId, limit: limit, offset: offset)) {
      Ok(:final value) => Ok(CommunityPage(
          items: [for (final item in value.items) toFeedItem(item)],
          total: value.total,
        )),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<SharedTripPost>>> fetchTripsTo(String destinationId, {int limit = 10}) async =>
      switch (await _feed.list(tab: 'for_you', limit: limit, offset: 0, destinationId: destinationId)) {
        Ok(:final value) => Ok([
            for (final item in value.items)
              if (item case SharedTripItemDto(:final trip)) SharedTripPost(toSummary(trip)),
          ]),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<FeedPost>> fetchPost(String postId) async => switch (await _feed.get(postId)) {
        Ok(:final value) => Ok(toFeedItem(value)),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<({bool isLiked, int likeCount})>> setLiked(String postId, bool liked) =>
      liked ? _feed.like(postId) : _feed.unlike(postId);

  @override
  Future<Result<bool>> setSaved(String postId, bool saved) => saved ? _feed.save(postId) : _feed.unsave(postId);

  @override
  Future<Result<bool>> setCheckinSaved(String postId, bool saved) =>
      saved ? _feed.saveCheckin(postId) : _feed.unsaveCheckin(postId);

  @override
  Future<Result<String>> translate(String postId) async => const Err(UnsupportedFailure());

  @override
  Future<Result<List<TripPick>>> fetchTripsForPlace(String placeId) async => const Err(UnsupportedFailure());

  @override
  Future<Result<void>> addPlaceToTrip({
    required String placeId,
    required String tripId,
    required String idempotencyKey,
  }) async =>
      const Err(UnsupportedFailure());

  @override
  Future<Result<void>> removePlaceFromTrip({required String placeId, required String tripId}) async =>
      const Err(UnsupportedFailure());

  @override
  Future<Result<List<SendTarget>>> fetchSendTargets() async => const Err(UnsupportedFailure());

  @override
  Future<Result<void>> sendPost(String postId, List<String> targetIds, {required String idempotencyKey}) async =>
      const Err(UnsupportedFailure());
}
