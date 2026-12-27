// TASK-051 · TC-01 → TC-06, TC-10: `RemoteItineraryRepository` trên `ApiClient` với adapter giả
// (itinerary-api v0.11 §2.7, §3.3, §3.4, §3.9; field RD §3.3 đọc là tuỳ chọn).
// TASK-124 · TC-T124-1, 2: `isManuallyEdited`, `DiningOption.meal`, `isSelected` (v0.13 §3.4, §3.7).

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
import 'package:travel_connect/features/itinerary/data/itinerary_api.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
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
      await repo.updateActivity(_tripId, 'a-1', const ActivityPatch(version: 1, note: (value: 'x'))),
      await repo.updateActivity(_tripId, 'a-1', const ActivityPatch(version: 1, startTime: 600)),
      await repo.updateActivity(_tripId, 'a-1', const ActivityPatch(version: 1, isPinned: true, durationMinutes: 60)),
      await repo.deleteActivity(_tripId, 'a-1', 1),
      await repo.reorderDay(_tripId, date, const [(activityId: 'a-1', version: 1)]),
      await repo.undo(_tripId, 'u-1'),
      await repo.searchPlaces(_tripId),
      await repo.swapBackup(_tripId, 'a-1', 1),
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
    }
  });
}
