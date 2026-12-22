import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/trip_input_dto.dart';

/// Đường dẫn tạo chuyến, khớp `ApiPaths.java` của `travel-backend`.
abstract final class TripCreateApiPaths {
  static const trips = '/api/app/v1/trip/trips';
}

/// Client HTTP typed cho `POST /api/app/v1/trip/trips` (trip-api v0.2 §2.2). Chỉ tầng `data` gọi lớp này (rule 03).
class TripCreateApi {
  const TripCreateApi(this._client);

  final ApiClient _client;

  /// Body sai hình dạng contract thì `ApiClient` trả `ServerFailure`, không lộ chi tiết.
  Future<Result<TripCreatedDto>> createTrip(TripInputDto body, {required String idempotencyKey}) => _client.post(
    TripCreateApiPaths.trips,
    body: body.toJson(),
    idempotencyKey: idempotencyKey,
    parse: (data) => TripCreatedDto.fromJson(data! as Map<String, dynamic>),
  );
}
