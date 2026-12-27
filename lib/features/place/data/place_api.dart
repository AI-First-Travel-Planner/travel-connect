import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import '../domain/place_detail.dart';
import 'dto/place_dto.dart';
import 'place_mapper.dart';

/// Đường dẫn chi tiết địa điểm của place-api, gom một chỗ.
abstract final class PlacePaths {
  static const _base = '/api/app/v1/place/places';
  static String detail(String placeId) => '$_base/${Uri.encodeComponent(placeId)}';
  static String nearby(String placeId) => '${detail(placeId)}/nearby';
}

/// Client HTTP typed cho `place-api.md` v0.3 §2.2, §2.3. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class PlaceApi {
  const PlaceApi(this._client);

  final ApiClient _client;

  /// Trang đầu mỗi dải nơi gần (TASK-114 FR-T114-2).
  static const nearbyLimit = 10;

  Future<Result<PlaceDetail>> detail(String placeId) => _client.get(
    PlacePaths.detail(placeId),
    parse: (data) => toPlaceDetail(PlaceDetailDto.fromJson(data as Map<String, dynamic>)),
  );

  /// Mục nào sai hình dạng thì bỏ riêng mục đó, dải vẫn hiện (§6.6).
  Future<Result<List<NearbyPlace>>> nearby(String placeId, PlaceKind type) => _client.get(
    PlacePaths.nearby(placeId),
    query: {'type': type.wire, 'limit': nearbyLimit, 'offset': 0},
    parse: (data) => [for (final row in data as List) ?_nearbyOrNull(row)],
  );

  static NearbyPlace? _nearbyOrNull(Object? row) {
    try {
      return toNearbyPlace(NearbyPlaceDto.fromJson(row as Map<String, dynamic>));
    } catch (_) {
      return null;
    }
  }
}
