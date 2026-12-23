import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/trip_detail.dart';
import '../domain/trip_edit_repository.dart';
import 'dto/trip_detail_dto.dart';
import 'trip_edit_api.dart';

/// Đọc và sửa chuyến trên `travel-backend`. Lỗi giữ nguyên `Failure` của `ApiClient`.
class RemoteTripEditRepository implements TripEditRepository {
  const RemoteTripEditRepository({required this._api});

  final TripEditApi _api;

  @override
  Future<Result<TripDetail>> fetch(String id) async => _map(await _api.getTrip(id));

  @override
  Future<Result<TripDetail>> update(String id, TripPatch patch) async => _map(await _api.patchTrip(id, patch.toJson()));

  static Result<TripDetail> _map(Result<TripDetailDto> result) {
    switch (result) {
      case Ok(:final value):
        try {
          return Ok(value.toDomain());
        } on FormatException {
          return const Err(ServerFailure());
        }
      case Err(:final failure):
        return Err(failure);
    }
  }
}
