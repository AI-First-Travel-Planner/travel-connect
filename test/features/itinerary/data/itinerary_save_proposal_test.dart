// TASK-122 · TC-T122-3, TC-T122-4: thân `PUT …/itinerary/activities` (`itinerary-api.md` v0.13 §2.8) khi áp đề xuất
// của La Cà và khi sửa thường.
// TASK-124 · TC-T124-3 → 7: thân Hoàn tác đề xuất (`assistant-api.md` v0.2 §3.4 "Hoàn tác (App)").

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/change_proposal.dart';
import 'package:travel_connect/core/shared/stay_choices/domain/stay_choices.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';

import '../../../support/fake_server_itinerary.dart';

final _proposal = ChangeProposal(
  baseVersion: 7,
  expiresAt: DateTime.utc(2026, 12, 28, 1),
  isExpired: false,
  changes: [
    ProposalChange(
      kind: ProposalChangeKind.changeTime,
      activityId: 'a2',
      before: ProposalPoint(date: DateTime(2026, 12, 29), startTime: 480, endTime: 600, placeName: 'Hồ Xuân Hương'),
      after: ProposalPoint(date: DateTime(2026, 12, 29), startTime: 540, endTime: 660, placeName: 'Hồ Xuân Hương'),
    ),
  ],
  days: [
    ProposalDay(
      date: DateTime(2026, 12, 28),
      activities: const [ProposalActivity(id: 'a1', placeId: 'p1', startTime: 480, endTime: 540, isPinned: true)],
      meals: const [ProposalMeal(meal: ProposalMealKind.lunch, selectedPlaceIds: ['q1'], alternativePlaceIds: [])],
    ),
    ProposalDay(
      date: DateTime(2026, 12, 29),
      activities: const [
        ProposalActivity(id: 'a2', placeId: 'p2', startTime: 540, endTime: 660),
        ProposalActivity(id: null, placeId: 'p3', startTime: 780, endTime: 840),
      ],
    ),
  ],
  lodgingOptions: const [
    ProposalLodging(destinationId: 'd1', placeIds: ['h1', 'h2']),
  ],
);

