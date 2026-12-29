// Đổi quán của một bữa (journal 2026-12-29-rd-63-dai-goi-y AC-12, AC-13; itinerary-api §2.8 `days[].meals[]`).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/stay_choices/domain/stay_choices.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';

StayChoice _c(String id, DiningMeal meal, {bool on = false}) => StayChoice(id: id, name: id, meal: meal, isSelected: on);

ItineraryDay _day(List<StayChoice> dining) => ItineraryDay(
  date: DateTime(2026, 12, 1),
  dayIndex: 1,
  destinationId: 'dn',
  activities: const [],
  legs: const [],
  diningOptions: dining,
);

List<List<Object>> _swap(List<StayChoice> dining, DiningMeal meal, String from, String to) => [
  for (final m in swapMeal(_day(dining), meal, from: from, to: to))
    [m.meal.name, m.selectedPlaceIds, m.alternativePlaceIds],
];

void main() {
  final cafes = [
    _c('c1', DiningMeal.cafe, on: true),
    _c('c2', DiningMeal.cafe, on: true),
    _c('c3', DiningMeal.cafe),
  ];

  test('quán mới vào đúng chỗ quán cũ, quán cũ thành dự phòng', () {
    expect(_swap([_c('a', DiningMeal.lunch, on: true), _c('b', DiningMeal.lunch)], DiningMeal.lunch, 'a', 'x'), [
      ['lunch', ['x'], ['a']],
    ]);
    expect(_swap(cafes, DiningMeal.cafe, 'c1', 'x'), [['cafe', ['x', 'c2'], ['c1']]]);
  });

  test('cà phê: chọn quán đang chọn thứ hai thì đổi chỗ, giữ dự phòng', () {
    expect(_swap(cafes, DiningMeal.cafe, 'c1', 'c2'), [['cafe', ['c2', 'c1'], ['c3']]]);
  });

  test('quán mới đang dự phòng ở bữa khác: bỏ khỏi bữa đó để không trùng', () {
    final day = [
      _c('a', DiningMeal.lunch, on: true),
      _c('t', DiningMeal.dinner, on: true),
      _c('u', DiningMeal.dinner),
    ];
    expect(_swap(day, DiningMeal.lunch, 'a', 'u'), [
      ['lunch', ['u'], ['a']],
      ['dinner', ['t'], <String>[]],
    ]);
  });

  test('quán mới đang chọn ở bữa khác: cũng bỏ khỏi bữa đó', () {
    expect(_swap([_c('a', DiningMeal.lunch, on: true), ...cafes], DiningMeal.lunch, 'a', 'c2'), [
      ['lunch', ['c2'], ['a']],
      ['cafe', ['c1'], ['c3']],
    ]);
  });

  test('bữa chưa đánh dấu quán đang chọn: quán mới là quán đang chọn', () {
    expect(_swap([_c('a', DiningMeal.lunch)], DiningMeal.lunch, 'a', 'x'), [['lunch', ['x'], ['a']]]);
  });
}
