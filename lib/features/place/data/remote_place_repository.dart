import '../../../core/result/result.dart';
import '../domain/place_detail.dart';
import '../domain/place_repository.dart';
import 'place_api.dart';

/// Chi tiết địa điểm và nơi gần qua `travel-backend` (place-api v0.3, TASK-114).
class RemotePlaceRepository implements PlaceRepository {
  RemotePlaceRepository({required this._api});

  final PlaceApi _api;

  @override
  Future<Result<PlaceDetail>> fetchDetail(String placeId) => _api.detail(placeId);

  @override
  Future<Result<List<NearbyPlace>>> fetchNearby(String placeId, PlaceKind type) => _api.nearby(placeId, type);
}
