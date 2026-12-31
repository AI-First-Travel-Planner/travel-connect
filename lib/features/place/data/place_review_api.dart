import '../../../core/network/api_client.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import 'dto/place_review_dto.dart';

/// Đường dẫn đánh giá địa điểm của community-api, gom một chỗ.
abstract final class PlaceReviewPaths {
  static String _place(String placeId) => '/api/app/v1/community/places/${Uri.encodeComponent(placeId)}';
  static String summary(String placeId) => '${_place(placeId)}/review-summary';
  static String list(String placeId) => '${_place(placeId)}/reviews';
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

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope. Mục nào sai hình dạng thì bỏ riêng mục đó; thiếu
  /// `pagination`, hoặc không mục nào đọc được, thì cả trang là lỗi (TASK-186 §6 luật 5).
  Future<Result<({List<PlaceReviewDto> items, int total})>> list(
    String placeId, {
    required int limit,
    required int offset,
  }) async {
    final result = await _client.getEnvelope(PlaceReviewPaths.list(placeId), query: {'limit': limit, 'offset': offset});
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          final rows = body['data'] as List;
          final items = [for (final row in rows) ?_reviewOrNull(row)];
          if (items.isEmpty && rows.isNotEmpty) return const Err(ServerFailure());
          return Ok((items: items, total: (body['pagination'] as Map<String, dynamic>)['total'] as int));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  static PlaceReviewDto? _reviewOrNull(Object? row) {
    try {
      return PlaceReviewDto.fromJson(row as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// `PUT` tự idempotent nên không gửi `Idempotency-Key` (§6 luật 6).
  Future<Result<PlaceReviewDto>> submit(String placeId, {required int stars, required String? content}) => _client.put(
    PlaceReviewPaths.mine(placeId),
    body: {'stars': stars, 'content': ?content},
    parse: (data) => PlaceReviewDto.fromJson(data as Map<String, dynamic>),
  );

  Future<Result<void>> remove(String placeId) => _client.delete(PlaceReviewPaths.mine(placeId), parse: (_) {});
}
