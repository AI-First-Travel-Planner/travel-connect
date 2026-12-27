// TASK-120 · TC-01, TC-02, TC-09: bản nháp sửa, bản hoàn tác và đối chiếu (`itinerary-api.md` v0.13 §2.8).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';

import '../../../support/fake_server_itinerary.dart';

final _d1 = DateTime(2026, 12, 1);
final _d2 = DateTime(2026, 12, 2);

List<(String?, String, int, int)> _rows(DraftDay day) => [
  for (final a in day.activities) (a.id, a.placeId, a.startTime, a.endTime),
];

const _a = ('a', 'p-a', 540, 660);
const _b = ('b', 'p-b', 780, 840);

/// Lịch [version] với các hoạt động của ngày 1.
Itinerary _lich(int version, List<ItineraryActivity> day1) {
  final base = serverItinerary();
  return base.copyWith(
    version: version,
    days: [base.days[0].copyWith(activities: day1), base.days[1], base.days[2]],
  );
}

void main() {
  test('TC-01: retime chỉ đổi giờ một hoạt động; thân đủ ba ngày, không có field thừa', () {
    final original = ItinerarySaveDraft.from(serverItinerary());

    final draft = original.retime('b', 630, 690);

    expect(draft.toJson(), {
      'version': 5,
      'days': [
        {
          'date': '2026-12-01',
          'activities': [
            {'id': 'a', 'placeId': 'p-a', 'startTime': '09:00', 'endTime': '11:00'},
            {'id': 'b', 'placeId': 'p-b', 'startTime': '10:30', 'endTime': '11:30'},
          ],
        },
        {'date': '2026-12-02', 'activities': <Object?>[]},
        {'date': '2026-12-03', 'activities': <Object?>[]},
      ],
    });
    expect(_rows(original.days[0]), [_a, _b], reason: 'không sửa bản cũ');
  });

  test('TC-02: moveTo giữ id, remove bỏ đúng một nơi, id hoặc ngày lạ ném ArgumentError', () {
    final draft = ItinerarySaveDraft.from(serverItinerary());

    final moved = draft.moveTo('b', _d2, 780, 840);
    expect(_rows(moved.days[0]), [_a]);
    expect(_rows(moved.days[1]), [_b]);

    final removed = draft.remove('a');
    expect(_rows(removed.days[0]), [_b]);
    expect(removed.days, hasLength(3));

    expect(() => draft.retime('la', 600, 660), throwsArgumentError);
    expect(() => draft.remove('la'), throwsArgumentError);
    expect(() => draft.moveTo('la', _d1, 600, 660), throwsArgumentError);
    expect(() => draft.moveTo('b', DateTime(2026, 12, 9), 600, 660), throwsArgumentError);
  });

  group('TC-09 · hoàn tác', () {
    final a = serverActivity('a', 'Bảo tàng', 540, 660);
    final b = serverActivity('b', 'Chợ Hàn', 780, 840);
    final before = ItinerarySaveDraft.from(serverItinerary());

    test('undoOnto: version của lần lưu, nơi đã xoá mang id null', () {
      final undo = before.undoOnto(_lich(6, [b]));

      expect(undo.version, 6);
      expect(_rows(undo.days[0]), [(null, 'p-a', 540, 660), _b]);
      expect(undo.days, hasLength(3));
    });

    test('isReflectedIn: nơi khôi phục có id mới, trùng nơi, ngày, giờ', () {
      final undo = before.undoOnto(_lich(6, [b]));

      expect(undo.isReflectedIn(_lich(7, [serverActivity('a-moi', 'Bảo tàng', 540, 660).at('p-a'), b])), isTrue);
      expect(undo.isReflectedIn(_lich(7, [b])), isFalse);
      expect(
        undo.isReflectedIn(_lich(7, [serverActivity('a-moi', 'Bảo tàng', 555, 675).at('p-a'), b])),
        isFalse,
        reason: 'khác giờ',
      );
    });

    test('isReflectedIn: đổi giờ, chuyển ngày, xoá', () {
      expect(before.isReflectedIn(serverItinerary()), isTrue);
      expect(before.retime('b', 630, 690).isReflectedIn(serverItinerary()), isFalse);
      expect(before.moveTo('b', _d2, 780, 840).isReflectedIn(serverItinerary()), isFalse);
      expect(before.remove('a').isReflectedIn(serverItinerary()), isFalse, reason: 'A vẫn còn');
      expect(before.remove('a').isReflectedIn(_lich(6, [b])), isTrue);
      expect(before.isReflectedIn(_lich(6, [a])), isFalse, reason: 'thiếu B');
    });
  });
}

extension on ItineraryActivity {
  ItineraryActivity at(String placeId) => copyWith(
    place: ActivityPlace(
      id: placeId,
      origin: place.origin,
      type: place.type,
      name: place.name,
      destinationId: place.destinationId,
      openingHours: place.openingHours,
      price: place.price,
    ),
  );
}
