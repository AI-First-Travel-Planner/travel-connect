import '../../../core/result/result.dart';
import '../domain/my_trip_shares.dart';
import '../domain/trip_share.dart';
import 'trip_share_api.dart';

/// Mức xem của mọi chuyến qua `travel-backend` (TASK-172).
class RemoteMyTripSharesRepository implements MyTripSharesRepository {
  RemoteMyTripSharesRepository({required this._api});

  static const _pageSize = 50;

  final TripShareApi _api;

  @override
  Future<Result<Map<String, ShareLevel?>>> fetchLevels() async {
    final levels = <String, ShareLevel?>{};
    var offset = 0;
    while (true) {
      switch (await _api.listMine(limit: _pageSize, offset: offset)) {
        case Err(:final failure):
          return Err(failure);
        case Ok(value: (:final items, :final total)):
          // Danh sách đổi giữa hai trang thì có dòng trùng: lấy dòng đọc sau.
          for (final item in items) {
            levels[item.tripId] = ShareLevel.values.where((l) => l.name == item.level).firstOrNull;
          }
          offset += items.length;
          if (items.isEmpty || offset >= total) return Ok(levels);
      }
    }
  }
}
