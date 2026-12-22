// TASK-028 · TC-06: chuyến cục bộ trong AppState đổi sang hình dạng Itinerary và ghi ngược về Stop.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_itinerary_source.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/models/models.dart';

Map<String, Object?> _m(Object? v) => (v as Map).cast<String, Object?>();
List<Object?> _l(Object? v) => v as List<Object?>;

void main() {
  late AppState state;
  late Trip trip;
  late AppItinerarySource source;
  late Stop a;
  late Stop b;
  late Stop c;

  setUp(() {
    state = AppState();
    a = Stop(id: 11, name: 'Phố cổ', time: 480, length: 120, kind: StopKind.spot, address: 'Hội An', entryFee: 120000);
    b = Stop(id: 12, name: 'Cao lầu Cô Sáu', time: 690, length: 60, kind: StopKind.eat, address: 'Hội An');
    c = Stop(id: 13, name: 'Rừng dừa', time: 540, length: 90, kind: StopKind.spot, address: 'Hội An');
    trip = Trip(
      id: 5,
      destinations: const [Destination(name: 'Hội An', province: 'Đà Nẵng')],
      start: DateTime(2026, 12, 25),
      end: DateTime(2026, 12, 26),
      days: [
        PlanDay(date: DateTime(2026, 12, 25), stops: [a, b]),
        PlanDay(date: DateTime(2026, 12, 26), stops: [c]),
      ],
    );
    state.trips.add(trip);
    source = AppItinerarySource.of(state);
  });

  test('một bản mỗi AppState', () {
    expect(AppItinerarySource.of(state), same(source));
    expect(AppItinerarySource.of(AppState()), isNot(same(source)));
  });

  test('read: hình dạng contract, thiếu dữ liệu là null hoặc unknown', () {
    expect(source.read('99'), isNull);
    final json = source.read('5')!;
    expect(json['tripId'], '5');
    final days = _l(json['days']);
    expect(days.map((d) => _m(d)['date']), ['2026-12-25', '2026-12-26']);
    expect(days.map((d) => _m(d)['dayIndex']), [1, 2]);
    final acts = _l(_m(days.first)['activities']).map(_m).toList();
    expect(acts.map((x) => x['id']), ['11', '12']);
    expect(acts.map((x) => x['position']), [1, 2]);
    expect(acts.map((x) => x['kind']), ['attraction', 'dining']);
    expect(acts.first['startTime'], '08:00');
    expect(acts.first['endTime'], '10:00');
    expect(acts.first['durationMinutes'], 120);
    expect(acts.first['version'], 1);
    expect(acts.first['isPinned'], isFalse);
    final place = _m(acts.first['place']);
    expect(place['name'], 'Phố cổ');
    expect(place['rating'], isNull);
    expect(place['providerUrl'], isNull);
    expect(_m(place['openingHours'])['status'], 'unknown');
    expect(_m(place['price']), {'amountVnd': 120000, 'status': 'known'});
    expect(_m(_m(acts.last['place'])['price']), {'amountVnd': null, 'status': 'unknown'});
    final legs = _l(_m(days.first)['legs']).map(_m).toList();
    expect(legs.single['fromActivityId'], '11');
    expect(legs.single['toActivityId'], '12');
    expect(legs.single['transportMode'], isNull);
  });

  Map<String, Object?> edit(void Function(List<Map<String, Object?>> day1, List<Map<String, Object?>> day2) change) {
    final json = source.read('5')!;
    final days = _l(json['days']).map(_m).toList();
    final d1 = _l(days[0]['activities']).map((x) => Map<String, Object?>.of(_m(x))).toList();
    final d2 = _l(days[1]['activities']).map((x) => Map<String, Object?>.of(_m(x))).toList();
    change(d1, d2);
    return {
      ...json,
      'days': [
        {...days[0], 'activities': d1},
        {...days[1], 'activities': d2},
      ],
    };
  }

  test('write: đổi giờ, ghim, chuyển ngày, xoá rồi khôi phục', () {
    // Đổi giờ và ghim Phố cổ, chuyển Cao lầu sang ngày 2 trước Rừng dừa.
    source.write('5', edit((d1, d2) {
      d1[0]
        ..['startTime'] = '07:30'
        ..['endTime'] = '09:00'
        ..['durationMinutes'] = 90
        ..['isPinned'] = true
        ..['version'] = 2;
      final moved = d1.removeAt(1)
        ..['date'] = '2026-12-26'
        ..['position'] = 1
        ..['version'] = 2;
      d2[0]['position'] = 2;
      d2.insert(0, moved);
    }));
    expect(a.time, 450);
    expect(a.length, 90);
    expect(a.pinned, isTrue);
    expect(trip.days[0].stops, [a]);
    expect(trip.days[1].stops, [b, c]);
    final versions = _l(_m(_l(source.read('5')!['days'])[1])['activities']).map((x) => _m(x)['version']);
    expect(versions, [2, 1]);

    // Xoá Rừng dừa.
    source.write('5', edit((d1, d2) => d2.removeWhere((x) => x['id'] == '13')));
    expect(trip.days[1].stops, [b]);

    // Hoàn tác: Rừng dừa có lại, đúng đối tượng cũ.
    final restored = Map<String, Object?>.of({
      'id': '13',
      'version': 2,
      'position': 2,
      'kind': 'attraction',
      'date': '2026-12-26',
      'startTime': '09:00',
      'endTime': '10:30',
      'durationMinutes': 90,
      'isPinned': false,
    });
    source.write('5', edit((d1, d2) => d2.add(restored)));
    expect(trip.days[1].stops, [b, c]);
    expect(c.time, 540);
  });
}
