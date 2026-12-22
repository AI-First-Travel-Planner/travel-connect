import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/shared/trip_expense/data/dto/expense_dto.dart';
import 'package:travel_connect/core/shared/trip_expense/data/expense_mapper.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';
import 'package:travel_connect/core/shared/trip_list/data/dto/trip_manage_dto.dart';
import 'package:travel_connect/features/itinerary/data/dto/itinerary_dto.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FixtureLoader(rootBundle, Duration.zero);
  Future<Map<String, dynamic>> read(String name) async =>
      (await loader.load('trip/$name')) as Map<String, dynamic>;
  test('RD-11 đọc đủ ba nhóm và giữ null ở dòng chờ duyệt', () async {
    final raw = await read('trips_user_a');
    final page = TripListEnvelopeDto.fromJson(raw).toDomain();
    expect(page.items, hasLength(3));
    expect(page.counts, (ongoing: 1, upcoming: 1, past: 1));
    expect(page.items.first.nextActivity?.placeName, 'Quán Bà Dưỡng');
    expect(page.items.first.coverImageUrl, isNotNull);
    final pending = TripListEnvelopeDto.fromJson(await read('trips_pending'))
        .toDomain()
        .items
        .single;
    expect(pending.isPending, isTrue);
    expect(pending.phase, isNull);
    expect(pending.title, isNull);
    expect(pending.nextActivity, isNull);
    expect(pending.membership.ownerDisplayName, isNotEmpty);
    final row = raw['data'][0] as Map<String, dynamic>;
    row.addAll({
      'phase': 'archived',
      'scheduleStatus': 'weird',
      'newField': 42,
    });
    final unknown = TripSummaryDto.fromJson(row).toDomain();
    expect(unknown.phase?.name, 'unknown');
    expect(unknown.scheduleStatus?.name, 'unknown');
    final preview = TripDeletionPreviewDto.fromJson(
      (await read('deletion_preview'))['data'],
    ).toDomain();
    expect(preview.otherMemberCount, 2);
    expect(preview.tripId, page.items.first.id);
    final d = preview.willDelete;
    expect(
      [
        d.activityCount,
        d.expenseCount,
        d.memoryCount,
        d.noteCount,
        d.pollCount,
      ],
      [12, 4, 6, 3, 1],
    );
  });

  // TASK-028 · TC-01: lịch mẫu đi qua DTO + mapper; field lạ bỏ, enum lạ thành "chưa xác định", thiếu giữ là thiếu.
  test('RD-57 đọc lịch mẫu itinerary.md §2.1, chịu được field và enum lạ', () async {
    final raw = (await loader.load('itinerary/itinerary_trip_b0001')) as Map<String, dynamic>;
    final data = raw['data'] as Map<String, dynamic>;
    final it = ItineraryDto.fromJson(data).toDomain();
    expect(it.tripId, '01900000-0000-7000-8000-0000000b0001');
    expect(it.days.map((d) => d.activities.length), [3, 0, 1]);
    final quan = it.find('01900000-0000-7000-8000-0000000a1004')!.activity;
    expect(quan.place.openingHours.status, DataStatus.unknown);
    expect(quan.place.openingHours.weekly, isNull);
    expect(quan.place.rating, 4.4);
    expect(quan.place.price.amountVnd, 45000);
    final cham = it.find('01900000-0000-7000-8000-0000000a1002')!.activity;
    expect(cham.warnings.single.suggestedStartTime, 630);
    expect(it.days.first.legs.first.transportMode, TransportMode.motorbike);
    expect(it.days.first.legs.last.transportMode, isNull);

    final day = (data['days'] as List).first as Map<String, dynamic>;
    final act = Map<String, dynamic>.of((day['activities'] as List).first as Map<String, dynamic>);
    final place = Map<String, dynamic>.of(act['place'] as Map<String, dynamic>)
      ..['rating'] = null
      ..['ratingCount'] = null
      ..['type'] = 'spaceship';
    act
      ..['kind'] = 'cruise'
      ..['newField'] = 42
      ..['place'] = place
      ..['warnings'] = [
        {'type': 'weather_alert', 'relatedActivityId': null, 'suggestedStartTime': null},
      ];
    final odd = ActivityDto.fromJson(act).toDomain();
    expect(odd.kind, ActivityKind.unknown);
    expect(odd.place.type, ActivityKind.unknown);
    expect(odd.place.rating, isNull);
    expect(odd.place.ratingCount, isNull);
    expect(odd.warnings.single.type, WarningType.unknown);
  });

  test('TC-01 (TASK-029) · nơi dự phòng và khoản chi mẫu qua DTO + mapper, chịu được field và category lạ', () async {
    final places = (await loader.load('itinerary/places_trip_b0001')) as Map<String, dynamic>;
    final rows = places['data'] as List;
    final candidates = [
      for (final row in rows) PlaceSearchResultDto.fromJson(row as Map<String, dynamic>).toDomain(),
    ];
    expect(candidates.nonNulls, hasLength(rows.length));
    expect(candidates.where((c) => c!.kind == ActivityKind.attraction).length, greaterThanOrEqualTo(4));
    expect(candidates.where((c) => c!.kind == ActivityKind.dining).length, greaterThanOrEqualTo(2));
    expect(candidates.any((c) => c!.place.rating == null), isTrue);
    final oddPlace = Map<String, dynamic>.of(rows.first as Map<String, dynamic>)..['newField'] = true;
    expect(PlaceSearchResultDto.fromJson(oddPlace).toDomain()?.place.name, 'Chùa Cầu');
    expect(PlaceSearchResultDto.fromJson({'kind': 'tour', 'place': null, 'tour': {}}).toDomain(), isNull);

    final expenses = (await loader.load('expense/expenses_trip_b0001')) as Map<String, dynamic>;
    final row = (expenses['data'] as List).single as Map<String, dynamic>;
    final expense = ExpenseDto.fromJson(row).toDomain();
    expect(expense.amountVnd, 450000);
    expect(expense.category, ExpenseCategory.food);
    expect(expense.description, 'Bữa tối Quán Bà Dưỡng');
    expect(expense.activityId, '01900000-0000-7000-8000-0000000a1004');
    final odd = Map<String, dynamic>.of(row)
      ..['category'] = 'souvenir'
      ..['newField'] = 1;
    expect(ExpenseDto.fromJson(odd).toDomain().category, ExpenseCategory.other);
  });
}
