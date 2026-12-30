// TASK-166 · TC-T166-1 → 3: đổi chỗ ở của một điểm đến và thân Hoàn tác (`itinerary-api.md` v0.20 §2.8
// `lodgingOptions[]`).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/stay_choices/domain/stay_choices.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';

import '../../../support/fake_server_itinerary.dart';

List<StayChoice> _rooms(List<String> ids) => [for (final id in ids) StayChoice(id: id, name: id)];

/// Lịch mẫu 3 ngày; chỗ ở của hai điểm đến.
Itinerary _itinerary(List<String> rooms) {
  final base = serverItinerary();
  return Itinerary(
    tripId: base.tripId,
    version: base.version,
    days: base.days,
    lodgingOptions: {'dn': _rooms(rooms), 'ha': _rooms(['X', 'Y'])},
  );
}

const _days = [
  {
    'date': '2026-12-01',
    'activities': [
      {'id': 'a', 'placeId': 'p-a', 'startTime': '09:00', 'endTime': '11:00'},
      {'id': 'b', 'placeId': 'p-b', 'startTime': '13:00', 'endTime': '14:00'},
    ],
  },
  {'date': '2026-12-02', 'activities': <Object?>[]},
  {'date': '2026-12-03', 'activities': <Object?>[]},
];

void main() {
  group('TC-T166-1 · danh sách mới của điểm đến', () {
    for (final (current, to, expected) in [
      (['A', 'B', 'C'], 'C', ['C', 'A', 'B']),
      (['A', 'B', 'C'], 'D', ['D', 'A', 'B']),
      (['A'], 'B', ['B', 'A']),
      (<String>[], 'A', ['A']),
    ]) {
      test('đang có $current, chọn $to thành $expected', () {
        expect(swapLodging(_rooms(current), to), expected);
      });
    }
  });

  test('TC-T166-2: thân chỉ có điểm đến vừa đổi, đủ ba ngày, hoạt động như cũ, không field thừa', () {
    final draft = ItinerarySaveDraft.from(_itinerary(['A', 'B', 'C'])).withLodging('dn', ['C', 'A', 'B']);

    expect(draft.toJson(), {
      'version': 5,
      'days': _days,
      'lodgingOptions': [
        {
          'destinationId': 'dn',
          'placeIds': ['C', 'A', 'B'],
        },
      ],
    });
  });

  group('TC-T166-3 · undoOnto', () {
    final after = serverItinerary().copyWith(version: 6);

    test('lần đổi chỗ ở: gửi lại danh sách cũ đúng thứ tự, version của lần lưu', () {
      final before = ItinerarySaveDraft.from(_itinerary(['A', 'B', 'C'])).withLodging('dn', ['A', 'B', 'C']);

      expect(before.undoOnto(after).toJson(), {
        'version': 6,
        'days': _days,
        'lodgingOptions': [
          {
            'destinationId': 'dn',
            'placeIds': ['A', 'B', 'C'],
          },
        ],
      });
    });

    test('danh sách cũ rỗng: gửi placeIds rỗng', () {
      final before = ItinerarySaveDraft.from(_itinerary([])).withLodging('dn', []);

      expect(before.undoOnto(after).toJson()['lodgingOptions'], [
        {'destinationId': 'dn', 'placeIds': <String>[]},
      ]);
    });

    test('lần đổi giờ: không có khoá lodgingOptions', () {
      final before = ItinerarySaveDraft.from(_itinerary(['A', 'B', 'C']));

      expect(before.undoOnto(after).toJson(), isNot(contains('lodgingOptions')));
    });
  });
}
