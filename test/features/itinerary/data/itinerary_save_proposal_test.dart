// TASK-122 · TC-T122-3, TC-T122-4: thân `PUT …/itinerary/activities` (`itinerary-api.md` v0.13 §2.8) khi áp đề xuất
// của La Cà và khi sửa thường.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/change_proposal.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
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
}
