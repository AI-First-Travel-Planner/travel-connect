import '../../../result/result.dart';
import '../../community/domain/community_models.dart';
import 'saved_models.dart';

/// Đã lưu của chính mình (`community-api.md` v0.1.3 §2.10). Lỗi trả [Result], không ném.
abstract interface class SavedRepository {
  /// Lưu gần nhất trước. `total` là `pagination.total`.
  Future<Result<CommunityPage<SavedPlace>>> fetchPlaces({required int limit, required int offset});

  Future<Result<CommunityPage<SavedTrip>>> fetchTrips({required int limit, required int offset});

  /// `PUT`: lưu mới hoặc thay ghi chú. [note] được cắt khoảng trắng hai đầu; rỗng thì không gửi (xoá ghi chú cũ).
  Future<Result<SavedPlace>> savePlace(String placeId, String? note);

  Future<Result<void>> unsavePlace(String placeId);
}
