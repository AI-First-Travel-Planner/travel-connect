// TASK-051 · TC-01 → TC-06, TC-10: `RemoteItineraryRepository` trên `ApiClient` với adapter giả
// (itinerary-api v0.11 §2.7, §3.3, §3.4, §3.9; field RD §3.3 đọc là tuỳ chọn).
// TASK-124 · TC-T124-1, 2: `isManuallyEdited`, `DiningOption.meal`, `isSelected` (v0.13 §3.4, §3.7).
// TASK-142 · TC-T142-1 → 6: `Place.coverPhoto` trong lịch trình (place-api v0.4 §3.1, §3.7).
// TASK-029 · journal 2026-12-31-noi-issue-114-115.md: ghi chú, ngân sách, dự phòng (v0.21 §2.9, §2.13).

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/stay_choices/domain/stay_choices.dart';
import 'package:travel_connect/features/itinerary/data/dto/itinerary_dto.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_api.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_optimization.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _destId = '01900000-0000-7000-8000-000000000002';

Map<String, dynamic> _place(String type, {String name = 'Bán đảo Sơn Trà'}) => {
  'id': '01900000-0000-7000-8000-0000000e0201',
  'destinationId': _destId,
  'type': type,
  'name': name,
  'rating': null,
  'ratingCount': null,
  'openingHours': {'status': 'unknown', 'weekly': null, 'closedDates': <String>[]},
  'price': {'amountVnd': null, 'status': 'unknown', 'unit': 'per_person', 'isEstimate': true},
  'providerUrl': null,
};

/// Một `Activity` đúng shape v0.11 (`ItineraryResponse` của backend `47385e4`): không có field RD.
Map<String, dynamic> _activity(
  String id,
  String start,
  String end, {
  String type = 'attraction',
  Map<String, dynamic> extra = const {},
}) => {
  'id': id,
  'date': '2026-12-01',
  'startTime': start,
  'endTime': end,
  'place': _place(type),
  'isPinned': false,
  'isManuallyEdited': false,
  'warnings': <Object?>[],
  ...extra,
};

Map<String, dynamic> _itinerary(List<Map<String, dynamic>> days) => {
  'success': true,
  'data': {
    'tripId': _tripId,
    'version': 4,
    'sourceOptionKind': 'valid',
    'timezone': 'Asia/Ho_Chi_Minh',
    'days': days,
    'unscheduledSuggestions': <Object?>[],
    'lodgingOptions': <Object?>[],
    'costEstimate': null,
    'mismatch': null,
    'selectedAt': '2026-12-20T07:05:30Z',
    'updatedAt': '2026-12-20T07:05:30Z',
  },
};

Map<String, dynamic> _day(String date, int index, List<Map<String, dynamic>> activities) => {
  'date': date,
  'dayIndex': index,
  'destinationId': _destId,
  'isIntercityTravelDay': false,
  'activities': activities,
  'legs': <Object?>[],
  'diningOptions': <Object?>[],
};

Map<String, dynamic> _error(String code, {String messageVi = 'Lỗi.'}) => {
  'success': false,
  'error': {
    'code': code,
    'messageVi': messageVi,
    'details': {'correlationId': 'c-1'},
  },
};

(RemoteItineraryRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  return (RemoteItineraryRepository(api: ItineraryApi(client)), adapter);
}

