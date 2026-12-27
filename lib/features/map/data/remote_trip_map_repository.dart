import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/trip_map.dart';
import '../domain/trip_map_repository.dart';
import 'dto/trip_map_dto.dart';
import 'trip_map_api.dart';
import 'trip_map_mapper.dart';

/// Bản đồ chuyến đi trên `travel-backend`: hai endpoint gọi song song, ghép theo `activityId` (TASK-086 FR-T086-1).
class RemoteTripMapRepository implements TripMapRepository {
  const RemoteTripMapRepository({required this._api});

  final TripMapApi _api;

  @override
  Future<Result<TripMap>> load(String tripId) async {
    final (map, itinerary) = await (_api.getMap(tripId), _api.getItinerary(tripId)).wait;
    // Một bên lỗi thì trả lỗi đó; cả hai lỗi thì trả lỗi của bản đồ.
    if (map case Err(:final failure)) return Err(failure);
    if (itinerary case Err(:final failure)) return Err(failure);
    try {
      return Ok(tripMapFromDtos((map as Ok<ItineraryMapDto>).value, (itinerary as Ok<MapItineraryDto>).value));
    } on FormatException {
      // Ngày sai dạng: lỗi ở thân trả về, không ném qua lớp (rule 04).
      return const Err(ServerFailure());
    }
  }
}
