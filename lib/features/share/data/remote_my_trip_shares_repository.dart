import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/my_trip_shares.dart';
import '../domain/trip_share.dart';
import 'dto/trip_share_dto.dart';
import 'trip_share_api.dart';

/// Mức xem của mọi chuyến qua `travel-backend` (TASK-172), tra chuyến theo mã bài (TASK-179).
class RemoteMyTripSharesRepository implements MyTripSharesRepository {
  RemoteMyTripSharesRepository({required this._api});

  static const _pageSize = 50;

  final TripShareApi _api;

  @override
  Future<Result<Map<String, ShareLevel?>>> fetchLevels() async => switch (await _read()) {
    Ok(:final value) => Ok({
      for (final row in value) row.tripId: ShareLevel.values.where((l) => l.name == row.level).firstOrNull,
    }),
    Err(:final failure) => Err(failure),
  };

  @override
  Future<Result<String?>> findTripId(String sharedTripId) async {
    bool isPost(MyTripShareDto row) => row.sharedTripId == sharedTripId;
    return switch (await _read(until: isPost)) {
      Ok(:final value) => Ok(value.where(isPost).firstOrNull?.tripId),
      Err(:final failure) => Err(failure),
    };
  }

  /// Đọc hết các trang, mỗi chuyến một dòng. Gặp dòng khớp [until] thì trả ngay những dòng đã đọc.
  Future<Result<List<MyTripShareDto>>> _read({bool Function(MyTripShareDto row)? until}) async {
    final rows = <String, MyTripShareDto>{};
    var offset = 0;
    int? firstTotal;
    while (true) {
      switch (await _api.listMine(limit: _pageSize, offset: offset)) {
        case Err(:final failure):
          return Err(failure);
        case Ok(value: (:final items, :final total)):
          for (final item in items) {
            rows[item.tripId] = item;
          }
          if (until != null && items.any(until)) return Ok(rows.values.toList());
          // Danh sách đổi trong lúc đọc thì có chuyến bị sót: coi là chưa đọc được, không để chuyến đó thành Riêng tư.
          firstTotal ??= total;
          if (total != firstTotal) return const Err(ServerFailure());
          offset += items.length;
          if (items.isEmpty || offset >= total) {
            return rows.length < total ? const Err(ServerFailure()) : Ok(rows.values.toList());
          }
      }
    }
  }
}
