import '../../../core/network/api_client.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/data/community_mapper.dart';
import '../../../core/shared/community/data/dto/community_dto.dart';
import '../../../core/shared/community/domain/community_models.dart';

/// Client HTTP typed cho lịch trình công khai của một nơi (`community-api.md` §2.11).
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class PlaceSharedTripApi {
  const PlaceSharedTripApi(this._client);

  final ApiClient _client;

  static String path(String placeId) => '/api/app/v1/community/places/${Uri.encodeComponent(placeId)}/shared-trips';

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope. Thiếu `pagination` thì cả trang là lỗi (§6 luật 7).
  Future<Result<CommunityPage<SharedTripSummary>>> list(
    String placeId, {
    required int limit,
    required int offset,
  }) async {
    final result = await _client.getEnvelope(path(placeId), query: {'limit': limit, 'offset': offset});
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          final rows = body['data'] as List;
          final items = [for (final row in rows) ?_tripOrNull(row)];
          // Không mục nào đọc được thì là lỗi, để khỏi nhầm với trang rỗng, tức là đã hết (§6 luật 3).
          if (items.isEmpty && rows.isNotEmpty) return const Err(ServerFailure());
          return Ok(
            CommunityPage(items: items, total: (body['pagination'] as Map<String, dynamic>)['total'] as int),
          );
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  /// Mục nào sai hình dạng thì bỏ riêng mục đó.
  static SharedTripSummary? _tripOrNull(Object? row) {
    try {
      return toSummary(SharedTripSummaryDto.fromJson(row as Map<String, dynamic>));
    } catch (_) {
      return null;
    }
  }
}
