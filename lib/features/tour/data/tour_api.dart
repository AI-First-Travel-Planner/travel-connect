import '../../../core/network/api_client.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import 'dto/tour_dto.dart';

/// Đường dẫn của tour-api, gom một chỗ.
abstract final class TourPaths {
  static const tours = '/api/app/v1/tour/tours';
  static String tour(String tourId) => '$tours/${Uri.encodeComponent(tourId)}';
}

/// Client HTTP typed cho `tour-api.md` v0.1 §2. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class TourApi {
  const TourApi(this._client);

  final ApiClient _client;

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope. Mục nào sai hình dạng thì bỏ riêng mục đó; thiếu
  /// `pagination`, hoặc không mục nào đọc được, thì cả trang là lỗi.
  Future<Result<({List<TourSummaryDto> items, int total})>> list(
    String destinationId, {
    required String? q,
    required int limit,
    required int offset,
  }) async {
    final result = await _client.getEnvelope(
      TourPaths.tours,
      // §2.1: `q` rỗng bị trả 422 nên vắng chữ tìm thì không gửi.
      query: {'destinationId': destinationId, 'q': ?q, 'limit': limit, 'offset': offset},
    );
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          final rows = body['data'] as List;
          final items = [for (final row in rows) ?_summaryOrNull(row)];
          if (items.isEmpty && rows.isNotEmpty) return const Err(ServerFailure());
          return Ok((items: items, total: (body['pagination'] as Map<String, dynamic>)['total'] as int));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  static TourSummaryDto? _summaryOrNull(Object? row) {
    try {
      return TourSummaryDto.fromJson(row as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<Result<TourDto>> detail(String tourId) =>
      _client.get(TourPaths.tour(tourId), parse: (data) => TourDto.fromJson(data as Map<String, dynamic>));
}
