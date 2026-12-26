import '../../../core/result/result.dart';
import 'place_detail.dart';

/// Dữ liệu địa điểm cho RD-06 (`place-api.md` v0.3 §2.2, §2.3).
abstract interface class PlaceRepository {
  /// `GET /place/places/{placeId}`.
  Future<Result<PlaceDetail>> fetchDetail(String placeId);

  /// `GET /place/places/{placeId}/nearby?type=…`, trang đầu 10 nơi, gần trước. Mục hỏng bị bỏ.
  Future<Result<List<NearbyPlace>>> fetchNearby(String placeId, PlaceKind type);
}
