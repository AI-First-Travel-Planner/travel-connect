import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import '../domain/itinerary.dart';
import 'dto/itinerary_dto.dart';
import 'itinerary_mapper.dart';

/// Đường dẫn lịch trình đã lưu, khớp `itinerary-api.md` v0.11 §2.7.
abstract final class ItineraryApiPaths {
  static String itinerary(String tripId) => '/api/app/v1/itinerary/trips/$tripId/itinerary';

  static String activities(String tripId) => '${itinerary(tripId)}/activities';

  static String activity(String tripId, String activityId) => '${activities(tripId)}/$activityId';

  static String places(String destinationId) => '/api/app/v1/place/destinations/$destinationId/places';
}

/// Client HTTP typed cho lịch trình đã lưu. Chỉ tầng `data` gọi lớp này (rule 03).
class ItineraryApi {
  const ItineraryApi(this._client);

  final ApiClient _client;

  /// §2.7: không body, không `Idempotency-Key`. Đổi sang entity ngay trong `parse` để ngày, giờ sai dạng
  /// thành `ServerFailure` của `ApiClient`, không ném qua lớp (rule 04).
  Future<Result<Itinerary>> getItinerary(String tripId) =>
      _client.get(ItineraryApiPaths.itinerary(tripId), parse: _itinerary);

  /// §2.8: không `Idempotency-Key`, `version` trong thân chống ghi trùng.
  Future<Result<Itinerary>> putActivities(String tripId, Map<String, Object?> body) =>
      _client.put(ItineraryApiPaths.activities(tripId), body: body, parse: _itinerary);

  /// §2.9: đặt hoặc bỏ cố định. Chỉ hai field này, `version` là của cả lịch.
  Future<Result<Itinerary>> patchPinned(String tripId, String activityId, {required int version, required bool isPinned}) =>
      _client.patch(
        ItineraryApiPaths.activity(tripId, activityId),
        body: {'version': version, 'isPinned': isPinned},
        parse: _itinerary,
      );

  /// `itinerary.md` §2.3 (nháp, B-20): thêm một hoạt động. `201` trả `data.itinerary`; thiếu thì `ApiClient` đổi
  /// thành `ServerFailure`. App không đọc `changedActivityIds`, `unscheduledSuggestionId`, `undo`.
  Future<Result<Itinerary>> postActivity(String tripId, Map<String, Object?> body, {required String idempotencyKey}) =>
      _client.post(
        ItineraryApiPaths.activities(tripId),
        body: body,
        idempotencyKey: idempotencyKey,
        parse: (data) => _itinerary((data! as Map<String, dynamic>)['itinerary']),
      );

  /// `place-api.md` §2.1. Một lần 50 dòng, chưa phân trang (TASK-032 §11 A2).
  Future<Result<List<ActivityPlace>>> searchPlaces(String destinationId, {String? type, String? q}) => _client.get(
    ItineraryApiPaths.places(destinationId),
    query: {'type': ?type, 'q': ?q, 'limit': 50, 'offset': 0},
    parse: (data) => [
      for (final row in data! as List<dynamic>) PlaceDto.fromJson(row as Map<String, dynamic>).toDomain(),
    ],
  );

  static Itinerary _itinerary(Object? data) => ItineraryDto.fromJson(data! as Map<String, dynamic>).toDomain();
}
