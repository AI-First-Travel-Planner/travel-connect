import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/destination_order.dart';

part 'destination_order_dto.freezed.dart';
part 'destination_order_dto.g.dart';

// DTO của `route-api.md` v0.3 §3.2, chỉ field app dùng. Field còn lại bị bỏ qua (rule 04).

@freezed
abstract class DestinationOrderDto with _$DestinationOrderDto {
  const factory DestinationOrderDto({
    required String status,
    List<String>? suggestedOrder,
    int? inputTotalTravelMinutes,
    int? suggestedTotalTravelMinutes,
    List<DestinationLegDto>? inputLegs,
    List<DestinationLegDto>? suggestedLegs,
  }) = _DestinationOrderDto;
  factory DestinationOrderDto.fromJson(Map<String, dynamic> json) => _$DestinationOrderDtoFromJson(json);
}

/// `DestinationLeg`: [travelMinutes] `null` là bảng chặng không có dòng này.
@freezed
abstract class DestinationLegDto with _$DestinationLegDto {
  const factory DestinationLegDto({String? fromDestinationId, String? toDestinationId, int? travelMinutes}) =
      _DestinationLegDto;
  factory DestinationLegDto.fromJson(Map<String, dynamic> json) => _$DestinationLegDtoFromJson(json);
}

extension DestinationOrderDtoMapper on DestinationOrderDto {
  /// Sai contract thì ném [FormatException], không dựng kết quả một phần (§6 luật 7).
  DestinationOrder toDomain(List<String> sentIds) {
    final inputLegMinutes = _legMinutes(inputLegs, sentIds);
    if (status == 'insufficient_data') return InsufficientDestinationOrder(inputLegMinutes: inputLegMinutes);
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
    return SuggestedDestinationOrder(
      suggestedOrder: order,
      inputMinutes: input,
      suggestedMinutes: best,
      inputLegMinutes: inputLegMinutes,
      suggestedLegMinutes: _legMinutes(suggestedLegs, order),
    );
  }

  /// Số phút theo từng cặp nơi liền nhau của [order]. Không khớp đủ mọi cặp thì `null`: số gán nhầm chặng tệ hơn không có số.
  static List<int?>? _legMinutes(List<DestinationLegDto>? legs, List<String> order) {
    if (legs == null || legs.length != order.length - 1) return null;
    for (final (i, leg) in legs.indexed) {
      if (leg.fromDestinationId != order[i] || leg.toDestinationId != order[i + 1]) return null;
    }
    return [for (final leg in legs) leg.travelMinutes];
  }
}
