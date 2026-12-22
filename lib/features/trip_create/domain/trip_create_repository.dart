import '../../../core/result/result.dart';
import 'trip_input.dart';

/// Tạo chuyến đi trên máy chủ (`POST /trip/trips`, trip-api v0.2 §2.2). Mọi lỗi về `Failure`, không throw.
abstract interface class TripCreateRepository {
  /// [idempotencyKey]: cùng key thì máy chủ trả lại chuyến đã tạo, không tạo bản thứ hai (R-04).
  Future<Result<CreatedTrip>> create(TripInput input, {required String idempotencyKey});
}
