import '../../../models/models.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/destination_catalog_repository.dart';
import 'destination_api.dart';
import 'dto/destination_dto.dart';

/// Danh mục điểm đến đọc từ `travel-backend` (TASK-020). Gọi đủ các trang rồi mới trả, giữ thứ tự máy chủ.
class RemoteDestinationCatalogRepository implements DestinationCatalogRepository {
  RemoteDestinationCatalogRepository({required this._api});

  /// Trần `limit` của contract §2.1.
  static const _pageSize = 50;

  final DestinationApi _api;

  /// Cùng luật `loadTrips` (TASK-019): `total` đổi giữa hai trang, `offset` không khớp, trùng `id`, vượt `total`
  /// hoặc trang rỗng khi chưa đủ đều là dữ liệu không nhất quán ⇒ `ServerFailure`.
  @override
  Future<Result<List<Destination>>> fetchAll() async {
    final items = <Destination>[];
    final ids = <String>{};
    int? total;
    while (true) {
      final result = await _api.listDestinations(limit: _pageSize, offset: items.length);
      if (result case Err(:final failure)) return Err(failure);
      final page = (result as Ok<DestinationPage>).value;
      total ??= page.pagination.total;
      if (page.pagination.offset != items.length ||
          page.pagination.total != total ||
          page.items.any((d) => !ids.add(d.id)) ||
          items.length + page.items.length > total) {
        return const Err(ServerFailure());
      }
      items.addAll(page.items.map((d) => d.toDomain()));
      if (items.length == total) return Ok(items);
      if (page.items.isEmpty) return const Err(ServerFailure());
    }
  }
}
