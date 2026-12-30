import '../../../core/result/result.dart';
import 'trip_share.dart';

/// Mức ai xem được của mọi chuyến mình đang chia sẻ (`community-api.md` v0.2 §2.5, `GET …/me/shares`).
abstract interface class MyTripSharesRepository {
  /// Theo mã chuyến. Chuyến vắng mặt là Riêng tư; giá trị `null` là mức app chưa biết.
  /// Danh sách đổi trong lúc đọc thì trả lỗi, không trả danh sách thiếu.
  Future<Result<Map<String, ShareLevel?>>> fetchLevels();

  /// Mã chuyến ứng với bài [sharedTripId]; `null` khi không còn chuyến nào của mình ứng với bài.
  /// Danh sách đổi trong lúc đọc mà chưa thấy bài thì trả lỗi, không trả `null`.
  Future<Result<String?>> findTripId(String sharedTripId);
}
