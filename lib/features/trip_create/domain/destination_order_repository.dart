import '../../../core/result/result.dart';
import 'destination_order.dart';

/// `GET /routing/destination-order` (route-api v0.2 §2.2). Mọi lỗi về `Failure`, không throw.
abstract interface class DestinationOrderRepository {
  Future<Result<DestinationOrder>> fetch(List<String> destinationIds, String intercityTransport);
}
