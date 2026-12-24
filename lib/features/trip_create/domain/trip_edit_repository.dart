import '../../../core/result/result.dart';
import 'trip_detail.dart';

/// Đọc và sửa một chuyến (`GET`, `PATCH /trip/trips/{id}`, trip-api v0.2 §2.4, §2.5). Mọi lỗi về `Failure`.
abstract interface class TripEditRepository {
  Future<Result<TripDetail>> fetch(String id);

  /// [patch] mang `version` của lần đọc gần nhất; lệch thì `409 TRIP_VERSION_CONFLICT`, không ghi đè.
  Future<Result<TripDetail>> update(String id, TripPatch patch);
}
