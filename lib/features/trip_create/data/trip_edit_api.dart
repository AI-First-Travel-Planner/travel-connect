import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/trip_detail_dto.dart';

/// Đường dẫn đọc và sửa một chuyến, khớp `ApiPaths.java` của `travel-backend`.
abstract final class TripEditApiPaths {
  static String trip(String tripId) => '/api/app/v1/trip/trips/$tripId';
}

/// Client HTTP typed cho `GET`, `PATCH /api/app/v1/trip/trips/{tripId}` (trip-api v0.2 §2.4, §2.5).
class TripEditApi {
  const TripEditApi(this._client);

  final ApiClient _client;

  Future<Result<TripDetailDto>> getTrip(String tripId) => _client.get(TripEditApiPaths.trip(tripId), parse: _parse);

  /// `PATCH` không có `Idempotency-Key`: gửi lại với `version` cũ thì máy chủ trả `409` (§2.5).
  Future<Result<TripDetailDto>> patchTrip(String tripId, Map<String, Object?> body) => _client.patch(
    TripEditApiPaths.trip(tripId),
    body: body,
    contentType: 'application/merge-patch+json',
    parse: _parse,
  );

  static TripDetailDto _parse(Object? data) => TripDetailDto.fromJson(data! as Map<String, dynamic>);
}
