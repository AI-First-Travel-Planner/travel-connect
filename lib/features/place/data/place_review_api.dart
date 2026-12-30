import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/place_review_dto.dart';

/// Đường dẫn đánh giá địa điểm của community-api, gom một chỗ.
abstract final class PlaceReviewPaths {
  static String _place(String placeId) => '/api/app/v1/community/places/${Uri.encodeComponent(placeId)}';
  static String summary(String placeId) => '${_place(placeId)}/review-summary';
  static String mine(String placeId) => '${_place(placeId)}/reviews/me';
}

/// Client HTTP typed cho `community-api.md` v0.2 §2.11. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class PlaceReviewApi {
  const PlaceReviewApi(this._client);

  final ApiClient _client;

  Future<Result<PlaceReviewSummaryDto>> summary(String placeId) => _client.get(
    PlaceReviewPaths.summary(placeId),
    parse: (data) => PlaceReviewSummaryDto.fromJson(data as Map<String, dynamic>),
  );

  /// `PUT` tự idempotent nên không gửi `Idempotency-Key` (§6 luật 6).
  Future<Result<PlaceReviewDto>> submit(String placeId, {required int stars, required String? content}) => _client.put(
    PlaceReviewPaths.mine(placeId),
    body: {'stars': stars, 'content': ?content},
    parse: (data) => PlaceReviewDto.fromJson(data as Map<String, dynamic>),
  );

  Future<Result<void>> remove(String placeId) => _client.delete(PlaceReviewPaths.mine(placeId), parse: (_) {});
}
