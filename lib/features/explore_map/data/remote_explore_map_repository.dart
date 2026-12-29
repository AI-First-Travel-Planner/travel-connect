import '../../../core/result/result.dart';
import '../domain/explore_map_repository.dart';
import '../domain/explore_place.dart';
import 'explore_map_api.dart';

/// Nơi của bản đồ khám phá qua `travel-backend` (TASK-133). Khi máy chủ có ghim theo khung nhìn thì đổi ở đây (§11 A6).
class RemoteExploreMapRepository implements ExploreMapRepository {
  RemoteExploreMapRepository({required this._api});

  final ExploreMapApi _api;

  @override
  Future<Result<ExplorePlacePage>> fetchPlaces(String destinationId, ExplorePlaceKind kind, {int offset = 0}) =>
      _api.places(destinationId, kind, offset: offset);
}
