import '../../../network/api_client.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import 'dto/staging_trip_dto.dart';

/// Đường dẫn trip-api gom một chỗ, khớp `ApiPaths.java` của `travel-backend`.
abstract final class TripManageApiPaths {
  static const _base = '/api/app/v1/trip';
  static const trips = '$_base/trips';
  static String trip(String id) => '$trips/${Uri.encodeComponent(id)}';
}

/// Một trang `GET /trip/trips`: danh sách kèm `pagination` nằm ngoài `data`.
class StagingTripPage {
  const StagingTripPage({required this.items, required this.pagination});
  final List<StagingTripSummaryDto> items;
  final StagingPaginationDto pagination;
}

/// Client HTTP typed cho `/api/app/v1/trip/trips` (trip-api v0.2 §2.3, §2.4, §2.6).
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class TripManageApi {
  const TripManageApi(this._client);

  final ApiClient _client;

  Future<Result<StagingTripPage>> listTrips({int limit = 50, int offset = 0}) async {
    final result = await _client.getEnvelope(
      TripManageApiPaths.trips,
      query: {'limit': limit, 'offset': offset},
    );
    return switch (result) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => _parsePage(value),
    };
  }

  Future<Result<StagingTripStateDto>> getTrip(String id) => _client.get(
    TripManageApiPaths.trip(id),
    parse: (data) => StagingTripStateDto.fromJson(data! as Map<String, dynamic>),
  );

  /// `Trip` §3.4 có đủ field của `TripSummary` §3.5, cùng kiểu; phần thừa bị bỏ qua.
  Future<Result<StagingTripSummaryDto>> getTripSummary(String id) => _client.get(
    TripManageApiPaths.trip(id),
    parse: (data) => StagingTripSummaryDto.fromJson(data! as Map<String, dynamic>),
  );

  Future<Result<StagingTripDeletedDto>> deleteTrip(String id) => _client.delete(
    TripManageApiPaths.trip(id),
    parse: (data) => StagingTripDeletedDto.fromJson(data! as Map<String, dynamic>),
  );

  Result<StagingTripPage> _parsePage(Map<String, dynamic> body) {
    try {
      return Ok(
        StagingTripPage(
          items: [
            for (final row in body['data'] as List) StagingTripSummaryDto.fromJson(row as Map<String, dynamic>),
          ],
          pagination: StagingPaginationDto.fromJson(body['pagination'] as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
      return const Err(ServerFailure());
    }
  }
}
