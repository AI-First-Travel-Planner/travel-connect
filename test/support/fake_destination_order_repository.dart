// TASK-083: repository thứ tự điểm đến giả, chỉ dùng cho test. Ghi lại từng lần gọi.

import 'dart:async';

import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/trip_create/domain/destination_order.dart';
import 'package:travel_connect/features/trip_create/domain/destination_order_repository.dart';

typedef OrderHandler = FutureOr<Result<DestinationOrder>> Function(List<String> ids, String transport);

/// Máy chủ trả `suggested`. Bỏ trống [order] là thứ tự đang gửi đã tốt nhất.
Result<DestinationOrder> suggested(List<String> order, {int input = 120, int? best}) =>
    Ok(SuggestedDestinationOrder(suggestedOrder: order, inputMinutes: input, suggestedMinutes: best ?? input));

Result<DestinationOrder> insufficient() => const Ok(InsufficientDestinationOrder());

class FakeDestinationOrderRepository implements DestinationOrderRepository {
  FakeDestinationOrderRepository([this.handler]);

  /// Bỏ trống thì trả đúng thứ tự đã gửi, tổng 120 phút.
  OrderHandler? handler;
  final calls = <({List<String> ids, String transport})>[];

  @override
  Future<Result<DestinationOrder>> fetch(List<String> destinationIds, String intercityTransport) async {
    calls.add((ids: List.of(destinationIds), transport: intercityTransport));
    return await (handler?.call(destinationIds, intercityTransport) ?? suggested(destinationIds));
  }
}
