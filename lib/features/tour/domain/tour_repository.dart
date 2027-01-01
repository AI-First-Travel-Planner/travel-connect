import '../../../core/result/result.dart';
import 'tour.dart';

/// Tour quanh điểm đến (`tour-api.md` v0.1).
abstract interface class TourRepository {
  /// Tour của một điểm đến theo thứ tự máy chủ. [q] tìm theo tên; `null` thì lấy tất cả, không truyền chuỗi rỗng.
  Future<Result<TourPage>> fetchTours(String destinationId, {String? q, int limit = 20, int offset = 0});

  Future<Result<Tour>> fetchTour(String tourId);
}
