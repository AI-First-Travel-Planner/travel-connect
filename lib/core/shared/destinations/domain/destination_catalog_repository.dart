import '../../../models/models.dart';
import '../../../result/result.dart';

/// Danh mục điểm đến chọn được ở RD-31 (trip-api v0.2 §2.1). Dùng chung cho tạo và sửa chuyến (chain
/// CH-020-tao-sua-chuyen) nên nằm ở `core/shared`, không ở một feature (rule 03 luật 3).
abstract interface class DestinationCatalogRepository {
  /// Toàn bộ danh mục, đúng thứ tự máy chủ trả. Lỗi về `Failure`, không throw.
  Future<Result<List<Destination>>> fetchAll();
}
