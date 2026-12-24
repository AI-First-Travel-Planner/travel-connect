// TASK-095 · TC-01, TC-02: đọc `Itinerary.costEstimate` theo `itinerary-api.md` §3.8.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/trip_cost/domain/cost_estimate.dart';
import 'package:travel_connect/features/itinerary/data/dto/itinerary_dto.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';

/// Ví dụ nguyên văn của contract §3.8.
const _contractExample = '''
{
  "isEstimate": true,
  "totalVnd": 6237000, "budgetVnd": 10000000,
  "isOverBudget": false, "overBudgetVnd": 0,
  "isIncomplete": true, "excludesIntercityTransport": false, "notIncluded": ["attraction_tickets"],
  "travelerCountUsed": 3, "isTravelerCountAssumed": false,
  "categories": [
    { "category": "lodging", "amountVnd": 2400000, "status": "known", "basedOnTopChoice": true,
      "sources": [ { "name": "Nguồn dữ liệu địa điểm", "updatedAt": "2026-10-20T00:00:00Z" } ] },
    { "category": "dining", "amountVnd": 2160000, "status": "known", "basedOnTopChoice": true,
      "sources": [ { "name": "Nguồn dữ liệu địa điểm", "updatedAt": "2026-10-20T00:00:00Z" } ] },
    { "category": "attraction_tickets", "amountVnd": 360000, "status": "partial", "basedOnTopChoice": false,
      "sources": [ { "name": "Nguồn dữ liệu địa điểm", "updatedAt": "2026-10-20T00:00:00Z" } ] },
    { "category": "transport", "amountVnd": 750000, "status": "known", "basedOnTopChoice": false,
      "sources": [ { "name": "Dịch vụ tuyến đường", "updatedAt": null } ] },
    { "category": "parking", "amountVnd": null, "status": "not_applicable", "basedOnTopChoice": false, "sources": [] },
    { "category": "contingency", "amountVnd": 567000, "status": "known", "basedOnTopChoice": false, "sources": [] }
  ],
  "calculatedAt": "2026-10-26T07:05:30Z"
}
''';

Map<String, dynamic> _cost() => jsonDecode(_contractExample) as Map<String, dynamic>;

Itinerary _read(Map<String, dynamic> extra) => ItineraryDto.fromJson({
  'tripId': 't-1',
  'version': 3,
  'days': [
    {'date': '2026-12-01', 'dayIndex': 1, 'destinationId': 'd-1'},
  ],
  ...extra,
}).toDomain();

CostGroup _group(CostEstimate cost, CostCategory category) => cost.groups.singleWhere((g) => g.category == category);

void main() {
  test('TC-01: ví dụ contract §3.8 đủ sáu nhóm, đúng số', () {
    final cost = _read({'costEstimate': _cost()}).costEstimate!;

    expect(cost.totalVnd, 6237000);
    expect(cost.budgetVnd, 10000000);
    expect(cost.isOverBudget, isFalse);
    expect(cost.overBudgetVnd, 0);
    expect(cost.isIncomplete, isTrue);
    expect(cost.excludesIntercityTransport, isFalse);
    expect(cost.travelerCountUsed, 3);
    expect(cost.isTravelerCountAssumed, isFalse);
    expect(
      {for (final g in cost.groups) g.category: (g.amountVnd, g.status, g.basedOnTopChoice)},
      {
        CostCategory.transport: (750000, CostStatus.known, false),
        CostCategory.lodging: (2400000, CostStatus.known, true),
        CostCategory.dining: (2160000, CostStatus.known, true),
        CostCategory.attractionTickets: (360000, CostStatus.partial, false),
        CostCategory.parking: (null, CostStatus.notApplicable, false),
        CostCategory.contingency: (567000, CostStatus.known, false),
      },
    );
    final route = _group(cost, CostCategory.transport).sources.single;
    expect(route.name, 'Dịch vụ tuyến đường');
    expect(route.updatedAt, isNull);
    expect(_group(cost, CostCategory.lodging).sources.single.updatedAt, DateTime.utc(2026, 10, 20));
  });

  test('TC-01: nhóm xếp theo thứ tự cố định của RD-64, không theo thứ tự máy chủ', () {
    final cost = _read({'costEstimate': _cost()}).costEstimate!;

    expect(cost.groups.map((g) => g.category), CostCategory.values);
  });

  for (final (name, extra) in <(String, Map<String, dynamic>)>[
    ('không có khoá', {}),
    ('null', {'costEstimate': null}),
  ]) {
    test('TC-02: costEstimate $name: lịch vẫn đọc được, chi phí chưa có', () {
      final itinerary = _read(extra);

      expect(itinerary.days, hasLength(1));
      expect(itinerary.costEstimate, isNull);
    });
  }

  test('TC-02: bỏ nhóm lạ, giữ các nhóm khác', () {
    final json = _cost();
    (json['categories'] as List).add({'category': 'souvenir', 'amountVnd': 1000, 'status': 'known'});

    expect(_read({'costEstimate': json}).costEstimate!.groups, hasLength(6));
  });

  test('TC-02: status lạ coi như unknown', () {
    final json = _cost();
    ((json['categories'] as List).first as Map<String, dynamic>)['status'] = 'later';

    final cost = _read({'costEstimate': json}).costEstimate!;
    expect(_group(cost, CostCategory.lodging).status, CostStatus.unknown);
  });

  test('copyWith của lịch giữ chi phí', () {
    final itinerary = _read({'costEstimate': _cost()});

    expect(itinerary.copyWith(version: 9).costEstimate, same(itinerary.costEstimate));
  });
}
