import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_optimization.dart';
import '../domain/place_suggestions.dart';
import 'dto/itinerary_dto.dart';
import 'itinerary_mapper.dart';

/// Đường dẫn lịch trình đã lưu, khớp `itinerary-api.md` v0.11 §2.7.
abstract final class ItineraryApiPaths {
  static String itinerary(String tripId) => '/api/app/v1/itinerary/trips/$tripId/itinerary';

  static String activities(String tripId) => '${itinerary(tripId)}/activities';

  static String activity(String tripId, String activityId) => '${activities(tripId)}/$activityId';

  /// v0.21 §2.13.
  static String backupSwap(String tripId, String activityId) => '${activity(tripId, activityId)}/backup-swap';

  /// v0.20 §2.12.
  static String unscheduledSuggestion(String tripId, String suggestionId) =>
      '${itinerary(tripId)}/unscheduled-suggestions/${Uri.encodeComponent(suggestionId)}';

  /// v0.13 §2.10: xem trước tối ưu.
  static String optimizations(String tripId) => '${itinerary(tripId)}/optimizations';

  static String places(String destinationId) => '/api/app/v1/place/destinations/$destinationId/places';

  static String nearbyPlaces(String placeId) => '/api/app/v1/place/places/${Uri.encodeComponent(placeId)}/nearby';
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

  /// §2.9: cố định, ghi chú, ngân sách riêng, nơi dự phòng. [body] có `version` của cả lịch và field vừa đổi.
  Future<Result<Itinerary>> patchActivity(String tripId, String activityId, Map<String, Object?> body) =>
      _client.patch(ItineraryApiPaths.activity(tripId, activityId), body: body, parse: _itinerary);

  /// §2.13: không có `Idempotency-Key`, gửi lại `version` cũ thì máy chủ trả `409`, không đổi ngược.
  Future<Result<Itinerary>> postBackupSwap(String tripId, String activityId, {required int version}) =>
      _client.postWithoutIdempotency(
        ItineraryApiPaths.backupSwap(tripId, activityId),
        body: {'version': version},
        parse: _itinerary,
      );

  /// §2.12: `version` đi ở query, không có `Idempotency-Key`.
  Future<Result<Itinerary>> deleteUnscheduledSuggestion(String tripId, String suggestionId, {required int version}) =>
      _client.delete(
        ItineraryApiPaths.unscheduledSuggestion(tripId, suggestionId),
        query: {'version': version},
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

  /// §2.10: xem trước lịch sắp lại, không lưu gì. Không có `Idempotency-Key` (route không đổi dữ liệu), nên đi
  /// `postWithoutIdempotency`: `post` bắt buộc có key. `goal` luôn `less_travel_time` (CR-010 phương án A).
  Future<Result<ItineraryOptimization>> postOptimization(String tripId, {required int version}) =>
      _client.postWithoutIdempotency(
        ItineraryApiPaths.optimizations(tripId),
        body: {'version': version, 'goal': 'less_travel_time'},
        parse: (data) => optimizationFromJson(data! as Map<String, dynamic>),
      );

  /// `place-api.md` §2.1. Một lần 50 dòng, chưa phân trang (TASK-032 §11 A2).
  Future<Result<List<ActivityPlace>>> searchPlaces(String destinationId, {String? type, String? q}) => _client.get(
    ItineraryApiPaths.places(destinationId),
    query: {'type': ?type, 'q': ?q, 'limit': 50, 'offset': 0},
    parse: (data) => [
      for (final row in data! as List<dynamic>) PlaceDto.fromJson(row as Map<String, dynamic>).toDomain(),
    ],
  );

  /// `place-api.md` v0.4 §2.3: nơi quanh [placeId] cho dải gợi ý của RD-63. Lấy đủ một trang vì nơi đã có trong lịch
  /// bị bỏ bớt sau đó.
  Future<Result<List<SuggestedPlace>>> nearbyPlaces(String placeId, {required String type}) => _client.get(
    ItineraryApiPaths.nearbyPlaces(placeId),
    query: {'type': type, 'limit': 30, 'offset': 0},
    parse: (data) => [
      for (final row in data! as List<dynamic>)
        if (row case {'place': final Object? place, 'distanceMeters': final int meters})
          ?_suggestedOrNull(place, distanceMeters: meters),
    ],
  );

  /// `place-api.md` v0.4 §2.1: như [searchPlaces], kèm ảnh.
  Future<Result<List<SuggestedPlace>>> destinationPlaces(String destinationId, {required String type}) => _client.get(
    ItineraryApiPaths.places(destinationId),
    query: {'type': type, 'limit': 30, 'offset': 0},
    parse: (data) => [for (final row in data! as List<dynamic>) ?_suggestedOrNull(row)],
  );

  /// Mục sai hình dạng thì bỏ riêng mục đó, dải vẫn hiện.
  static SuggestedPlace? _suggestedOrNull(Object? raw, {int? distanceMeters}) {
    try {
      final json = raw! as Map<String, dynamic>;
      return SuggestedPlace(
        place: PlaceDto.fromJson(json).toDomain(),
        distanceMeters: distanceMeters,
        photoUrl: _photoUrl(json['coverPhoto']),
      );
    } catch (_) {
      return null;
    }
  }

  /// §3.7: chỉ nhận `https`; thiếu hoặc sai dạng là không có ảnh. Thiếu tác giả cũng bỏ, như RD-06 (TASK-138 §6.1):
  /// ảnh không ghi công được thì không được hiện.
  static Uri? _photoUrl(Object? raw) {
    if (raw case {'url': final String url, 'author': final String author} when author.trim().isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri != null && uri.isScheme('https') && uri.host.isNotEmpty) return uri;
    }
    return null;
  }

  static Itinerary _itinerary(Object? data) => ItineraryDto.fromJson(data! as Map<String, dynamic>).toDomain();
}
