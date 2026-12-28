import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import '../domain/trip_map_photos.dart';
import 'dto/trip_map_dto.dart';
import 'dto/trip_map_photos_dto.dart';

/// Đường dẫn của hai lời gọi RD-56: `route-api.md` v0.2 §2.1 và `itinerary-api.md` v0.11 §2.7.
abstract final class TripMapApiPaths {
  static String map(String tripId) => '/api/app/v1/routing/trips/$tripId/itinerary/map';

  static String itinerary(String tripId) => '/api/app/v1/itinerary/trips/$tripId/itinerary';

  /// `place-api.md` v0.5 §2.2, chỉ đọc `photos` (TASK-145).
  static String place(String placeId) => '/api/app/v1/place/places/$placeId';
}

/// Client HTTP typed cho bản đồ chuyến đi. Chỉ tầng `data` gọi lớp này (rule 03).
/// Cả hai lời gọi là GET, không `Idempotency-Key`; app không gửi `date`, lọc ngày ngay trên máy.
class TripMapApi {
  const TripMapApi(this._client);

  final ApiClient _client;

  Future<Result<ItineraryMapDto>> getMap(String tripId) => _client.get(
    TripMapApiPaths.map(tripId),
    parse: (data) => ItineraryMapDto.fromJson(data! as Map<String, dynamic>),
  );

  Future<Result<MapItineraryDto>> getItinerary(String tripId) => _client.get(
    TripMapApiPaths.itinerary(tripId),
    parse: (data) => MapItineraryDto.fromJson(data! as Map<String, dynamic>),
  );

  Future<Result<List<MapPhoto>>> getPlacePhotos(String placeId) =>
      _client.get(TripMapApiPaths.place(placeId), parse: mapPhotosFromPlaceDetail);
}
