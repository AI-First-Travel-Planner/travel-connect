import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/destination_order.dart';
import '../domain/destination_order_repository.dart';
import 'destination_order_api.dart';
import 'dto/destination_order_dto.dart';

/// Thứ tự điểm đến từ `travel-backend`. Lỗi giữ nguyên `Failure` của `ApiClient`.
class RemoteDestinationOrderRepository implements DestinationOrderRepository {
  const RemoteDestinationOrderRepository({required this._api});

  final DestinationOrderApi _api;

  @override
  Future<Result<DestinationOrder>> fetch(List<String> destinationIds, String intercityTransport) async {
    switch (await _api.getOrder(destinationIds, intercityTransport)) {
      case Ok(:final value):
        try {
          return Ok(value.toDomain(destinationIds));
        } on FormatException {
          return const Err(ServerFailure());
        }
      case Err(:final failure):
        return Err(failure);
    }
  }
}
