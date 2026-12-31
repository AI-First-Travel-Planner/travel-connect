// TASK-211 · TC-T211-4: đọc nơi đến, số người từ câu người dùng khi La Cà chưa gom gì.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/partial_trip.dart';

void main() {
  for (final (messages, places, people) in <(List<String>, List<String>, int?)>[
    (['Lên lịch Đà Lạt, 2 người', 'Thôi đi Vũng Tàu'], ['Vũng Tàu'], 2),
    (['Huế rồi Đà Nẵng, một mình'], ['Huế', 'Đà Nẵng'], 1),
    (['Một mình đi Sa Pa'], ['Sa Pa'], 1),
    (['đi biển cho mát'], [], null),
    (['đoàn 45 người'], [], null),
    (['2 người', 'đoàn 45 người'], [], 2),
    (['0 người', '120 người'], [], null),
    (['20 người đi Lý Sơn'], ['Lý Sơn'], 20),
    (['Đà Lạt, 2 người', 'Giá vé đã gồm thuế chưa'], ['Đà Lạt'], 2),
    (['Đi TP. Hồ Chí Minh,3 người'], ['TP.HCM'], 3),
    (['đoàn 1.005 người'], [], null),
    (
      ['Huế, Đà Nẵng, Hội An, Quy Nhơn, Nha Trang, Phan Thiết nên đi đâu'],
      ['Huế', 'Đà Nẵng', 'Hội An', 'Quy Nhơn', 'Nha Trang'],
      null,
    ),
    // BUG-048.
    (['Giá gồm thuế chưa, đi Đà Lạt rồi Huế'], ['Đà Lạt', 'Huế'], null),
    (['Đi TP.HCM rồi Huế, gồm thuế'], ['TP.HCM', 'Huế'], null),
    (['Đà Lạt 4 người, 3 triệu 1 người'], ['Đà Lạt'], 4),
    (['Đà Lạt 4 người, 500k/1 người'], ['Đà Lạt'], 4),
    (['Đà Lạt 5 triệu 4 người'], ['Đà Lạt'], 4),
    (['Đắk Lắk 1 người'], [], 1),
    (['Đà Lạt, Lâm Đồng 1 người'], ['Đà Lạt'], 1),
    (['Đà Lạt 3 ngày 2 đêm 1 người'], ['Đà Lạt'], 1),
    for (final price in ['500.000 VNĐ/', '500.000/', '3tr5 ', '3 triệu rưỡi ', '3 triệu đồng ', '500 nghìn '])
      (['Đà Lạt 4 người, ${price}1 người'], ['Đà Lạt'], 4),
    ([], [], null),
  ]) {
    test('TC-T211-4: $messages', () {
      final trip = PartialTrip.fromWords(messages);
      expect([for (final d in trip.destinations) d.name], places);
      expect(trip.destinations.every((d) => d.id == null), isTrue);
      expect(trip.travelerCount, people);
      expect((trip.startDate, trip.endDate, trip.budgetVnd), (null, null, null));
    });
  }
}
