// TASK-026 · TC-01: đọc `Trip` (trip-api v0.2 §3.4) của `GET /trip/trips/{id}`.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/features/trip_create/data/dto/trip_detail_dto.dart';
import 'package:travel_connect/features/trip_create/domain/trip_patch_builder.dart';

/// Ví dụ §3.4, thêm một field lạ, một `interests` lạ, một phương tiện lạ và đảo thứ tự hai nơi.
const _json = {
  'id': '01900000-0000-7000-8000-0000000b0001',
  'version': 4,
  'destinations': [
    {'destinationId': '01900000-0000-7000-8000-000000000003', 'name': 'Hội An', 'order': 2},
    {'destinationId': '01900000-0000-7000-8000-000000000002', 'name': 'Đà Nẵng', 'order': 1},
  ],
  'startDate': '2026-12-01',
  'endDate': '2026-12-04',
  'calendarDays': 4,
  'timezone': 'Asia/Ho_Chi_Minh',
  'budgetVnd': 10000000,
  'departureTime': null,
  'returnTime': '18:00',
  'travelerCount': 3,
  'interests': ['food', 'skydiving', 'culture_history'],
  'preferredTransport': 'hovercraft',
  'intercityTransport': 'train',
  'hasItinerary': true,
  'itineraryMismatch': true,
  'itineraryMismatchReasons': ['dates_changed'],
  'planning': {'jobId': '01900000-0000-7000-8000-0000000c0002', 'jobStatus': 'running', 'optionsPending': false},
  'createdAt': '2026-10-26T07:00:00Z',
  'updatedAt': '2026-10-27T09:12:00Z',
  'fieldFromTheFuture': true,
};

void main() {
  test('TC-01 · version, điểm đến theo order, planning; field lạ và giá trị enum lạ bị bỏ', () {
    final trip = TripDetailDto.fromJson(_json).toDomain();

    expect(trip.id, '01900000-0000-7000-8000-0000000b0001');
    expect(trip.version, 4);
    expect(trip.destinations.map((d) => d.name), ['Đà Nẵng', 'Hội An']);
    expect(trip.destinations.first.destinationId, '01900000-0000-7000-8000-000000000002');
    expect(trip.startDate, DateTime(2026, 12, 1));
    expect(trip.endDate, DateTime(2026, 12, 4));
    expect(trip.budgetVnd, 10000000);
    expect(trip.travelerCount, 3);
    expect(trip.interests, ['food', 'culture_history']);
    expect(trip.preferredTransport, isNull);
    expect(trip.intercityTransport, 'train');
    expect(trip.hasItinerary, isTrue);
    expect(trip.itineraryMismatch, isTrue);
    expect(trip.planning?.jobStatus, 'running');
    expect(trip.planning?.jobId, '01900000-0000-7000-8000-0000000c0002');
    expect(trip.planning?.optionsPending, isFalse);
  });

  test('TASK-037 · myRole: đọc vai trò; vắng là Trưởng nhóm; giá trị lạ là không rõ', () {
    expect(TripDetailDto.fromJson(_json).toDomain().myRole, TripRole.owner);
    expect(TripDetailDto.fromJson({..._json, 'myRole': 'viewer'}).toDomain().myRole, TripRole.viewer);
    expect(TripDetailDto.fromJson({..._json, 'myRole': 'guide'}).toDomain().myRole, TripRole.unknown);
  });

  test('TASK-099 TC-12 · departureTime null, returnTime 18:00', () {
    final trip = TripDetailDto.fromJson(_json).toDomain();
    expect((trip.goTime, trip.backTime), (null, 1080));
  });

  for (final bad in ['7:30', '25:00', '07:60', '07:30:00', '']) {
    test('TASK-099 TC-12, TC-14 · giờ sai định dạng "$bad" coi như không có, không bị gửi khi sửa mục khác', () {
      final trip = TripDetailDto.fromJson({..._json, 'departureTime': bad, 'returnTime': bad}).toDomain();
      expect((trip.goTime, trip.backTime), (null, null));

      final patch = tripPatchFrom(trip, draftFromTrip(trip)..budget = 12000000);
      expect(patch?.toJson(), {'version': 4, 'budgetVnd': 12000000});
    });
  }

  test('TC-01 · field tuỳ chọn null và planning null', () {
    final trip = TripDetailDto.fromJson({
      ..._json,
      'travelerCount': null,
      'interests': null,
      'preferredTransport': null,
      'intercityTransport': null,
      'planning': null,
    }).toDomain();

    expect(trip.travelerCount, isNull);
    expect(trip.interests, isEmpty);
    expect(trip.preferredTransport, isNull);
    expect(trip.intercityTransport, isNull);
    expect(trip.planning, isNull);
  });
}
