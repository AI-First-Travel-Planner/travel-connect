// TASK-083: repository thứ tự điểm đến giả, chỉ dùng cho test. Ghi lại từng lần gọi.

import 'dart:async';

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/trip_create/domain/destination_order.dart';
import 'package:travel_connect/features/trip_create/domain/destination_order_repository.dart';

typedef OrderHandler = FutureOr<Result<DestinationOrder>> Function(List<String> ids, String transport);

/// Máy chủ trả `suggested`. Bỏ trống [order] là thứ tự đang gửi đã tốt nhất. [inputLegs], [bestLegs] là số phút từng
/// chặng (route-api v0.3); bỏ trống là phản hồi không có chặng.
Result<DestinationOrder> suggested(
  List<String> order, {
  int input = 120,
  int? best,
  List<int?>? inputLegs,
  List<int?>? bestLegs,
}) => Ok(
  SuggestedDestinationOrder(
    suggestedOrder: order,
    inputMinutes: input,
    suggestedMinutes: best ?? input,
    inputLegMinutes: inputLegs,
    suggestedLegMinutes: bestLegs,
  ),
);

Result<DestinationOrder> insufficient({List<int?>? inputLegs}) =>
    Ok(InsufficientDestinationOrder(inputLegMinutes: inputLegs));

class FakeDestinationOrderRepository implements DestinationOrderRepository {
  FakeDestinationOrderRepository([this.handler]);

  /// Bỏ trống thì trả đúng thứ tự đã gửi, tổng 120 phút.
  OrderHandler? handler;
  final calls = <({List<String> ids, String transport})>[];

  @override
  Future<Result<DestinationOrder>> fetch(List<String> destinationIds, String intercityTransport) {
    calls.add((ids: List.of(destinationIds), transport: intercityTransport));
    final answer = handler?.call(destinationIds, intercityTransport) ?? suggested(destinationIds);
    // Kết quả có sẵn thì trả đồng bộ như danh mục ở `_host`: test cũ kiểm màn ngay khung hình đầu, không pump.
    return answer is Future<Result<DestinationOrder>> ? answer : SynchronousFuture(answer);
  }
}
