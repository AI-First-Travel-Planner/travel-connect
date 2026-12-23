import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import '../domain/itinerary.dart';
import 'dto/itinerary_dto.dart';
import 'itinerary_mapper.dart';

/// Đường dẫn lịch trình đã lưu, khớp `itinerary-api.md` v0.11 §2.7.
abstract final class ItineraryApiPaths {
  static String itinerary(String tripId) => '/api/app/v1/itinerary/trips/$tripId/itinerary';
}

/// Client HTTP typed cho lịch trình đã lưu. Chỉ tầng `data` gọi lớp này (rule 03).
class ItineraryApi {
  const ItineraryApi(this._client);

  final ApiClient _client;

  /// §2.7: không body, không `Idempotency-Key`. Đổi sang entity ngay trong `parse` để ngày, giờ sai dạng
  /// thành `ServerFailure` của `ApiClient`, không ném qua lớp (rule 04).
  Future<Result<Itinerary>> getItinerary(String tripId) => _client.get(
    ItineraryApiPaths.itinerary(tripId),
    parse: (data) => ItineraryDto.fromJson(data! as Map<String, dynamic>).toDomain(),
  );
}
