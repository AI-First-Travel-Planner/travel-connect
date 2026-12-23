import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/itinerary_dto.dart';

/// Đường dẫn lịch trình đã lưu, khớp `itinerary-api.md` v0.11 §2.7.
abstract final class ItineraryApiPaths {
  static String itinerary(String tripId) => '/api/app/v1/itinerary/trips/$tripId/itinerary';
}

/// Client HTTP typed cho lịch trình đã lưu. Chỉ tầng `data` gọi lớp này (rule 03).
class ItineraryApi {
  const ItineraryApi(this._client);

  final ApiClient _client;

  /// §2.7: không body, không `Idempotency-Key`.
  Future<Result<ItineraryDto>> getItinerary(String tripId) => _client.get(
    ItineraryApiPaths.itinerary(tripId),
    parse: (data) => ItineraryDto.fromJson(data! as Map<String, dynamic>),
  );
}
