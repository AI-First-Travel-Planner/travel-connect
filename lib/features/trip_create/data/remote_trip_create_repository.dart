import '../../../core/result/result.dart';
import '../domain/trip_create_repository.dart';
import '../domain/trip_input.dart';
import 'dto/trip_input_dto.dart';
import 'trip_create_api.dart';

/// Tạo chuyến trên `travel-backend`. Lỗi giữ nguyên `Failure` của `ApiClient` (`422` giữ `fieldErrors`).
class RemoteTripCreateRepository implements TripCreateRepository {
  const RemoteTripCreateRepository({required this._api});

  final TripCreateApi _api;

  @override
  Future<Result<CreatedTrip>> create(TripInput input, {required String idempotencyKey}) async {
    final result = await _api.createTrip(TripInputDto.fromDomain(input), idempotencyKey: idempotencyKey);
    return switch (result) {
      Ok(:final value) => Ok(value.toDomain()),
      Err(:final failure) => Err(failure),
    };
  }
}
