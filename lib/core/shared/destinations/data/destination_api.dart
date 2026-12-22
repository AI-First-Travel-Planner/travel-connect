import '../../../network/api_client.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import 'dto/destination_dto.dart';

/// Đường dẫn danh mục điểm đến, khớp `ApiPaths.java` của `travel-backend`.
abstract final class DestinationApiPaths {
  static const destinations = '/api/app/v1/trip/destinations';
}

/// Một trang `GET /trip/destinations`: danh sách kèm `pagination` nằm ngoài `data`.
class DestinationPage {
  const DestinationPage({required this.items, required this.pagination});
  final List<DestinationDto> items;
  final DestinationPaginationDto pagination;
}

/// Client HTTP typed cho `GET /api/app/v1/trip/destinations` (trip-api v0.2 §2.1).
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class DestinationApi {
  const DestinationApi(this._client);

  final ApiClient _client;

  Future<Result<DestinationPage>> listDestinations({int limit = 50, int offset = 0}) async {
    final result = await _client.getEnvelope(
      DestinationApiPaths.destinations,
      query: {'limit': limit, 'offset': offset},
    );
    return switch (result) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => _parsePage(value),
    };
  }

  Result<DestinationPage> _parsePage(Map<String, dynamic> body) {
    try {
      return Ok(
        DestinationPage(
          items: [for (final row in body['data'] as List) DestinationDto.fromJson(row as Map<String, dynamic>)],
          pagination: DestinationPaginationDto.fromJson(body['pagination'] as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết.
      return const Err(ServerFailure());
    }
  }
}
