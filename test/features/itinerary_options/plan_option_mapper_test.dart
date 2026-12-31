// TASK-022 · TC-05 → TC-07: `PlanOptionDto` (itinerary-api v0.11 §3.2, §3.8) → thẻ RD-62 (`PlanOption`).
// TASK-156 · TC-T156-1 → 4: tên thẻ theo `pace` (itinerary-api v0.14 §3.2).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/shared/trip_cost/domain/cost_estimate.dart';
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
  Map<String, dynamic> extra = const {},
}) => {
  ...extra,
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

const _sources = [
  {'name': 'Nguồn dữ liệu địa điểm', 'updatedAt': '2026-10-20T00:00:00Z'},
];

Map<String, dynamic> _group(String category, int? amount, String status, {bool top = false}) => {
  'category': category,
  'amountVnd': amount,
  'status': status,
  'basedOnTopChoice': top,
  'sources': category == 'parking' ? <Object?>[] : _sources,
};

Map<String, dynamic> _eatery(int rank, String name) => {
  'rank': rank,
  'isUsedForCost': rank == 1,
  'place': {
    'id': 'e-$name',
    'name': name,
    'price': {'amountVnd': 80000, 'status': 'known', 'unit': 'per_person'},
  },
  'distance': {'meters': null, 'status': 'unknown'},
};

/// Ví dụ §3.8 (sáu nhóm, tổng 6.237.000), ba quán ở ngày 1 gửi lệch thứ tự, chỗ ở của một điểm đến, ba ngày.
Map<String, dynamic> _stayOption({bool withExtras = true}) {
  final json = _option(cost: {'isIncomplete': true, 'notIncluded': ['attraction_tickets']});
  Map<String, dynamic> day(int index, {List<Object?> dining = const []}) => {
    'date': '2026-12-0$index',
    'dayIndex': index,
    'destinationId': 'dest-1',
    'activities': <Object?>[],
    if (withExtras) 'diningOptions': dining,
  };
  json['days'] = [
    day(1, dining: [_eatery(2, 'Quán B'), _eatery(1, 'Quán A'), _eatery(3, 'Quán C')]),
    day(2),
    day(3),
  ];
  json['calendarDays'] = 3;
  if (withExtras) {
    (json['costEstimate'] as Map<String, dynamic>)['categories'] = [
      _group('lodging', 2400000, 'known', top: true),
      _group('dining', 2160000, 'known', top: true),
      _group('attraction_tickets', 360000, 'partial'),
      _group('transport', 750000, 'known'),
      _group('parking', null, 'not_applicable'),
      _group('contingency', 567000, 'known'),
    ];
    json['lodgingOptions'] = [
      {
        'destinationId': 'dest-1',
        'choices': [
          {
            'rank': 1,
            'isUsedForCost': true,
            'place': {
              'id': 'l-1',
              'name': 'Khách sạn C',
              'price': {'amountVnd': 600000, 'status': 'known', 'unit': 'per_room_night'},
            },
            'distance': {'meters': null, 'status': 'unknown'},
          },
        ],
      },
    ];
  }
  return json;
}

PlanOption _map(Map<String, dynamic> json) => PlanOptionDto.fromJson(json).toPlanOption();

void main() {
  test('BUG-051: nơi trong kho địa điểm giữ `placeId`; nơi tự thêm, thiếu hoặc lạ `origin` thì không', () {
    PlanOption option(Map<String, Object?> origin) {
      final json = _option();
      final activity = _activity('a1', '08:30', '10:30', 'attraction', 'Bán đảo Sơn Trà');
      activity['place'] = <String, dynamic>{...activity['place'] as Map<String, dynamic>, ...origin};
      (json['days'] as List)[0]['activities'] = [activity];
      return PlanOptionDto.fromJson(json).toPlanOption();
    }

    String? placeId(Map<String, Object?> origin) => option(origin).days.first.stops.single.placeId;

    expect(placeId({'origin': 'catalog'}), 'p-a1');
    for (final origin in ['user_manual', 'user_pinned', 'lạ', null]) {
      expect(placeId({'origin': origin}), isNull, reason: '$origin');
    }
    expect(placeId({}), isNull);
  });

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

  // TASK-156 · tên thẻ theo nhịp đi (`pace`, itinerary-api v0.14 §3.2).
  group('TASK-156 tên theo pace', () {
    test('TC-T156-1: packed, balanced, relaxed → Khám phá nhiều, Vừa phải, Thong thả', () {
      expect(_map(_option(extra: {'pace': 'packed'})).name, 'Khám phá nhiều');
      expect(_map(_option(extra: {'pace': 'balanced'})).name, 'Vừa phải');
      expect(_map(_option(extra: {'pace': 'relaxed'})).name, 'Thong thả');
    });

    test('TC-T156-2: rank 2 với pace null, thiếu khoá, rỗng, viết hoa, lạ → Phương án 2', () {
      final cases = <Map<String, dynamic>>[
        {'pace': null},
        {},
        {'pace': ''},
        {'pace': 'PACKED'},
        {'pace': 'slow'},
      ];
      for (final extra in cases) {
        expect(_map(_option(rank: 2, extra: extra)).name, 'Phương án 2', reason: '$extra');
      }
    });

    test('TC-T156-3: pace là số → vẫn đọc được phương án, tên Phương án {rank}', () {
      final option = _map(_option(rank: 3, extra: {'pace': 5}));

      expect(option.name, 'Phương án 3');
      expect(option.rank, 3);
    });

    test('TC-T156-4: alternative, pace null → nhãn thay thế, tên Phương án 1', () {
      final option = _map(_option(kind: 'alternative', extra: {'pace': null}));

      expect(option.isAlternative, isTrue);
      expect(option.name, 'Phương án 1');
    });
  });

  // TASK-097
  test('TASK-097 TC-01: ví dụ §3.8 → tổng 6.237.000, sáu nhóm; chỗ ở ngày 1, 2, không có ở ngày 3; quán đúng hạng', () {
    final option = _map(_stayOption());

    final cost = option.costEstimate!;
    expect(cost.totalVnd, 6237000);
    expect(cost.budgetVnd, 10000000);
    expect(cost.groups.map((g) => g.category), [
      CostCategory.transport,
      CostCategory.lodging,
      CostCategory.dining,
      CostCategory.attractionTickets,
      CostCategory.parking,
      CostCategory.contingency,
    ]);
    expect(cost.groups.firstWhere((g) => g.category == CostCategory.attractionTickets).status, CostStatus.partial);
    expect(cost.groups.firstWhere((g) => g.category == CostCategory.lodging).amountVnd, 2400000);
    // Số trên thẻ RD-62 vẫn là số cũ.
    expect(option.estimatedCost, 6237000);

    expect(option.days, hasLength(3));
    expect(option.days[0].dining.map((c) => c.name), ['Quán A', 'Quán B', 'Quán C']);
    expect(option.days[1].dining, isEmpty);
    expect(option.days[0].lodging!.map((c) => c.name), ['Khách sạn C']);
    expect(option.days[1].lodging!.map((c) => c.name), ['Khách sạn C']);
    expect(option.days[2].lodging, isNull);
  });

  test('TASK-097 TC-02: thiếu categories, diningOptions, lodgingOptions → vẫn đọc được, tổng còn nguyên', () {
    final option = _map(_stayOption(withExtras: false));

    expect(option.estimatedCost, 6237000);
    expect(option.costEstimate!.totalVnd, 6237000);
    expect(option.costEstimate!.groups, isEmpty);
    expect(option.days.every((d) => d.dining.isEmpty), isTrue);
    // Chưa có lựa chọn thì "Chỗ ở: chưa xác định" (danh sách rỗng), riêng ngày cuối không có dòng.
    expect(option.days[0].lodging, isEmpty);
    expect(option.days[1].lodging, isEmpty);
    expect(option.days[2].lodging, isNull);
  });

  // Journal 2026-12-29-rd-63-gop-quan-cho-o.md AC-7, AC-8.
  test('đọc địa chỉ, toạ độ của nơi; thiếu thì rỗng và null', () {
    final json = _option();
    final first = ((json['days'] as List).first as Map)['activities'] as List;
    final place = (first.first as Map)['place'] as Map;
    expect(_map(json).days.first.stops.first.address, '');
    expect(_map(json).days.first.stops.first.position, isNull);

    place['address'] = ' 2 Đường 2 Tháng 9 ';
    place['coordinates'] = {'lat': 16.06, 'lng': 108.22};
    final stop = _map(json).days.first.stops.first;
    expect(stop.address, '2 Đường 2 Tháng 9');
    expect(stop.position, const MapLatLng(16.06, 108.22));
  });
}