void main() {
  test('TC-T122-3: fromProposal gửi nguyên văn days, lodgingOptions; version = baseVersion, validUntil = expiresAt', () {
    final json = ItinerarySaveDraft.fromProposal(_proposal).toJson();

    expect(json['version'], 7);
    final validUntil = json['validUntil']! as String;
    expect(validUntil, endsWith('Z'), reason: 'ISO UTC');
    expect(DateTime.parse(validUntil), _proposal.expiresAt);
    expect(json['days'], [
      {
        'date': '2026-12-28',
        'activities': [
          {'id': 'a1', 'placeId': 'p1', 'startTime': '08:00', 'endTime': '09:00', 'isPinned': true},
        ],
        'meals': [
          {
            'meal': 'lunch',
            'selectedPlaceIds': ['q1'],
            'alternativePlaceIds': <String>[],
          },
        ],
      },
      {
        'date': '2026-12-29',
        'activities': [
          {'id': 'a2', 'placeId': 'p2', 'startTime': '09:00', 'endTime': '11:00'},
          {'id': null, 'placeId': 'p3', 'startTime': '13:00', 'endTime': '14:00'},
        ],
      },
    ]);
    expect(json['lodgingOptions'], [
      {
        'destinationId': 'd1',
        'placeIds': ['h1', 'h2'],
      },
    ]);
    expect(jsonEncode(json), isNot(contains('isManuallyEdited')));
  });

  test('fromProposal không đổi chỗ ở vẫn gửi lodgingOptions rỗng như đề xuất', () {
    final json = ItinerarySaveDraft.fromProposal(
      ChangeProposal(
        baseVersion: 3,
        expiresAt: DateTime.utc(2026, 12, 28),
        isExpired: false,
        changes: const [],
        days: [ProposalDay(date: DateTime(2026, 12, 28), activities: const [])],
      ),
    ).toJson();

    expect(json['lodgingOptions'], isEmpty);
  });

  test('TC-T122-4: sửa thường (from Itinerary) không có validUntil, lodgingOptions, meals, isPinned', () {
    final json = ItinerarySaveDraft.from(serverItinerary()).toJson();

    expect(json.keys, unorderedEquals(['version', 'days']));
    for (final day in json['days']! as List<Object?>) {
      final d = day! as Map<String, Object?>;
      expect(d.keys, unorderedEquals(['date', 'activities']));
      for (final a in d['activities']! as List<Object?>) {
        expect((a! as Map<String, Object?>).keys, unorderedEquals(['id', 'placeId', 'startTime', 'endTime']));
      }
    }
  });

  test('fromProposal rồi isReflectedIn: so hoạt động theo id, ngày, giờ', () {
    final base = serverItinerary();
    final proposal = ChangeProposal(
      baseVersion: 5,
      expiresAt: DateTime.utc(2026, 11, 30),
      isExpired: false,
      changes: const [],
      days: [
        for (final day in base.days)
          ProposalDay(
            date: day.date,
            activities: [
              for (final a in day.activities)
                ProposalActivity(id: a.id, placeId: a.place.id, startTime: a.startTime, endTime: a.endTime),
            ],
          ),
      ],
    );

    expect(ItinerarySaveDraft.fromProposal(proposal).isReflectedIn(base), isTrue);
  });

  test('isReflectedIn: hoạt động cùng id, ngày, giờ mà khác nơi (đề xuất đổi nơi chưa lưu) → false (Sang chốt 27/12)', () {
    final base = serverItinerary();
    final replaced = ItinerarySaveDraft(
      version: base.version,
      days: [
        for (final day in base.days)
          DraftDay(
            date: day.date,
            activities: [
              for (final a in day.activities)
                DraftActivity(
                  id: a.id,
                  placeId: a.id == 'b' ? 'p-khac' : a.place.id,
                  startTime: a.startTime,
                  endTime: a.endTime,
                ),
            ],
          ),
      ],
    );

    expect(replaced.isReflectedIn(base), isFalse);
  });

  group('undoProposal (TASK-124 FR-T124-3)', () {
    List<Map<String, Object?>> daysOf(Map<String, Object?> json) => [
      for (final d in json['days']! as List<Object?>) d! as Map<String, Object?>,
    ];

    test('TC-T124-3: version của lần áp; không validUntil; isPinned, isManuallyEdited cũ; nơi bị xoá id null; nơi mới vắng', () {
      final json = ItinerarySaveDraft.undoProposal(_before(), _undoable(), _applied()).toJson();

      expect(json['version'], 8);
      expect(json.containsKey('validUntil'), isFalse);
      final days = daysOf(json);
      expect(days.map((d) => d['date']), ['2026-12-01', '2026-12-02']);
      expect(days[0]['activities'], [
        {'id': 'a1', 'placeId': 'p-a1', 'startTime': '09:00', 'endTime': '11:00', 'isPinned': true, 'isManuallyEdited': true},
        {'id': null, 'placeId': 'p-a2', 'startTime': '13:00', 'endTime': '14:00', 'isPinned': false},
      ]);
      expect(days[1]['activities'], [
        {'id': 'a3', 'placeId': 'p-a3', 'startTime': '10:00', 'endTime': '11:00', 'isPinned': false, 'isManuallyEdited': false},
      ]);
      expect(jsonEncode(json), isNot(contains('p-n1')));
    });

    test('TASK-029: nơi bị xoá trở lại mang ghi chú, ngân sách, dự phòng cũ; hoạt động còn id thì không gửi', () {
      final base = _before();
      ItineraryActivity extras(ItineraryActivity a) => a.copyWith(
        note: (value: 'Vé đã mua'),
        budgetVnd: (value: 450000),
        backup: (value: serverActivity('z', 'Cầu Rồng', 0, 60).place),
      );
      final before = Itinerary(
        tripId: base.tripId,
        version: base.version,
        days: [base.days[0].copyWith(activities: [for (final a in base.days[0].activities) extras(a)]), base.days[1]],
      );

      final rows = daysOf(ItinerarySaveDraft.undoProposal(before, _undoable(), _applied()).toJson())[0]['activities']! as List;

      expect((rows[0] as Map).keys, isNot(anyOf(contains('note'), contains('budgetVnd'), contains('backupPlaceId'))));
      expect(rows[1], {
        'id': null, 'placeId': 'p-a2', 'startTime': '13:00', 'endTime': '14:00', 'isPinned': false,
        'note': 'Vé đã mua', 'budgetVnd': 450000, 'backupPlaceId': 'p-z',
      });
    });

    test('TC-T124-4: chỉ bữa bị đổi có meals, lấy quán chọn và dự phòng cũ theo thứ tự; ngày khác không có meals', () {
      final proposal = _undoable(meals: {1: const [ProposalMeal(meal: ProposalMealKind.dinner, selectedPlaceIds: ['d9'])]});

      final days = daysOf(ItinerarySaveDraft.undoProposal(_before(), proposal, _applied()).toJson());

      expect(days[0]['meals'], [
        {
          'meal': 'dinner',
          'selectedPlaceIds': ['d1'],
          'alternativePlaceIds': ['d2'],
        },
      ]);
      expect(days[1].containsKey('meals'), isFalse);
    });

    test('TC-T124-5: bữa bị đổi mà bản trước không có quán → hai mảng rỗng', () {
      final proposal = _undoable(meals: {2: const [ProposalMeal(meal: ProposalMealKind.cafe, selectedPlaceIds: ['c1'])]});

      final days = daysOf(ItinerarySaveDraft.undoProposal(_before(), proposal, _applied()).toJson());

      expect(days[0].containsKey('meals'), isFalse);
      expect(days[1]['meals'], [
        {'meal': 'cafe', 'selectedPlaceIds': <String>[], 'alternativePlaceIds': <String>[]},
      ]);
    });

    test('TC-T124-6: chỉ điểm đến bị đổi có lodgingOptions, placeIds cũ theo thứ tự', () {
      final proposal = _undoable(lodging: const [ProposalLodging(destinationId: 'dst1', placeIds: ['h7'])]);

      final json = ItinerarySaveDraft.undoProposal(_before(), proposal, _applied()).toJson();

      expect(json['lodgingOptions'], [
        {
          'destinationId': 'dst1',
          'placeIds': ['h1', 'h2'],
        },
      ]);
    });

    test('TC-T124-7: đề xuất không đổi quán, chỗ ở → không có key meals, lodgingOptions', () {
      final json = ItinerarySaveDraft.undoProposal(_before(), _undoable(), _applied()).toJson();

      expect(json.containsKey('lodgingOptions'), isFalse);
      for (final day in daysOf(json)) {
        expect(day.containsKey('meals'), isFalse);
      }
    });
  });
}

