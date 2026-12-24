import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/destination_order_dto.dart';

/// Đường dẫn đề xuất thứ tự điểm đến (route-api v0.2 §2.2).
abstract final class DestinationOrderApiPaths {
  static const destinationOrder = '/api/app/v1/routing/destination-order';
}

/// Client HTTP typed cho `GET /api/app/v1/routing/destination-order`. Chỉ đọc nên không có `Idempotency-Key`.
class DestinationOrderApi {
  const DestinationOrderApi(this._client);

  final ApiClient _client;

  Future<Result<DestinationOrderDto>> getOrder(List<String> destinationIds, String intercityTransport) => _client.get(
    DestinationOrderApiPaths.destinationOrder,
    query: {'destinationIds': destinationIds.join(','), 'intercityTransport': intercityTransport},
    parse: (data) => DestinationOrderDto.fromJson(data! as Map<String, dynamic>),
  );
}
