// TASK-161 · TC-T161-1: chọn thành phố cho tab đầu của Khám phá khi chưa có vị trí (FR-T161-2, ADR-AP-04 mục 6).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/domain/day_destination_lookup.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/day_destination_provider.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/explore/state/nearby_target.dart';

class _Source extends Fake implements LocalTripSource {
  @override
  void addListener(void Function() listener) {}
  @override
  void removeListener(void Function() listener) {}
}

class _FailingTrips extends Fake implements TripManageRepository {
  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async =>
      const Err(OfflineFailure());
}

class _Lookup implements DayDestinationLookup {
  _Lookup(this.result);

  final Result<String?> result;
  final calls = <(String, DateTime)>[];

  @override
  Future<Result<String?>> destinationOn(String tripId, DateTime day) async {
    calls.add((tripId, day));
    return result;
  }
}

const _hoiAn = TripDestinationRef(destinationId: 'd-hoi-an', name: 'Hội An', order: 1);
const _hue = TripDestinationRef(destinationId: 'd-hue', name: 'Huế', order: 2);

TripSummary _trip(
  String id, {
  String start = '2026-12-28',
  List<TripDestinationRef>? destinations = const [_hoiAn, _hue],
  TripPhase phase = TripPhase.ongoing,
  MembershipStatus membership = MembershipStatus.active,
}) =>
    TripSummary(
      id: id,
      destinations: destinations,
      startDate: start,
      endDate: '2027-01-02',
      phase: phase,
      membership: TripMembership(status: membership),
    );

Future<NearbyTarget> _target(TripManageRepository trips, _Lookup lookup) {
  final container = ProviderContainer(
    overrides: [
      tripManageRepositoryProvider.overrideWith((ref, _) => trips),
      dayDestinationLookupProvider.overrideWithValue(lookup),
    ],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  final provider = nearbyTargetProvider(_Source());
  container.listen(provider, (_, _) {});
  return container.read(provider.future);
}

Matcher _city(TripDestinationRef d) =>
    isA<NearbyCity>().having((c) => c.destinationId, 'id', d.destinationId).having((c) => c.name, 'tên', d.name);

void main() {
  test('TC-T161-1: lịch hôm nay ở thành phố thứ hai thì chọn thành phố thứ hai', () async {
    final lookup = _Lookup(const Ok('d-hue'));

    expect(await _target(FakeTripManageRepository(seed: [_trip('t1')]), lookup), _city(_hue));

    final (tripId, day) = lookup.calls.single;
    final now = vietnamTime();
    expect(tripId, 't1');
    expect((day.year, day.month, day.day), (now.year, now.month, now.day));
  });

  test('TC-T161-1: hai chuyến đang đi thì lấy chuyến bắt đầu sớm hơn, bằng nhau thì theo id', () async {
    final byDate = _Lookup(const Ok(null));
    await _target(
      FakeTripManageRepository(seed: [_trip('a', start: '2026-12-29'), _trip('b', start: '2026-12-27')]),
      byDate,
    );
    expect(byDate.calls.single.$1, 'b');

    final byId = _Lookup(const Ok(null));
    await _target(FakeTripManageRepository(seed: [_trip('b'), _trip('a')]), byId);
    expect(byId.calls.single.$1, 'a');
  });

  for (final (name, result) in <(String, Result<String?>)>[
    ('lịch không có hôm nay', const Ok(null)),
    ('chuyến chưa có lịch', const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND'))),
    ('lịch lỗi mạng', const Err(OfflineFailure())),
    ('điểm đến hôm nay lạ', const Ok('d-la')),
  ]) {
    test('TC-T161-1: $name thì dùng điểm đến order = 1', () async {
      final trips = FakeTripManageRepository(seed: [_trip('t1', destinations: const [_hue, _hoiAn])]);

      expect(await _target(trips, _Lookup(result)), _city(_hoiAn));
    });
  }

  for (final (name, trip) in [
    ('chỉ có chuyến sắp đi', _trip('t1', phase: TripPhase.upcoming)),
    ('còn chờ duyệt tham gia', _trip('t1', membership: MembershipStatus.pendingApproval)),
    ('chuyến không có điểm đến', _trip('t1', destinations: null)),
    ('danh sách điểm đến rỗng', _trip('t1', destinations: const [])),
  ]) {
    test('TC-T161-1: $name thì không có thành phố, không đọc lịch', () async {
      final lookup = _Lookup(const Ok('d-hue'));

      expect(await _target(FakeTripManageRepository(seed: [trip]), lookup), isA<NearbyNone>());
      expect(lookup.calls, isEmpty);
    });
  }

  test('FR-T161-2: danh sách chuyến mất mạng thì báo đúng lỗi đó', () async {
    await expectLater(_target(_FailingTrips(), _Lookup(const Ok(null))), throwsA(isA<OfflineFailure>()));
  });
}
