// TASK-096 · TC-01, TC-02: đọc `days[].diningOptions[]`, `lodgingOptions[]` theo `itinerary-api.md` §3.3, §3.7.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/stay_choices/domain/stay_choices.dart';
import 'package:travel_connect/features/itinerary/data/dto/itinerary_dto.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';

Map<String, dynamic> _choice(
  int? rank,
  String? name, {
  String? id,
  bool used = false,
  Map<String, dynamic>? price,
  Map<String, dynamic> extra = const {},
}) => {
  'rank': rank,
  'isUsedForCost': used,
  'place': {
    'id': id ?? 'p-$name',
    'name': ?name,
    'price': price ?? {'amountVnd': null, 'status': 'unknown', 'unit': null},
    'rating': null,
    'ratingCount': null,
  },
  ...extra,
};

Map<String, dynamic> _day(int index, String destinationId, {Object? dining = _absent}) => {
  'date': '2026-12-0$index',
  'dayIndex': index,
  'destinationId': destinationId,
  'activities': <Object>[],
  'legs': <Object>[],
  if (dining != _absent) 'diningOptions': dining,
};

const _absent = Object();

Itinerary _read(List<Map<String, dynamic>> days, {Object? lodging = _absent}) => ItineraryDto.fromJson({
  'tripId': 't-1',
  'version': 3,
  'days': days,
  if (lodging != _absent) 'lodgingOptions': lodging,
}).toDomain();

List<String> _names(List<StayChoice>? choices) => [for (final c in choices!) c.name];

void main() {
  test('TC-01: quán theo rank, chỗ ở gắn đúng điểm đến, khoảng cách null khi unknown', () {
    final itinerary = _read(
      [
        _day(1, 'A', dining: [_choice(2, 'Quán 2'), _choice(1, 'Quán 1', used: true), _choice(3, 'Quán 3')]),
        _day(2, 'B', dining: <Object>[]),
      ],
      lodging: [
        {
          'destinationId': 'A',
          'choices': [
            _choice(2, 'Nhà nghỉ A2', extra: {
              'distance': {'meters': 1200, 'status': 'known'},
            }),
            _choice(
              1,
              'Khách sạn A1',
              used: true,
              price: {'amountVnd': 600000, 'status': 'known', 'unit': 'per_room_night'},
              extra: {
                'distance': {'meters': null, 'status': 'unknown'},
              },
            ),
          ],
        },
        {
          'destinationId': 'B',
          'choices': [_choice(1, 'Khách sạn B1')],
        },
      ],
    );

    expect(_names(itinerary.days[0].diningOptions), ['Quán 1', 'Quán 2', 'Quán 3']);
    expect(itinerary.days[0].diningOptions.map((c) => c.isUsedForCost), [true, false, false]);
    expect(itinerary.days[1].diningOptions, isEmpty);

    final a = itinerary.lodgingOptions['A']!;
    expect(_names(a), ['Khách sạn A1', 'Nhà nghỉ A2']);
    expect(_names(itinerary.lodgingOptions['B']), ['Khách sạn B1']);
    expect(a.map((c) => c.distanceMeters), [null, 1200]);
    expect(a.first.priceVnd, 600000);
    expect(a.first.priceUnit, StayPriceUnit.perRoomNight);
  });

  test('TC-01: giá unknown là null kể cả khi có số; giá 0 known giữ 0; đơn vị lạ không lỗi', () {
    final choices = _read([
      _day(1, 'A', dining: [
        _choice(1, 'a', price: {'amountVnd': 50000, 'status': 'unknown', 'unit': 'per_person'}),
        _choice(2, 'b', price: {'amountVnd': 0, 'status': 'known', 'unit': 'per_person'}),
        _choice(3, 'c', price: {'amountVnd': 70000, 'status': 'known', 'unit': 'per_table'}),
      ]),
    ]).days.single.diningOptions;

    expect(choices.map((c) => c.priceVnd), [null, 0, 70000]);
    expect(choices.map((c) => c.priceUnit), [StayPriceUnit.perPerson, StayPriceUnit.perPerson, StayPriceUnit.unknown]);
  });

  test('TC-01: rank trùng giữa các bữa (v0.13) thì giữ thứ tự máy chủ gửi', () {
    final choices = _read([
      _day(1, 'A', dining: [
        for (final (rank, name) in [(1, 'trưa 1'), (2, 'trưa 2'), (1, 'tối 1'), (2, 'tối 2'), (1, 'cà phê 1')])
          _choice(rank, name),
      ]),
    ]).days.single.diningOptions;

    expect(_names(choices), ['trưa 1', 'tối 1', 'cà phê 1', 'trưa 2', 'tối 2']);
  });

  test('TC-02: vắng hoặc null hai khoá thì danh sách rỗng', () {
    final absent = _read([_day(1, 'A')]);
    expect(absent.days.single.diningOptions, isEmpty);
    expect(absent.lodgingOptions, isEmpty);

    final nulls = _read([_day(1, 'A', dining: null)], lodging: null);
    expect(nulls.days.single.diningOptions, isEmpty);
    expect(nulls.lodgingOptions, isEmpty);

    final noChoices = _read([_day(1, 'A')], lodging: [
      {'destinationId': 'A', 'choices': null},
    ]);
    expect(noChoices.lodgingOptions['A'], isEmpty);
  });

  test('TC-02: dòng thiếu place, id hoặc name bị bỏ, các dòng khác còn đủ', () {
    final choices = _read([
      _day(1, 'A', dining: [
        _choice(1, null, id: 'p-khong-ten'),
        {'rank': 2, 'isUsedForCost': false},
        {
          'rank': 3,
          'isUsedForCost': false,
          'place': {'name': 'Không id'},
        },
        _choice(4, 'Còn lại'),
      ]),
    ]).days.single.diningOptions;

    expect(_names(choices), ['Còn lại']);
  });

  test('TC-02: field lạ của v0.13 đọc bình thường', () {
    final choices = _read([
      _day(1, 'A', dining: [
        _choice(1, 'Quán A', extra: {'meal': 'lunch', 'isSelected': true}),
      ]),
    ]).days.single.diningOptions;

    expect(_names(choices), ['Quán A']);
  });

  test('sao chép lịch, ngày vẫn giữ các lựa chọn', () {
    final itinerary = _read(
      [_day(1, 'A', dining: [_choice(1, 'Quán A')])],
      lodging: [
        {
          'destinationId': 'A',
          'choices': [_choice(1, 'Khách sạn A')],
        },
      ],
    );

    final copy = itinerary.copyWith(days: [itinerary.days.single.copyWith(activities: const [])]);

    expect(_names(copy.days.single.diningOptions), ['Quán A']);
    expect(_names(copy.lodgingOptions['A']), ['Khách sạn A']);
  });
}
