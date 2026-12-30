import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../domain/place_shared_trips.dart';
import 'place_shared_trip_api.dart';

/// Lịch trình công khai của một nơi qua `travel-backend` (community-api §2.11, TASK-185).
class RemotePlaceSharedTripRepository implements PlaceSharedTripRepository {
  RemotePlaceSharedTripRepository({required this._api});

  final PlaceSharedTripApi _api;

  @override
  Future<Result<CommunityPage<SharedTripSummary>>> fetch(String placeId, {required int limit, required int offset}) =>
      _api.list(placeId, limit: limit, offset: offset);
}
