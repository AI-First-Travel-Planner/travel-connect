// TASK-123 · TC-03, TC-04, TC-05: khối so sánh, thân áp dụng và hoàn tác, "hôm nay" theo `timezone`
// (`itinerary-api.md` v0.13 §2.10, §2.8).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_optimization.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';

import '../../../support/optimization_fixture.dart';

/// Mọi dòng hoạt động của thân `PUT`.
Iterable<Map<String, Object?>> _rows(Map<String, Object?> body) => [
  for (final day in body['days']! as List<Object?>)
    for (final a in (day! as Map<String, Object?>)['activities']! as List<Object?>) a! as Map<String, Object?>,
];

/// Dòng thân `PUT` của [id].
Map<String, Object?> _row(Map<String, Object?> body, String id) => _rows(body).singleWhere((a) => a['id'] == id);

void main() {
  group('TC-03 · khối so sánh tự cộng từ các ngày (FR-T123-4)', () {
    test('(a) mọi thẻ bật: Hiện tại 95, Sau khi đổi 70, bớt 25 phút, áp dụng được', () {
      final c = sampleOptimization().compare(const {});

      expect((c.current, c.after, c.saved, c.canApply), (95, 70, 25, true));
    });

    test('(b) tắt ngày 2: 95, 95, không đổi, khoá áp dụng', () {
      final c = sampleOptimization().compare(const {2});

      expect((c.current, c.after, c.saved, c.canApply), (95, 95, 0, false));
    });

    test('(c) hai ngày changed, tắt ngày 1: Hiện tại 145, Sau khi đổi 135, bớt 10 phút', () {
      final opt = ItineraryOptimization(
        baseVersion: 5,
        outcome: OptimizationOutcome.improved,
        days: [
          optimizedDay(1, OptimizedDayStatus.changed, travel: const TravelMinutes(before: 60, after: 35)),
          optimizedDay(2, OptimizedDayStatus.changed, travel: const TravelMinutes(before: 50, after: 40)),
          optimizedDay(3, OptimizedDayStatus.unchanged, travel: const TravelMinutes(before: 35, after: 35)),
        ],
      );

      final c = opt.compare(const {1});

      expect((c.current, c.after, c.saved), (145, 135, 10));
    });

    test('changedDays chỉ có ngày changed; ngày đầu được áp dụng bỏ qua ngày tắt', () {
      final opt = sampleOptimization();

      expect(opt.changedDays.map((d) => d.dayIndex), [2]);
      expect(opt.firstAppliedDate(const {}), DateTime(2026, 12, 2));
      expect(opt.firstAppliedDate(const {2}), isNull);
    });
  });

  group('TC-04 · thân áp dụng và hoàn tác (FR-T123-5, FR-T123-6)', () {
    test('ngày 2 bật: version 5, đủ 3 ngày, giờ mới ở ngày 2, nơi giữ chỗ và ngày khác giữ giờ, không isManuallyEdited',
        () {
      final body = sampleOptimization().applyTo(optimizeItinerary(), const {}).toJson();

      expect(body['version'], 5);
      expect(body['days'], hasLength(3));
      expect((_row(body, 'a2003')['startTime'], _row(body, 'a2003')['endTime']), ('10:15', '11:15'));
      expect((_row(body, 'a2002')['startTime'], _row(body, 'a2002')['endTime']), ('13:30', '15:00'));
      expect((_row(body, 'a2001')['startTime'], _row(body, 'a2001')['endTime']), ('08:30', '10:00'));
      expect((_row(body, 'a1001')['startTime'], _row(body, 'a3001')['startTime']), ('08:00', '09:00'));
      expect(_rows(body).any((a) => a.containsKey('isManuallyEdited')), isFalse);
      expect(body.keys.toSet(), {'version', 'days'});
    });

    test('ngày 2 tắt: mọi giờ như lịch v5', () {
      final body = sampleOptimization().applyTo(optimizeItinerary(), const {2}).toJson();

      expect(body, ItinerarySaveDraft.from(optimizeItinerary()).toJson());
    });

    test('baseVersion khác version lịch đang giữ: thân gửi baseVersion', () {
      final body = sampleOptimization(baseVersion: 5).applyTo(optimizeItinerary(version: 7), const {}).toJson();

      expect(body['version'], 5);
    });

    test('hoàn tác: version 6, giờ như v5, isManuallyEdited cũ của từng hoạt động', () {
      final before = optimizeItinerary();
      final applied = optimizeItinerary(version: 6);

      final body = ItinerarySaveDraft.restoreOf(before).undoOnto(applied).toJson();

      expect(body['version'], 6);
      expect(_row(body, 'a2003')['startTime'], '13:40');
      expect(_row(body, 'a2002')['startTime'], '10:20');
      expect({for (final a in _rows(body)) a['id']: a['isManuallyEdited']}, {
        'a1001': true,
        'a2001': true,
        'a2002': false,
        'a2003': false,
        'a3001': false,
      });
    });

    test('ItinerarySaveDraft.from vẫn không gửi isManuallyEdited (mọi thân PUT khác không đổi)', () {
      final body = ItinerarySaveDraft.from(optimizeItinerary()).retime('a2002', 700, 790).toJson();

      expect(_rows(body).any((a) => a.containsKey('isManuallyEdited')), isFalse);
    });
  });

  group('TC-05 · "hôm nay" theo timezone (§6 luật 2)', () {
    test('(a) Asia/Ho_Chi_Minh, 2026-12-01T17:30Z → ngày 2/12', () {
      expect(itineraryToday('Asia/Ho_Chi_Minh', DateTime.utc(2026, 12, 1, 17, 30)), DateTime(2026, 12, 2));
      expect(itineraryToday('Asia/Saigon', DateTime.utc(2026, 12, 1, 17, 30)), DateTime(2026, 12, 2));
    });

    test('(b) timezone vắng hoặc lạ → ngày trên máy, lúc xem trước và lúc áp dụng cùng ngày là chưa đổi', () {
      final device = DateTime(2026, 12, 1, 23, 50);
      expect(itineraryToday(null, device), DateTime(2026, 12, 1));
      expect(itineraryToday('Europe/Paris', device), DateTime(2026, 12, 1));
      expect(dayChanged(null, DateTime(2026, 12, 1, 8), DateTime(2026, 12, 1, 23, 59)), isFalse);
    });

    test('(c) xem trước 16:59Z, áp dụng 17:01Z, giờ Việt Nam → đã đổi ngày', () {
      expect(
        dayChanged('Asia/Ho_Chi_Minh', DateTime.utc(2026, 12, 1, 16, 59), DateTime.utc(2026, 12, 1, 17, 1)),
        isTrue,
      );
    });

    test('lối vào: còn ngày sau hôm nay; ngày cuối là hôm nay thì không', () {
      final it = optimizeItinerary();

      expect(hasUpcomingDay(it, DateTime.utc(2026, 12, 1, 3)), isTrue);
      expect(hasUpcomingDay(it, DateTime.utc(2026, 12, 3, 3)), isFalse);
      expect(hasUpcomingDay(it, DateTime.utc(2026, 12, 20)), isFalse);
    });
  });
}
