import '../../../core/result/result.dart';
import 'trip_map.dart';

/// Bản đồ của lịch đã lưu trên máy chủ. Trả cả chuyến; đổi ngày lọc trong app, không gọi lại.
abstract interface class TripMapRepository {
  Future<Result<TripMap>> load(String tripId);
}