void main() {
  test('TC-01: body shape v0.11 không có field RD → suy kind, position, version; note, ngân sách, dự phòng null', () async {
    final (repo, _) = _repo(
      (_) => _json(
        _itinerary([
          _day('2026-12-01', 1, [
            _activity('a-1', '08:30', '10:30'),
            _activity('a-2', '11:00', '12:15', type: 'dining'),
          ]),
        ]),
      ),
    );

    final it = ((await repo.load(_tripId)) as Ok<Itinerary>).value;

    expect(it.tripId, _tripId);
    expect(it.version, 4);
    final acts = it.days.single.activities;
    expect(acts.map((a) => a.id), ['a-1', 'a-2']);
    expect(acts.map((a) => a.kind), [ActivityKind.attraction, ActivityKind.dining]);
    expect(acts.map((a) => a.position), [1, 2]);
    expect(acts.map((a) => a.version), [4, 4]);
    expect(acts.map((a) => a.durationMinutes), [120, 75]);
    expect(acts.first.startTime, 8 * 60 + 30);
    expect(acts.first.endTime, 10 * 60 + 30);
    expect(acts.first.place.name, 'Bán đảo Sơn Trà');
    expect(acts.every((a) => a.note == null && a.budgetVnd == null && a.backup == null), isTrue);
  });

  test('TC-02: body có field RD → ưu tiên giá trị máy chủ gửi', () async {
    final (repo, _) = _repo(
      (_) => _json(
        _itinerary([
          _day('2026-12-01', 1, [
            _activity(
              'a-1',
              '08:30',
              '10:30',
              extra: {'kind': 'dining', 'version': 9, 'position': 1, 'note': 'Đặt bàn', 'budgetVnd': 200000},
            ),
          ]),
        ]),
      ),
    );

    final a = ((await repo.load(_tripId)) as Ok<Itinerary>).value.days.single.activities.single;

    expect(a.kind, ActivityKind.dining);
    expect(a.version, 9);
    expect(a.note, 'Đặt bàn');
    expect(a.budgetVnd, 200000);
  });

  test('TC-03: ngày không có hoạt động vẫn có; place.type lạ → unknown, không lỗi', () async {
    final (repo, _) = _repo(
      (_) => _json(
        _itinerary([
          _day('2026-12-01', 1, [_activity('a-1', '09:00', '10:00', type: 'spa')]),
          _day('2026-12-02', 2, []),
        ]),
      ),
    );

    final it = ((await repo.load(_tripId)) as Ok<Itinerary>).value;

    expect(it.days, hasLength(2));
    expect(it.days.last.activities, isEmpty);
    expect(it.days.last.date, DateTime(2026, 12, 2));
    expect(it.days.first.activities.single.kind, ActivityKind.unknown);
  });

  test('TC-04: load gọi đúng một GET /api/app/v1/itinerary/trips/{tripId}/itinerary, không body', () async {
    final (repo, adapter) = _repo((_) => _json(_itinerary([])));

    await repo.load(_tripId);

    expect(adapter.requests, hasLength(1));
    final r = adapter.requests.single;
    expect(r.method, 'GET');
    expect(r.uri.path, '/api/app/v1/itinerary/trips/$_tripId/itinerary');
    expect(r.data, isNull);
    expect(ItineraryApiPaths.itinerary(_tripId), '/api/app/v1/itinerary/trips/$_tripId/itinerary');
  });

  group('TC-05: lỗi giữ nguyên Failure của ApiClient', () {
    test('404 ITINERARY_NOT_FOUND', () async {
      final (repo, _) = _repo((_) => _json(_error('ITINERARY_NOT_FOUND'), status: 404));
      final failure = ((await repo.load(_tripId)) as Err).failure;
      expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', 'ITINERARY_NOT_FOUND'));
    });

    test('404 TRIP_NOT_FOUND', () async {
      final (repo, _) = _repo((_) => _json(_error('TRIP_NOT_FOUND'), status: 404));
      final failure = ((await repo.load(_tripId)) as Err).failure;
      expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', 'TRIP_NOT_FOUND'));
    });

    test('mất mạng', () async {
      final (repo, _) = _repo((o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError));
      expect(((await repo.load(_tripId)) as Err).failure, isA<OfflineFailure>());
    });

    test('500', () async {
      final (repo, _) = _repo((_) => _json(_error('COMMON_INTERNAL_ERROR'), status: 500));
      expect(((await repo.load(_tripId)) as Err).failure, isA<ServerFailure>());
    });
  });

  test('TC-05 (b): body lạ (giờ sai dạng) → ServerFailure, không ném exception (rule 04)', () async {
    final (repo, _) = _repo(
      (_) => _json(
        _itinerary([
          _day('2026-12-01', 1, [_activity('a-1', 'xx', '10:30')]),
        ]),
      ),
    );

    expect(((await repo.load(_tripId)) as Err).failure, isA<ServerFailure>());
  });

  test('TC-01 (b): giờ kết thúc trước giờ bắt đầu → thời lượng chưa biết (null), không âm', () async {
    final (repo, _) = _repo(
      (_) => _json(
        _itinerary([
          _day('2026-12-01', 1, [_activity('a-1', '22:00', '01:00')]),
        ]),
      ),
    );

    final a = ((await repo.load(_tripId)) as Ok<Itinerary>).value.days.single.activities.single;
    expect(a.durationMinutes, isNull);
  });

  test('TC-06: mọi hàm sửa trả UnsupportedFailure, không gửi request nào', () async {
    final (repo, adapter) = _repo((_) => _json(_itinerary([])));
    final date = DateTime(2026, 12, 1);

    final results = <Result<Object?>>[
      // TASK-120 §11 A6 (Type B, Sang chốt 27/12): patch chỉ có `isPinned` nay gọi `PATCH`, xem TC-04 bên dưới.
      // TASK-029 (Type B, contract v0.21): ghi chú, ngân sách, dự phòng và `swapBackup` cũng đã có route.
      await repo.updateActivity(_tripId, 'a-1', const ActivityPatch(version: 1)),
      await repo.updateActivity(_tripId, 'a-1', const ActivityPatch(version: 1, startTime: 600)),
      await repo.updateActivity(_tripId, 'a-1', const ActivityPatch(version: 1, isPinned: true, durationMinutes: 60)),
      await repo.deleteActivity(_tripId, 'a-1', 1),
      await repo.reorderDay(_tripId, date, const [(activityId: 'a-1', version: 1)]),
      await repo.undo(_tripId, 'u-1'),
      await repo.searchPlaces(_tripId),
    ];

    for (final r in results) {
      expect((r as Err).failure, isA<UnsupportedFailure>());
    }
    expect(adapter.requests, isEmpty);
  });

  group('TASK-120 · cố định qua PATCH (v0.13 §2.9)', () {
    const pin = ActivityPatch(version: 4, isPinned: true);

    test('TC-04: đúng một PATCH, thân chỉ có version và isPinned; trả lịch phản hồi', () async {
      final (repo, adapter) = _repo(
        (_) => _json(
          _itinerary([
            _day('2026-12-01', 1, [_activity('a-1', '08:30', '10:30', extra: {'isPinned': true})]),
          ]),
        ),
      );

      final result = await repo.updateActivity(_tripId, 'a-1', pin);

      final r = adapter.requests.single;
      expect((r.method, r.uri.path), ('PATCH', '/api/app/v1/itinerary/trips/$_tripId/itinerary/activities/a-1'));
      expect(r.data, {'version': 4, 'isPinned': true});
      expect((result as Ok<ItineraryEdit>).value.itinerary.find('a-1')!.activity.isPinned, isTrue);
    });

    test('TC-06: lỗi giữ nguyên Failure của ApiClient', () async {
      for (final (code, status) in [('ITINERARY_VERSION_CONFLICT', 409), ('ITINERARY_ACTIVITY_NOT_FOUND', 404)]) {
        final (repo, _) = _repo((_) => _json(_error(code), status: status));
        final failure = ((await repo.updateActivity(_tripId, 'a-1', pin)) as Err).failure;
        expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', code));
      }
      final (repo, _) = _repo((o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError));
      expect(((await repo.updateActivity(_tripId, 'a-1', pin)) as Err).failure, isA<OfflineFailure>());
    });
  });

  group('TASK-029 · ghi chú, ngân sách, dự phòng (v0.21 §2.9, §2.13)', () {
    // Mỗi lần gọi một thân mới: thân phản hồi chỉ đọc được một lần.
    ResponseBody reply(RequestOptions _) => _json(
      _itinerary([
        _day('2026-12-01', 1, [
          _activity('a-1', '08:30', '10:30', extra: {
            'note': 'Mang áo khoác',
            'budgetVnd': 450000,
            'backup': {'place': _place('attraction', name: 'Chùa Linh Ứng')},
          }),
        ]),
      ]),
    );

    test('mỗi field một PATCH, thân chỉ có version và field vừa đổi; null là xoá', () async {
      for (final (patch, body) in <(ActivityPatch, Map<String, Object?>)>[
        (const ActivityPatch(version: 4, note: (value: 'Mang áo khoác')), {'version': 4, 'note': 'Mang áo khoác'}),
        (const ActivityPatch(version: 4, note: (value: null)), {'version': 4, 'note': null}),
        (const ActivityPatch(version: 4, budgetVnd: (value: 450000)), {'version': 4, 'budgetVnd': 450000}),
        (const ActivityPatch(version: 4, budgetVnd: (value: null)), {'version': 4, 'budgetVnd': null}),
        (const ActivityPatch(version: 4, backupPlaceId: (value: 'p-9')), {'version': 4, 'backupPlaceId': 'p-9'}),
        (const ActivityPatch(version: 4, backupPlaceId: (value: null)), {'version': 4, 'backupPlaceId': null}),
      ]) {
        final (repo, adapter) = _repo(reply);

        final result = await repo.updateActivity(_tripId, 'a-1', patch);

        final r = adapter.requests.single;
        expect((r.method, r.uri.path), ('PATCH', '/api/app/v1/itinerary/trips/$_tripId/itinerary/activities/a-1'));
        expect(r.data, body);
        final activity = (result as Ok<ItineraryEdit>).value.itinerary.find('a-1')!.activity;
        expect((activity.note, activity.budgetVnd, activity.backup?.name), ('Mang áo khoác', 450000, 'Chùa Linh Ứng'));
      }
    });

    test('đổi sang dự phòng: POST backup-swap, thân chỉ có version, không Idempotency-Key', () async {
      final (repo, adapter) = _repo(reply);

      final result = await repo.swapBackup(_tripId, 'a-1', 4);

      final r = adapter.requests.single;
      expect(
        (r.method, r.uri.path),
        ('POST', '/api/app/v1/itinerary/trips/$_tripId/itinerary/activities/a-1/backup-swap'),
      );
      expect(r.data, {'version': 4});
      expect(r.headers.keys.map((k) => k.toLowerCase()), isNot(contains('idempotency-key')));
      expect((result as Ok<ItineraryEdit>).value.changedActivityIds, ['a-1']);
    });

    test('nơi để chọn dự phòng: danh sách của điểm đến, lọc theo loại', () async {
      final (repo, adapter) = _repo((_) => _json({'success': true, 'data': [_place('dining', name: 'Quán A')]}));

      final result = await repo.searchPlaces(_tripId, kind: ActivityKind.dining, destinationId: _destId);

      final uri = adapter.requests.single.uri;
      expect(uri.path, '/api/app/v1/place/destinations/$_destId/places');
      expect(uri.queryParameters['type'], 'dining');
      final found = (result as Ok<List<PlaceCandidate>>).value.single;
      expect((found.kind, found.place.name), (ActivityKind.dining, 'Quán A'));
    });

    test('lỗi giữ nguyên Failure: chưa có dự phòng, dự phòng ngoài chuyến, xung đột, mất mạng', () async {
      for (final (code, status) in [
        ('ITINERARY_NO_BACKUP', 422),
        ('ITINERARY_BACKUP_OUTSIDE_TRIP', 422),
        ('ITINERARY_VERSION_CONFLICT', 409),
      ]) {
        final (repo, _) = _repo((_) => _json(_error(code), status: status));
        final failure = ((await repo.swapBackup(_tripId, 'a-1', 4)) as Err).failure;
        expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', code));
      }
      final (repo, _) = _repo((o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError));
      expect(((await repo.swapBackup(_tripId, 'a-1', 4)) as Err).failure, isA<OfflineFailure>());
    });
  });

  group('TASK-052 · Day.legs[] (v0.11 §3.6)', () {
    Map<String, dynamic> leg(String id, {Object? scope = 'intracity', Object? distance, String? mode, String? to}) => {
      'id': id,
      'scope': ?scope,
      'fromActivityId': null,
      'toActivityId': to,
      'fromDestinationId': _destId,
      'toDestinationId': _destId,
      'transportMode': mode,
      'distance': ?distance,
      'duration': {'minutes': 7, 'status': 'known'},
      'cost': {'amountVnd': null, 'status': 'unknown'},
      'source': {'name': 'x', 'isEstimate': true, 'updatedAt': '2026-12-20T07:05:30Z'},
      'routeStatus': 'available',
    };

    Future<List<ItineraryLeg>> load(List<Map<String, dynamic>> legs) async {
      final day = _day('2026-12-01', 1, [_activity('a-1', '08:00', '09:00'), _activity('a-2', '11:30', '12:30')])
        ..['legs'] = legs;
      final (repo, _) = _repo((_) => _json(_itinerary([day])));
      return ((await repo.load(_tripId)) as Ok<Itinerary>).value.days.single.legs;
    }

    test('TC-01: đọc scope, distance, transportMode', () async {
      final legs = await load([
        leg('l-1', distance: {'meters': 600, 'status': 'known'}, mode: 'walking', to: 'a-2'),
        leg('l-2', distance: {'meters': null, 'status': 'unknown'}, mode: 'motorbike', to: 'a-2'),
        leg('l-3', scope: 'intercity', distance: {'meters': 120000, 'status': 'known'}, mode: 'coach'),
      ]);

      expect(legs.map((l) => l.distanceMeters), [600, null, 120000]);
      expect(legs.map((l) => l.transportMode), [TransportMode.walking, TransportMode.motorbike, TransportMode.coach]);
      expect(legs.map((l) => l.scope), [LegScope.intracity, LegScope.intracity, LegScope.intercity]);
      expect(legs.first.toActivityId, 'a-2');
    });

    test('TC-01 (b): status unknown mà vẫn có meters → distanceMeters null, không lấy số', () async {
      final legs = await load([leg('l-1', distance: {'meters': 0, 'status': 'unknown'}, to: 'a-2')]);
      expect(legs.single.distanceMeters, isNull);
    });

    test('TC-02: không có distance, scope lạ → đọc thành công, distance null, scope intercity', () async {
      final legs = await load([leg('l-1', scope: 'x', to: 'a-2'), leg('l-2', scope: null, to: 'a-2')]);

      expect(legs.map((l) => l.distanceMeters), [null, null]);
      expect(legs.map((l) => l.scope), [LegScope.intercity, LegScope.intercity]);
    });
  });

  group('TASK-124 · isManuallyEdited, DiningOption.meal, isSelected (v0.13 §3.4, §3.7)', () {
    test('TC-T124-1: isManuallyEdited true đọc là true; vắng field đọc là false', () async {
      final missing = _activity('a-2', '11:00', '12:00')..remove('isManuallyEdited');
      final (repo, _) = _repo(
        (_) => _json(
          _itinerary([
            _day('2026-12-01', 1, [
              _activity('a-1', '08:00', '09:00', extra: {'isManuallyEdited': true}),
              missing,
            ]),
          ]),
        ),
      );

      final acts = ((await repo.load(_tripId)) as Ok<Itinerary>).value.days.single.activities;

      expect(acts.map((a) => a.isManuallyEdited), [true, false]);
    });

    test('TC-T124-2: quán có meal, isSelected; meal lạ → null; vắng isSelected → false', () async {
      Map<String, dynamic> dining(String id, int rank, String meal, {bool? isSelected}) => {
        'rank': rank,
        'meal': meal,
        'isSelected': ?isSelected,
        'isUsedForCost': false,
        'place': {
          'id': id,
          'name': 'Quán $id',
          'price': {'amountVnd': null, 'status': 'unknown', 'unit': 'per_person'},
        },
        'distance': null,
      };
      final day = _day('2026-12-01', 1, [_activity('a-1', '08:00', '09:00')])
        ..['diningOptions'] = [
          dining('d1', 1, 'dinner', isSelected: true),
          dining('d2', 2, 'dinner', isSelected: false),
          dining('d3', 1, 'brunch'),
        ];
      final (repo, _) = _repo((_) => _json(_itinerary([day])));

      final options = ((await repo.load(_tripId)) as Ok<Itinerary>).value.days.single.diningOptions;
      final byId = {for (final o in options) o.id: o};

      expect(byId['d1']!.meal, DiningMeal.dinner);
      expect(byId['d1']!.isSelected, isTrue);
      expect(byId['d2']!.meal, DiningMeal.dinner);
      expect(byId['d2']!.isSelected, isFalse);
      expect(byId['d3']!.meal, isNull);
      expect(byId['d3']!.isSelected, isFalse);
    });
  });

  test('TC-10: devOverrides và remoteOverrides gắn RemoteItineraryRepository', () {
    for (final overrides in [devOverrides, remoteOverrides]) {
      final container = ProviderContainer(overrides: overrides);
      addTearDown(container.dispose);
      expect(container.read(itineraryRepositoryProvider), isA<RemoteItineraryRepository>());
      // TASK-123 FR-T123-2: tối ưu gắn cho cả bản dev lẫn staging.
      expect(container.read(itineraryOptimizeRepositoryProvider), isA<RemoteItineraryRepository>());
    }
  });

  group('TASK-123 · xem trước tối ưu (v0.13 §2.10, §3.12)', () {
    const a2001 = '01900000-0000-7000-8000-0000000a2001';
    const a2002 = '01900000-0000-7000-8000-0000000a2002';
    const a2003 = '01900000-0000-7000-8000-0000000a2003';

    Map<String, dynamic> optimization({String outcome = 'improved', String day2Status = 'changed'}) => {
      'success': true,
      'data': {
        'baseVersion': 5,
        'goal': 'less_travel_time',
        'outcome': outcome,
        'travelMinutes': {'before': 95, 'after': 70},
        'days': [
          {
            'date': '2026-12-01',
            'dayIndex': 1,
            'status': 'skipped',
            'skipReason': 'not_upcoming',
            'travelMinutes': null,
            'activities': <Object?>[],
          },
          {
            'date': '2026-12-02',
            'dayIndex': 2,
            'status': day2Status,
            'skipReason': null,
            'travelMinutes': {'before': 60, 'after': 35},
            'activities': [
              {'activityId': a2001, 'startTime': '08:30', 'endTime': '10:00', 'previousStartTime': '08:30', 'isHeld': true},
              {'activityId': a2003, 'startTime': '10:15', 'endTime': '11:15', 'previousStartTime': '13:40', 'isHeld': false},
              {'activityId': a2002, 'startTime': '13:30', 'endTime': '15:00', 'previousStartTime': '10:20', 'isHeld': false},
            ],
          },
          {
            'date': '2026-12-03',
            'dayIndex': 3,
            'status': 'unchanged',
            'skipReason': null,
            'travelMinutes': {'before': 35, 'after': 35},
            'activities': <Object?>[],
          },
        ],
      },
    };

    test('TC-01: đúng một POST …/optimizations, thân {version, goal}, không Idempotency-Key; đọc đủ kết quả', () async {
      final (repo, adapter) = _repo((_) => _json(optimization()));

      final result = await repo.preview(_tripId, 5);

      expect(adapter.requests, hasLength(1));
      final r = adapter.requests.single;
      expect(r.method, 'POST');
      expect(r.uri.path, '/api/app/v1/itinerary/trips/$_tripId/itinerary/optimizations');
      expect(r.data, {'version': 5, 'goal': 'less_travel_time'});
      expect(r.headers.keys.map((k) => k.toLowerCase()), isNot(contains('idempotency-key')));

      final opt = (result as Ok<ItineraryOptimization>).value;
      expect(opt.baseVersion, 5);
      expect(opt.outcome, OptimizationOutcome.improved);
      expect(opt.days, hasLength(3));
      expect(opt.days.first.status, OptimizedDayStatus.skipped);
      expect(opt.days.first.skipReason, OptimizationSkipReason.notUpcoming);
      expect(opt.days.first.travelMinutes, isNull);
      final day2 = opt.days[1];
      expect((day2.date, day2.dayIndex, day2.status), (DateTime(2026, 12, 2), 2, OptimizedDayStatus.changed));
      expect((day2.travelMinutes!.before, day2.travelMinutes!.after), (60, 35));
      expect(day2.activities, hasLength(3));
      final moved = day2.activities.singleWhere((a) => a.activityId == a2003);
      expect((moved.startTime, moved.endTime, moved.previousStartTime, moved.isHeld), (615, 675, 820, false));
      expect(day2.activities.first.isHeld, isTrue);
    });

    group('TC-02: body lạ và lỗi', () {
      test('(a) outcome lạ → ServerFailure', () async {
        final (repo, _) = _repo((_) => _json(optimization(outcome: 'faster')));
        expect(((await repo.preview(_tripId, 5)) as Err).failure, isA<ServerFailure>());
      });

      test('(b) days[].status lạ → ServerFailure', () async {
        final (repo, _) = _repo((_) => _json(optimization(day2Status: 'moved')));
        expect(((await repo.preview(_tripId, 5)) as Err).failure, isA<ServerFailure>());
      });

      test('(c) 409 ITINERARY_VERSION_CONFLICT → ApiFailure đúng code', () async {
        final (repo, _) = _repo((_) => _json(_error('ITINERARY_VERSION_CONFLICT'), status: 409));
        final failure = ((await repo.preview(_tripId, 5)) as Err).failure;
        expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', 'ITINERARY_VERSION_CONFLICT'));
      });

      test('(d) 404 ITINERARY_NOT_FOUND → ApiFailure đúng code', () async {
        final (repo, _) = _repo((_) => _json(_error('ITINERARY_NOT_FOUND'), status: 404));
        final failure = ((await repo.preview(_tripId, 5)) as Err).failure;
        expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', 'ITINERARY_NOT_FOUND'));
      });

      test('(e) mất mạng → OfflineFailure', () async {
        final (repo, _) = _repo((o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError));
        expect(((await repo.preview(_tripId, 5)) as Err).failure, isA<OfflineFailure>());
      });
    });

    test('TC-02 (f): GET có isManuallyEdited, timezone, mismatch.isMismatched → entity mang đúng giá trị', () async {
      final body = _itinerary([
        _day('2026-12-01', 1, [_activity('a-1', '08:30', '10:30', extra: {'isManuallyEdited': true})]),
      ]);
      (body['data'] as Map<String, dynamic>)['mismatch'] = {'isMismatched': true, 'reasons': <Object?>[]};
      final (repo, _) = _repo((_) => _json(body));

      final it = ((await repo.load(_tripId)) as Ok<Itinerary>).value;

      expect(it.days.single.activities.single.isManuallyEdited, isTrue);
      expect(it.timezone, 'Asia/Ho_Chi_Minh');
      expect(it.isMismatched, isTrue);
    });

    test('TC-02 (g): GET thiếu cả ba field → false, null, false', () async {
      final body = _itinerary([
        _day('2026-12-01', 1, [_activity('a-1', '08:30', '10:30')]),
      ]);
      final data = body['data'] as Map<String, dynamic>
        ..remove('timezone')
        ..remove('mismatch');
      (((data['days'] as List).single as Map)['activities'] as List).single.remove('isManuallyEdited');
      final (repo, _) = _repo((_) => _json(body));

      final it = ((await repo.load(_tripId)) as Ok<Itinerary>).value;

      expect(it.days.single.activities.single.isManuallyEdited, isFalse);
      expect(it.timezone, isNull);
      expect(it.isMismatched, isFalse);
    });
  });

  group('TASK-142 · Place.coverPhoto (place-api v0.4 §3.1, §3.7)', () {
    const photo = {
      'url': 'https://media.example/p1.jpg',
      'width': 320,
      'height': 320,
      'author': 'Chainwit.',
      'license': 'CC BY 4.0',
    };

    Map<String, dynamic> place(Map<String, dynamic> extra) => {
      ..._place('attraction'),
      'openingHours': {
        'status': 'known',
        'weekly': [
          {
            'dayOfWeek': 2,
            'isClosed': false,
            'periods': [
              {'open': '08:00', 'close': '17:00'},
            ],
          },
        ],
        'closedDates': <String>[],
      },
      ...extra,
    };

    Future<Result<Itinerary>> load(Map<String, dynamic> extra) {
      final (repo, _) = _repo(
        (_) => _json(
          _itinerary([
            _day('2026-12-01', 1, [
              _activity('a-1', '08:30', '10:30', extra: {'place': place(extra)}),
              _activity('a-2', '11:00', '12:00', extra: {'place': place({'coverPhoto': photo})}),
            ]),
          ]),
        ),
      );
      return repo.load(_tripId);
    }

    /// Ảnh của nơi đầu trượt: chỉ mất ảnh đó, phần còn lại của nơi và ảnh của nơi sau vẫn đọc được.
    Future<void> expectDropped(Map<String, dynamic> extra) async {
      final result = await load(extra);
      expect(result, isA<Ok<Itinerary>>(), reason: '$extra');
      final day = (result as Ok<Itinerary>).value.days.single;
      final [first, second] = [for (final a in day.activities) a.place];
      expect(first.coverPhotoUrl, isNull, reason: '$extra');
      expect(first.name, 'Bán đảo Sơn Trà');
      final period = first.openingHours.periodsOn(day.date)!.single;
      expect((period.open, period.close), (8 * 60, 17 * 60));
      expect(second.coverPhotoUrl, Uri.parse('https://media.example/p1.jpg'));
    }

    test('TC-T142-1: ảnh hợp lệ → coverPhotoUrl', () async {
      final it = ((await load({'coverPhoto': photo})) as Ok<Itinerary>).value;

      expect(it.days.single.activities.first.place.coverPhotoUrl, Uri.parse('https://media.example/p1.jpg'));
    });

    test('TC-T142-2: coverPhoto null hoặc vắng → null', () async {
      await expectDropped({'coverPhoto': null});
      await expectDropped({});
    });

    test('TC-T142-3: coverPhoto sai hình dạng → chỉ mất ảnh đó, lịch vẫn Ok', () async {
      for (final bad in <Object>[
        'https://media.example/p1.jpg',
        [photo],
        {...photo}..remove('url'),
        {...photo, 'width': '320'},
        {...photo}..remove('author'),
      ]) {
        await expectDropped({'coverPhoto': bad});
      }
    });

    test('TC-T142-3 (b): width quá lớn cho số nguyên → chỉ mất ảnh đó', () {
      // Đọc thẳng DTO: `jsonDecode` đổi `1e999` thành vô cực, còn `jsonEncode` của adapter giả không ghi được vô cực.
      final json = jsonDecode('{"url":"https://media.example/p.jpg","width":1e999,"height":320,"author":"A"}');

      final dto = PlaceDto.fromJson(place({'coverPhoto': json}));

      expect(dto.coverPhoto, isNull);
      expect(dto.name, 'Bán đảo Sơn Trà');
    });

    test('TC-T142-4: trượt luật kiểm §6.1 → null', () async {
      for (final change in <Map<String, Object>>[
        {'url': 'http://media.example/p.jpg'},
        {'url': 'https:///p.jpg'},
        {'url': 'https://['},
        {'url': '  '},
        {'author': '  '},
        {'width': 0},
        {'height': -1},
      ]) {
        await expectDropped({
          'coverPhoto': {...photo, ...change},
        });
      }
    });

    test('TC-T142-5: url có khoảng trắng hai đầu → null, không cắt', () async {
      await expectDropped({
        'coverPhoto': {...photo, 'url': '  https://media.example/p.jpg '},
      });
    });

    test('TC-T142-6: toJson không có coverPhoto, URL ký không đi vào JSON app ghi ra', () {
      final dto = PlaceDto.fromJson(place({'coverPhoto': photo}));

      expect(dto.coverPhoto?.url, 'https://media.example/p1.jpg');
      expect(dto.toJson().containsKey('coverPhoto'), isFalse);
    });
  });
}
