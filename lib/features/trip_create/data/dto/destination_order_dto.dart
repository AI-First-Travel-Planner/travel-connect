import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/destination_order.dart';

part 'destination_order_dto.freezed.dart';
part 'destination_order_dto.g.dart';

// DTO của `route-api.md` v0.2 §3.2, chỉ field app dùng. Field còn lại bị bỏ qua (rule 04).

@freezed
abstract class DestinationOrderDto with _$DestinationOrderDto {
  const factory DestinationOrderDto({
    required String status,
    List<String>? suggestedOrder,
    int? inputTotalTravelMinutes,
    int? suggestedTotalTravelMinutes,
  }) = _DestinationOrderDto;
  factory DestinationOrderDto.fromJson(Map<String, dynamic> json) => _$DestinationOrderDtoFromJson(json);
}

extension DestinationOrderDtoMapper on DestinationOrderDto {
  /// Sai contract thì ném [FormatException], không dựng kết quả một phần (§6 luật 7).
  DestinationOrder toDomain(List<String> sentIds) {
    if (status == 'insufficient_data') return const InsufficientDestinationOrder();
    final order = suggestedOrder;
    final input = inputTotalTravelMinutes;
    final best = suggestedTotalTravelMinutes;
    if (status != 'suggested' || order == null || input == null || best == null) {
      throw const FormatException('destination-order sai contract');
    }
    // Cùng độ dài, đủ mọi `id` đã gửi (vốn không trùng) thì là hoán vị.
    if (order.length != sentIds.length || !order.toSet().containsAll(sentIds)) {
      throw const FormatException('suggestedOrder không phải hoán vị của danh sách đã gửi');
    }
    return SuggestedDestinationOrder(suggestedOrder: order, inputMinutes: input, suggestedMinutes: best);
  }
}
