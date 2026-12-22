// TASK-022 · TC-05 → TC-07: `PlanOptionDto` (itinerary-api v0.11 §3.2, §3.8) → thẻ RD-62 (`PlanOption`).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/itinerary_options/data/dto/plan_option_dto.dart';
import 'package:travel_connect/features/itinerary_options/data/plan_option_mapper.dart';

Map<String, dynamic> _activity(String id, String start, String end, String type, String name, {int? price}) => {
  'id': id,
  'date': '2026-12-01',
  'startTime': start,
  'endTime': end,
  'place': {
    'id': 'p-$id',
    'type': type,
    'name': name,
    'price': {'amountVnd': price, 'status': price == null ? 'unknown' : 'known'},
  },
  'isPinned': id == 'a2',
  'isManuallyEdited': false,
  'warnings': <Object?>[],
};

Map<String, dynamic> _option({
  int rank = 1,
  String kind = 'valid',
  List<Map<String, dynamic>> violations = const [],
  int calendarDays = 3,
  Map<String, dynamic> cost = const {},
}) => {
  'id': 'o-$rank',
  'jobId': 'j-1',
  'rank': rank,
  'kind': kind,
  'violations': violations,
  'calendarDays': calendarDays,
  'days': [
    {
      'date': '2026-12-01',
      'dayIndex': 1,
      'activities': [
        _activity('a1', '08:30', '10:30', 'attraction', 'Bán đảo Sơn Trà'),
        _activity('a2', '11:00', '12:00', 'dining', 'Quán A', price: 80000),
      ],
    },
    {
      'date': '2026-12-02',
      'dayIndex': 2,
      'activities': [_activity('a3', '14:00', '17:30', 'lodging', 'Khách sạn C', price: 600000)],
    },
  ],
  'costEstimate': {
    'totalVnd': 6237000,
    'budgetVnd': 10000000,
    'isOverBudget': false,
    'overBudgetVnd': 0,
    'isIncomplete': false,
    'excludesIntercityTransport': false,
    'notIncluded': <String>[],
    'travelerCountUsed': 3,
    'isTravelerCountAssumed': false,
    ...cost,
  },
};

PlanOption _map(Map<String, dynamic> json) => PlanOptionDto.fromJson(json).toPlanOption();

void main() {
  test('TC-05: ví dụ §3.8 → tổng 6.237.000, cho 3 người, chưa gồm vé tham quan; tên theo rank', () {
    final option = _map(_option(rank: 2, cost: {'isIncomplete': true, 'notIncluded': ['attraction_tickets']}));

    expect(option.name, 'Phương án 2');
    expect(option.rank, 2);
    expect(option.serverId, 'o-2');
    expect(option.jobId, 'j-1');
    expect(option.estimatedCost, 6237000);
    expect(option.who, 'cho 3 người');
    expect(option.missing, ['vé tham quan']);
    expect(option.incomplete, isTrue);
    expect(option.overBudget, isFalse);
    expect(option.isAlternative, isFalse);
  });

  test('TC-06: tạm tính 1 người, chưa gồm liên tỉnh, vượt ngân sách 500.000', () {
    final option = _map(_option(cost: {
      'travelerCountUsed': 1,
      'isTravelerCountAssumed': true,
      'isIncomplete': true,
      'excludesIntercityTransport': true,
      'isOverBudget': true,
      'overBudgetVnd': 500000,
      'notIncluded': ['transport', 'lodging', 'dining', 'parking', 'contingency'],
    }));

    expect(option.who, 'Tạm tính 1 người');
    expect(option.travelerCountAssumed, isTrue);
    expect(option.excludesIntercity, isTrue);
    expect(option.incomplete, isTrue);
    expect(option.overBudget, isTrue);
    expect(option.overBudgetVnd, 500000);
    expect(option.missing, ['di chuyển', 'nơi ở', 'ăn uống', 'gửi xe', 'dự phòng']);
  });

  test('TC-07: 08:30–10:30 → time 510, length 120; giá null giữ null; loại theo place.type; ghim theo isPinned', () {
    final option = _map(_option());

    expect(option.days, hasLength(2));
    expect(option.days.first.date, DateTime(2026, 12, 1));
    final stops = option.days.first.stops;
    expect(stops.map((s) => s.name), ['Bán đảo Sơn Trà', 'Quán A']);
    expect(stops.first.time, 510);
    expect(stops.first.length, 120);
    expect(stops.first.entryFee, isNull);
    expect(stops.first.kind, StopKind.spot);
    expect(stops.first.pinned, isFalse);
    expect(stops[1].kind, StopKind.eat);
    expect(stops[1].entryFee, 80000);
    expect(stops[1].pinned, isTrue);
    expect(option.days[1].stops.single.kind, StopKind.bed);
    expect(option.days[1].stops.single.length, 210);
    // id cục bộ không trùng trong cả phương án (§11 A2).
    final ids = [for (final d in option.days) ...d.stops.map((s) => s.id)];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('Phương án thay thế: vi phạm gắn ngày và tên địa điểm theo activityId', () {
    final option = _map(_option(kind: 'alternative', violations: [
      {'activityId': 'a3', 'type': 'outside_opening_hours'},
      {'activityId': 'a1', 'type': 'time_overlap'},
    ]));

    expect(option.isAlternative, isTrue);
    expect(option.violations, hasLength(2));
    expect(option.violations.first.dayIndex, 2);
    expect(option.violations.first.placeName, 'Khách sạn C');
    expect(option.violations.first.type, PlanViolationType.outsideOpeningHours);
    expect(option.violations[1].dayIndex, 1);
    expect(option.violations[1].type, PlanViolationType.timeOverlap);
  });

  test('Kind lạ → coi như hợp lệ; loại vi phạm lạ → unknown, không làm hỏng phương án', () {
    final option = _map(_option(kind: 'future_kind', violations: [
      {'activityId': 'missing', 'type': 'new_type'},
    ]));

    expect(option.isAlternative, isFalse);
    expect(option.violations.single.type, PlanViolationType.unknown);
    expect(option.violations.single.placeName, isNull);
  });
}
