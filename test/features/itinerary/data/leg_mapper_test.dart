// TASK-030 · TC-21: đọc đủ chặng của `Day.legs[]` (`itinerary-api.md` §3.6): thời gian, chi phí, cờ ước tính.
// `status` khác `known`, hoặc vắng cả khối, thì giá trị là `null` chứ không phải 0 (BR-01).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/features/itinerary/data/dto/itinerary_dto.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';

ItineraryLeg _read(Map<String, Object?> values) => LegDto.fromJson({
  'id': '01900000-0000-7000-8000-0000000c0001',
  'scope': 'intracity',
  'fromActivityId': 'a-1',
  'toActivityId': 'a-2',
  'transportMode': 'taxi_ride_hailing',
  'routeStatus': 'available',
  ...values,
}).toDomain();

void main() {
  test('TC-21: chặng đủ số', () {
    final leg = _read({
      'duration': {'minutes': 25, 'status': 'known'},
      'distance': {'meters': 11800, 'status': 'known'},
      'cost': {'amountVnd': 150000, 'status': 'known'},
      'source': {'name': 'x', 'isEstimate': true, 'updatedAt': '2026-12-20T07:05:30Z'},
    });

    expect((leg.durationMinutes, leg.distanceMeters, leg.costVnd, leg.isEstimate), (25, 11800, 150000, true));
  });

  test('TC-21: cả ba unknown → null', () {
    final leg = _read({
      'duration': {'minutes': null, 'status': 'unknown'},
      'distance': {'meters': null, 'status': 'unknown'},
      'cost': {'amountVnd': null, 'status': 'unknown'},
    });

    expect((leg.durationMinutes, leg.distanceMeters, leg.costVnd), (null, null, null));
  });

  test('TC-21: status unknown mà vẫn có số → null, không lấy số', () {
    final leg = _read({
      'duration': {'minutes': 25, 'status': 'unknown'},
      'distance': {'meters': 11800, 'status': 'unknown'},
      'cost': {'amountVnd': 0, 'status': 'unknown'},
    });

    expect((leg.durationMinutes, leg.distanceMeters, leg.costVnd), (null, null, null));
  });

  test('TC-21: vắng duration, cost, source → null, isEstimate false, không ném lỗi', () {
    final leg = _read(const {});

    expect((leg.durationMinutes, leg.costVnd, leg.isEstimate), (null, null, false));
  });

  test('biết và bằng 0 giữ là 0', () {
    final leg = _read({
      'duration': {'minutes': 0, 'status': 'known'},
      'cost': {'amountVnd': 0, 'status': 'known'},
    });

    expect((leg.durationMinutes, leg.costVnd), (0, 0));
  });

  test('chiều ngược itineraryToDto giữ thời gian, chi phí, cờ ước tính', () {
    const leg = ItineraryLeg(
      id: 'l',
      fromActivityId: 'a-1',
      toActivityId: 'a-2',
      durationMinutes: 25,
      isEstimate: true,
    );
    final day = ItineraryDay(
      date: DateTime(2026, 12, 25),
      dayIndex: 1,
      destinationId: 'd',
      activities: const [],
      legs: const [leg],
    );

    final back = itineraryToDto(Itinerary(tripId: 't', version: 1, days: [day])).days.single.legs.single.toDomain();

    expect((back.durationMinutes, back.costVnd, back.isEstimate), (25, null, true));
  });
}