StayChoice _dining(String id, DiningMeal meal, {bool selected = false}) =>
    StayChoice(id: id, name: 'Quán $id', meal: meal, isSelected: selected);

/// Bản trước v7: ngày 1 có a1 (cố định, sửa tay) 09:00–11:00 và a2 13:00–14:00, quán tối d1 (chọn), d2, quán trưa l1;
/// ngày 2 có a3 10:00–11:00, không có quán; chỗ ở dst1 [h1, h2], dst2 [h9].
Itinerary _before() {
  final base = serverItinerary();
  return Itinerary(
    tripId: base.tripId,
    version: 7,
    lodgingOptions: {
      'dst1': const [StayChoice(id: 'h1', name: 'Khách sạn 1'), StayChoice(id: 'h2', name: 'Khách sạn 2')],
      'dst2': const [StayChoice(id: 'h9', name: 'Khách sạn 9')],
    },
    days: [
      ItineraryDay(
        date: DateTime(2026, 12, 1),
        dayIndex: 1,
        destinationId: 'dst1',
        legs: const [],
        activities: [
          serverActivity('a1', 'Bảo tàng', 540, 660).copyWith(isPinned: true, isManuallyEdited: true),
          serverActivity('a2', 'Chợ Hàn', 780, 840),
        ],
        diningOptions: [
          _dining('d1', DiningMeal.dinner, selected: true),
          _dining('l1', DiningMeal.lunch, selected: true),
          _dining('d2', DiningMeal.dinner),
        ],
      ),
      ItineraryDay(
        date: DateTime(2026, 12, 2),
        dayIndex: 2,
        destinationId: 'dst2',
        legs: const [],
        activities: [serverActivity('a3', 'Ngũ Hành Sơn', 600, 660, day: 2)],
      ),
    ],
  );
}

/// Lịch phản hồi lần áp (v8): a1 dời 10:00–12:00, a2 bị xoá, thêm n1 13:00–14:00.
Itinerary _applied() {
  final before = _before();
  return Itinerary(
    tripId: before.tripId,
    version: 8,
    days: [
      before.days[0].copyWith(
        activities: [
          before.days[0].activities[0].copyWith(startTime: 600, endTime: 720),
          serverActivity('n1', 'Phố cổ', 780, 840),
        ],
      ),
      before.days[1],
    ],
  );
}

/// Đề xuất đã áp ra [_applied]. [meals] theo số ngày (1, 2); [lodging] là `lodgingOptions` của đề xuất.
ChangeProposal _undoable({Map<int, List<ProposalMeal>> meals = const {}, List<ProposalLodging> lodging = const []}) =>
    ChangeProposal(
      baseVersion: 7,
      expiresAt: DateTime.utc(2026, 11, 30, 2),
      isExpired: false,
      changes: [
        ProposalChange(kind: ProposalChangeKind.changeTime, activityId: 'a1'),
        ProposalChange(kind: ProposalChangeKind.remove, activityId: 'a2'),
        const ProposalChange(kind: ProposalChangeKind.add),
      ],
      days: [
        for (final (index, day) in _applied().days.indexed)
          ProposalDay(
            date: day.date,
            meals: meals[index + 1],
            activities: [
              for (final a in day.activities)
                ProposalActivity(
                  id: a.id == 'n1' ? null : a.id,
                  placeId: a.place.id,
                  startTime: a.startTime,
                  endTime: a.endTime,
                ),
            ],
          ),
      ],
      lodgingOptions: lodging,
    );
