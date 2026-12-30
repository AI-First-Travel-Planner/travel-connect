import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';

/// Lịch trình công khai có ghé một nơi (community-api §2.11).
abstract interface class PlaceSharedTripRepository {
  /// `GET …/places/{placeId}/shared-trips`, giữ thứ tự máy chủ trả. Mục sai hình dạng bị bỏ.
  Future<Result<CommunityPage<SharedTripSummary>>> fetch(String placeId, {required int limit, required int offset});
}
