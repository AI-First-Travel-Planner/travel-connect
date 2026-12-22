// TASK-028 · TC-02 → TC-05: repository lịch trình giả cư xử như contract itinerary.md v0.1-draft.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/data/fake_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';

const _trip = fixtureItineraryTripId;
const _sonTra = '01900000-0000-7000-8000-0000000a1001';
const _cham = '01900000-0000-7000-8000-0000000a1002';
const _baDuong = '01900000-0000-7000-8000-0000000a1004';
final _day1 = DateTime(2027, 1, 10);

T _ok<T>(Result<T> result) => switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw TestFailure('Mong Ok, nhận $failure'),
    };

Failure _err<T>(Result<T> result) => switch (result) {
      Ok() => throw TestFailure('Mong Err, nhận Ok'),
      Err(:final failure) => failure,
    };

ItineraryActivity _find(Itinerary it, String id) => it.find(id)!.activity;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var scenario = MockScenario.normal;
  var now = DateTime(2027, 1, 1, 9);
  late FakeItineraryRepository repo;

  setUp(() {
    scenario = MockScenario.normal;
    now = DateTime(2027, 1, 1, 9);
    repo = FakeItineraryRepository(
      loader: FixtureLoader(rootBundle, Duration.zero),
      scenario: () => scenario,
      now: () => now,
    );
  });

  test('đọc fixture: 3 ngày, ngày 2 trống, hoạt động theo position', () async {
    final it = _ok(await repo.load(_trip));
    expect(it.version, 7);
    expect(it.days.map((d) => d.activities.length), [3, 0, 1]);
    expect(it.days.first.activities.map((a) => a.id), [_sonTra, _cham, _baDuong]);
  });

  test('TC-02 · đổi giờ trùng nơi khác: version +1, cảnh báo có giờ gợi ý, nơi khác giữ giờ', () async {
    final before = _ok(await repo.load(_trip));
    final edit = _ok(await repo.updateActivity(_trip, _baDuong, const ActivityPatch(version: 1, startTime: 615)));
    final a = _find(edit.itinerary, _baDuong);

    expect(a.version, 2);
    expect(a.startTime, 615);
    expect(a.endTime, 675);
    final overlaps = a.warnings.where((w) => w.type == WarningType.timeOverlap).toList();
    expect(overlaps.map((w) => w.relatedActivityId), unorderedEquals([_sonTra, _cham]));
    expect(overlaps.map((w) => w.suggestedStartTime).toSet(), {660});
    expect(edit.changedActivityIds, [_baDuong]);
    expect(edit.undoToken, isNotNull);
    for (final id in [_sonTra, _cham]) {
      expect(_find(edit.itinerary, id).startTime, _find(before, id).startTime);
      expect(_find(edit.itinerary, id).version, _find(before, id).version);
    }
  });

  test('TC-03 · không còn giờ trống trong giờ mở cửa: không có giờ gợi ý', () {
    ItineraryActivity act(String id, int start) => ItineraryActivity(
          id: id,
          version: 1,
          position: 1,
          kind: ActivityKind.attraction,
          date: _day1,
          startTime: start,
          endTime: start + 60,
          durationMinutes: 60,
          isPinned: false,
          warnings: const [],
          place: ActivityPlace(
            id: 'p-$id',
            origin: PlaceOrigin.catalog,
            type: ActivityKind.attraction,
            name: id,
            destinationId: 'd',
            openingHours: OpeningHours(
              status: DataStatus.known,
              weekly: [
                for (var d = 1; d <= 7; d++)
                  OpeningDay(dayOfWeek: d, isClosed: false, periods: const [OpeningPeriod(open: 480, close: 540)]),
              ],
            ),
            price: const PlacePrice(status: DataStatus.unknown),
          ),
        );
    final a = act('a', 480);
    final b = act('b', 480);
    expect(suggestStartTime(a, [a, b]), isNull);
    final warnings = computeWarnings(a, [a, b]);
    expect(warnings.single.type, WarningType.timeOverlap);
    expect(warnings.single.suggestedStartTime, isNull);
  });

  test('giờ gợi ý gần nhất: lệch ±15 phút dần, trong giờ mở cửa', () async {
    final it = _ok(await repo.load(_trip));
    final day = it.days.first.activities;
    expect(suggestStartTime(_find(it, _cham), day), 630);
    expect(suggestStartTime(_find(it, _sonTra), day), 480);
  });

  group('TC-04 · lỗi', () {
    test('version cũ ⇒ 409', () async {
      await repo.load(_trip);
      final f = _err(await repo.updateActivity(_trip, _cham, const ActivityPatch(version: 1, isPinned: true)));
      expect((f as ApiFailure).code, 'ITINERARY_ACTIVITY_VERSION_CONFLICT');
      expect(f.displayMessage, 'Hoạt động này vừa được người khác sửa.');
    });

    test('id không có ⇒ 404', () async {
      final f = _err(await repo.updateActivity(_trip, 'khong-co', const ActivityPatch(version: 1, isPinned: true)));
      expect((f as ApiFailure).code, 'ITINERARY_ACTIVITY_NOT_FOUND');
    });

    test('mất mạng, lỗi máy chủ cho mọi hàm', () async {
      for (final mode in [MockScenario.offline, MockScenario.error]) {
        scenario = mode;
        final matcher = mode == MockScenario.offline ? isA<OfflineFailure>() : isA<ServerFailure>();
        expect(_err(await repo.load(_trip)), matcher);
        expect(_err(await repo.updateActivity(_trip, _cham, const ActivityPatch(version: 2))), matcher);
        expect(_err(await repo.reorderDay(_trip, _day1, const [])), matcher);
        expect(_err(await repo.deleteActivity(_trip, _cham, 2)), matcher);
        expect(_err(await repo.undo(_trip, 'x')), matcher);
      }
    });

    test('máy khác vừa sửa ⇒ version cũ của app bị từ chối', () async {
      await repo.load(_trip);
      await repo.simulateRemoteEdit(_trip, _cham);
      final f = _err(await repo.updateActivity(_trip, _cham, const ActivityPatch(version: 2, isPinned: true)));
      expect((f as ApiFailure).code, 'ITINERARY_ACTIVITY_VERSION_CONFLICT');
    });

    test('chuyển sang ngày không có trong lịch ⇒ 422', () async {
      await repo.load(_trip);
      final f = _err(await repo.updateActivity(_trip, _cham, ActivityPatch(version: 2, date: DateTime(2027, 2, 1))));
      expect((f as ApiFailure).code, 'ITINERARY_VALIDATION_FAILED');
    });
  });

  group('TC-05 · đổi thứ tự, xoá, hoàn tác', () {
    test('đổi thứ tự giữ giờ; hoàn tác về đúng thứ tự cũ', () async {
      await repo.load(_trip);
      final edit = _ok(await repo.reorderDay(_trip, _day1, const [
        (activityId: _baDuong, version: 1),
        (activityId: _sonTra, version: 3),
        (activityId: _cham, version: 2),
      ]));
      final day = edit.itinerary.days.first.activities;
      expect(day.map((a) => a.id), [_baDuong, _sonTra, _cham]);
      expect(day.map((a) => a.position), [1, 2, 3]);
      expect(day.map((a) => a.startTime), [720, 510, 600]);
      expect(edit.itinerary.days.first.legs.map((l) => (l.fromActivityId, l.toActivityId)),
          [(_baDuong, _sonTra), (_sonTra, _cham)]);

      final back = _ok(await repo.undo(_trip, edit.undoToken!));
      expect(back.itinerary.days.first.activities.map((a) => a.id), [_sonTra, _cham, _baDuong]);
      expect(back.undoToken, isNull);
    });

    test('danh sách thứ tự thiếu hoạt động ⇒ 422 ORDER_MISMATCH', () async {
      await repo.load(_trip);
      final f = _err(await repo.reorderDay(_trip, _day1, const [(activityId: _sonTra, version: 3)]));
      expect((f as ApiFailure).code, 'ITINERARY_VALIDATION_FAILED');
      expect(f.fieldErrors.single.code, 'ITINERARY_ORDER_MISMATCH');
    });

    test('xoá rồi hoàn tác: hoạt động về đúng chỗ', () async {
      await repo.load(_trip);
      final edit = _ok(await repo.deleteActivity(_trip, _cham, 2));
      expect(edit.itinerary.find(_cham), isNull);
      expect(edit.itinerary.days.first.activities.map((a) => a.position), [1, 2]);

      final back = _ok(await repo.undo(_trip, edit.undoToken!));
      expect(back.itinerary.days.first.activities.map((a) => a.id), [_sonTra, _cham, _baDuong]);
      expect(_find(back.itinerary, _cham).startTime, 600);
    });

    test('hoàn tác sau khi hoạt động bị sửa tiếp ⇒ 409 UNDO_CONFLICT, lịch giữ nguyên', () async {
      await repo.load(_trip);
      final edit = _ok(await repo.updateActivity(_trip, _sonTra, const ActivityPatch(version: 3, isPinned: false)));
      await repo.simulateRemoteEdit(_trip, _sonTra);
      final f = _err(await repo.undo(_trip, edit.undoToken!));
      expect((f as ApiFailure).code, 'ITINERARY_UNDO_CONFLICT');
      expect(_find(_ok(await repo.load(_trip)), _sonTra).isPinned, isFalse);
    });

    test('hoàn tác sau 30 giây ⇒ 410; mã dùng một lần', () async {
      await repo.load(_trip);
      final a = _ok(await repo.updateActivity(_trip, _sonTra, const ActivityPatch(version: 3, isPinned: false)));
      now = now.add(const Duration(seconds: 31));
      expect((_err(await repo.undo(_trip, a.undoToken!)) as ApiFailure).code, 'ITINERARY_UNDO_EXPIRED');

      final b = _ok(await repo.updateActivity(_trip, _sonTra, const ActivityPatch(version: 4, isPinned: true)));
      _ok(await repo.undo(_trip, b.undoToken!));
      expect((_err(await repo.undo(_trip, b.undoToken!)) as ApiFailure).code, 'ITINERARY_UNDO_NOT_FOUND');
    });

    test('chuyển ngày: vào ngày đích đúng chỗ theo giờ', () async {
      await repo.load(_trip);
      final edit = _ok(await repo.updateActivity(_trip, _baDuong, ActivityPatch(version: 1, date: DateTime(2027, 1, 12))));
      expect(edit.itinerary.days[2].activities.map((a) => a.id),
          ['01900000-0000-7000-8000-0000000a1005', _baDuong]);
      expect(edit.itinerary.days.first.activities.map((a) => a.id), [_sonTra, _cham]);
      final back = _ok(await repo.undo(_trip, edit.undoToken!));
      expect(back.itinerary.days.first.activities.map((a) => a.id), [_sonTra, _cham, _baDuong]);
      expect(back.itinerary.days[2].activities, hasLength(1));
    });
  });

  group('nguồn cục bộ', () {
    test('chuyến khác đọc từ LocalItinerarySource và ghi ngược mỗi lần sửa', () async {
      final local = _MemorySource();
      final r = FakeItineraryRepository(local: local, scenario: () => scenario, now: () => now);
      final it = _ok(await r.load('7'));
      expect(it.days.single.activities.single.id, '1');
      _ok(await r.updateActivity('7', '1', const ActivityPatch(version: 1, isPinned: true)));
      final written = local.data['7']!;
      final act = ((written['days'] as List).single as Map)['activities'] as List;
      expect((act.single as Map)['isPinned'], isTrue);
      expect((act.single as Map)['version'], 2);
      expect(_err(await r.load('khong-co')), isA<ApiFailure>());
    });
  });
}

class _MemorySource implements LocalItinerarySource {
  final data = <String, Map<String, Object?>>{
    '7': {
      'tripId': '7',
      'version': 1,
      'days': [
        {
          'date': '2026-12-25',
          'dayIndex': 1,
          'destinationId': 'local',
          'activities': [
            {
              'id': '1',
              'version': 1,
              'position': 1,
              'kind': 'attraction',
              'date': '2026-12-25',
              'startTime': '08:00',
              'endTime': '10:00',
              'durationMinutes': 120,
              'isPinned': false,
              'warnings': <Object?>[],
              'place': {
                'id': 'local-1',
                'origin': 'catalog',
                'type': 'attraction',
                'name': 'Phố cổ',
                'destinationId': 'local',
                'rating': null,
                'ratingCount': null,
                'openingHours': {'status': 'unknown', 'weekly': null, 'closedDates': <Object?>[]},
                'price': {'amountVnd': null, 'status': 'unknown'},
                'providerUrl': null,
              },
            },
          ],
          'legs': <Object?>[],
        },
      ],
    },
  };

  @override
  Map<String, Object?>? read(String tripId) => data[tripId];

  @override
  void write(String tripId, Map<String, Object?> itinerary) => data[tripId] = itinerary;
}
