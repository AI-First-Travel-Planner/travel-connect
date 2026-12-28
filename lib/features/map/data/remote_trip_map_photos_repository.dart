import '../../../core/result/result.dart';
import '../domain/trip_map_photos.dart';
import 'trip_map_api.dart';

/// Ảnh của nơi đọc từ chi tiết địa điểm trên `travel-backend` (TASK-145).
class RemoteTripMapPhotosRepository implements TripMapPhotosRepository {
  const RemoteTripMapPhotosRepository({required this._api});

  final TripMapApi _api;

  @override
  Future<Result<List<MapPhoto>>> load(String placeId) => _api.getPlacePhotos(placeId);
}
