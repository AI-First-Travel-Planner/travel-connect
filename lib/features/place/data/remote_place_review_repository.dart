import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/data/community_mapper.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../domain/place_review.dart';
import 'dto/place_review_dto.dart';
import 'place_review_api.dart';

/// Đánh giá địa điểm qua `travel-backend` (community-api v0.2 §2.11, TASK-184).
class RemotePlaceReviewRepository implements PlaceReviewRepository {
  RemotePlaceReviewRepository({required this._api});

  static const _reviewNotFound = 'COMMUNITY_REVIEW_NOT_FOUND';

  final PlaceReviewApi _api;

  @override
  Future<Result<PlaceReviewSummary>> fetchSummary(String placeId) async => switch (await _api.summary(placeId)) {
    Ok(:final value) => Ok(
      PlaceReviewSummary(
        count: value.count,
        averageStars: value.averageStars,
        myReview: switch (value.myReview) {
          final dto? => _toReview(dto),
          null => null,
        },
      ),
    ),
    Err(:final failure) => Err(failure),
  };

  @override
  Future<Result<CommunityPage<PlaceReviewEntry>>> fetchReviews(
    String placeId, {
    required int limit,
    required int offset,
  }) async => switch (await _api.list(placeId, limit: limit, offset: offset)) {
    Ok(:final value) => Ok(
      CommunityPage(
        items: [
          for (final dto in value.items) PlaceReviewEntry(id: dto.id, isMine: dto.isMine, review: _toReview(dto)),
        ],
        total: value.total,
      ),
    ),
    Err(:final failure) => Err(failure),
  };

  @override
  Future<Result<PlaceReview>> submit(String placeId, {required int stars, String? content}) async {
    final trimmed = content?.trim() ?? '';
    return switch (await _api.submit(placeId, stars: stars, content: trimmed.isEmpty ? null : trimmed)) {
      Ok(:final value) => Ok(_toReview(value)),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<bool>> remove(String placeId) async => switch (await _api.remove(placeId)) {
    Ok() => const Ok(true),
    Err(failure: ApiFailure(code: _reviewNotFound)) => const Ok(false),
    Err(:final failure) => Err(failure),
  };
}

PlaceReview _toReview(PlaceReviewDto dto) => PlaceReview(
  author: toAuthor(dto.author),
  stars: dto.stars,
  content: dto.content,
  createdAt: dto.createdAt,
);
