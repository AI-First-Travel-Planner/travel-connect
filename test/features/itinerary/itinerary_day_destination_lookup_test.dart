// TASK-161 · TC-T161-2: điểm đến của một ngày trong lịch trình (FR-T161-1).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/state/day_destination_provider.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_day_destination_lookup.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';

class _Itineraries extends Fake implements ItineraryRepository {
  _Itineraries(this.result);

  final Result<Itinerary> result;
  final loaded = <String>[];

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loaded.add(tripId);
    return result;
  }
}

ItineraryDay _day(int day, String destinationId) => ItineraryDay(
      date: DateTime(2026, 12, day),
      dayIndex: day - 27,
      destinationId: destinationId,
      activities: const [],
      legs: const [],
    );

void main() {
  final itinerary = Itinerary(tripId: 't1', version: 1, days: [_day(28, 'd1'), _day(29, 'd2'), _day(30, 'd3')]);

  test('TC-T161-2: ngày trong lịch trả điểm đến của ngày đó, bỏ qua giờ và múi giờ của mốc truyền vào', () async {
    final repo = _Itineraries(Ok(itinerary));

    final result = await ItineraryDayDestinationLookup(repo).destinationOn('t1', DateTime.utc(2026, 12, 29, 23, 30));

    expect((result as Ok<String?>).value, 'd2');
    expect(repo.loaded, ['t1']);
  });

  test('TC-T161-2: ngày ngoài lịch trả null', () async {
    final result = await ItineraryDayDestinationLookup(_Itineraries(Ok(itinerary))).destinationOn('t1', DateTime(2026, 12, 31));

    expect((result as Ok<String?>).value, isNull);
  });

  test('lịch lỗi thì giữ nguyên lỗi', () async {
    const failure = ApiFailure(code: 'ITINERARY_NOT_FOUND');
    final result =
        await ItineraryDayDestinationLookup(_Itineraries(const Err(failure))).destinationOn('t1', DateTime(2026, 12, 29));

    expect((result as Err).failure, same(failure));
  });

  for (final (name, overrides) in [('bản thật', remoteOverrides), ('bản dev', devOverrides)]) {
    test('FR-T161-1: $name đọc lịch trình thật', () {
      final container = ProviderContainer(overrides: overrides);
      addTearDown(container.dispose);

      expect(container.read(dayDestinationLookupProvider), isA<ItineraryDayDestinationLookup>());
    });
  }
}
