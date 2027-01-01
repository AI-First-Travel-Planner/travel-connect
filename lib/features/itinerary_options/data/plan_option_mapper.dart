import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/shared/stay_choices/data/stay_choices_mapper.dart';
import '../../../core/shared/trip_cost/data/cost_estimate_mapper.dart';
import 'dto/plan_option_dto.dart';

/// `PlanOptionDto` (itinerary-api v0.11 §3.2) → thẻ RD-62 (TASK-022 FR-T022-2, FR-T022-3, §6), chi phí chi tiết
/// RD-64, quán ăn và chỗ ở của RD-63e (TASK-097 FR-T097-1).
extension PlanOptionDtoMapper on PlanOptionDto {
  PlanOption toPlanOption() {
    var nextId = 0;
    final placeByActivity = <String, ({int dayIndex, String name})>{};
    final planDays = <PlanDay>[];
    final lodging = lodgingByDestination(lodgingOptions);
    for (final day in days) {
      final stops = <Stop>[];
      for (final activity in day.activities) {
        placeByActivity[activity.id] = (dayIndex: day.dayIndex, name: activity.place.name);
        final start = _minutes(activity.startTime);
        stops.add(Stop(
          // Số cục bộ, chỉ sống trong bộ nhớ tới TASK-023 (§11 A2).
          id: ++nextId,
          name: activity.place.name,
          time: start,
          length: (_minutes(activity.endTime) - start).clamp(0, 24 * 60),
          kind: _kind(activity.place.type),
          // Rỗng thì thẻ ghi tên thành phố.
          address: placeAddress(activity.place.address) ?? '',
          position: placePosition(activity.place.coordinates),
          placeId: activity.place.origin == 'catalog' ? activity.place.id : null,
          pinned: activity.isPinned,
          entryFee: activity.place.price?.amountVnd,
        ));
      }
      final destinationId = day.destinationId;
      planDays.add(PlanDay(
        date: DateTime.parse(day.date),
        destinationId: destinationId,
        stops: stops,
        dining: stayChoices(day.diningOptions),
        // Ngày cuối không ngủ lại (TASK-096 FR-T096-3); điểm đến chưa có lựa chọn thì rỗng = "chưa xác định".
        lodging: identical(day, days.last) ? null : lodging[destinationId] ?? const [],
      ));
    }

    final cost = costEstimate;
    return PlanOption(
      name: _name(pace, rank),
      summary: '',
      estimatedCost: cost.totalVnd,
      who: cost.isTravelerCountAssumed ? 'Tạm tính 1 người' : 'cho ${cost.travelerCountUsed} người',
      days: planDays,
      overBudget: cost.isOverBudget,
      missing: [for (final category in cost.notIncluded) ?_categoryLabels[category]],
      serverId: id,
      jobId: jobId,
      rank: rank,
      isAlternative: kind == 'alternative',
      violations: [
        for (final v in violations)
          PlanViolation(
            type: _violation(v.type),
            dayIndex: placeByActivity[v.activityId]?.dayIndex,
            placeName: placeByActivity[v.activityId]?.name,
          ),
      ],
      overBudgetVnd: cost.isOverBudget ? cost.overBudgetVnd : null,
      travelerCountAssumed: cost.isTravelerCountAssumed,
      excludesIntercity: cost.excludesIntercityTransport,
      incomplete: cost.isIncomplete,
      costEstimate: cost.toDomain(),
    );
  }
}

/// Chữ nhóm chi phí theo MASTER `CostSummary` (§6). Nhóm lạ bỏ qua, không hiện mã.
const _categoryLabels = {
  'transport': 'di chuyển',
  'lodging': 'nơi ở',
  'dining': 'ăn uống',
  'attraction_tickets': 'vé tham quan',
  'parking': 'gửi xe',
  'contingency': 'dự phòng',
};

/// Tên thẻ theo nhịp đi (TASK-156 FR-T156-2); `null`, rỗng, viết hoa hay giá trị lạ thì đánh số theo `rank`.
String _name(String? pace, int rank) => switch (pace) {
  'packed' => L10n.optionsPacePacked,
  'balanced' => L10n.optionsPaceBalanced,
  'relaxed' => L10n.optionsPaceRelaxed,
  _ => L10n.optionsRankName(rank),
};

StopKind _kind(String type) => switch (type) {
  'dining' => StopKind.eat,
  'lodging' => StopKind.bed,
  _ => StopKind.spot,
};

PlanViolationType _violation(String type) => switch (type) {
  'outside_opening_hours' => PlanViolationType.outsideOpeningHours,
  'time_overlap' => PlanViolationType.timeOverlap,
  _ => PlanViolationType.unknown,
};

/// `HH:mm` → phút sau nửa đêm.
int _minutes(String hhmm) {
  final parts = hhmm.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}
