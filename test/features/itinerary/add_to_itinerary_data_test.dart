// TASK-032 · TC-17 → TC-20, TC-31 và phần provider của TC-27: đọc `Place`, tìm nơi, bản nháp `PUT`, đối chiếu lần
// lưu chưa rõ. Adapter HTTP và kho giả chỉ ở test.
// TASK-033 · TC-14, TC-15, TC-18: `POST …/itinerary/activities` cho nơi tự nhập, đối chiếu theo tên.

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_api.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/data/remote_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _destId = '01900000-0000-7000-8000-000000000002';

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

(RemoteItineraryRepository, _Adapter) _remote(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
  addTearDown(client.close);
  return (RemoteItineraryRepository(api: ItineraryApi(client)), adapter);
}

/// Một dòng đúng `PlaceResponse` của backend (`place-api.md` v0.1 §3.1), đủ field kể cả field app không đọc.
Map<String, Object?> _placeRow({Map<String, Object?> extra = const {}}) => {
  'id': 'p-1',
  'destinationId': _destId,
  'type': 'attraction',
  'name': 'Bãi biển Mỹ Khê',
  'coordinates': {'lat': 16.06, 'lng': 108.24},
  'interestTags': ['beach'],
  'dishes': null,
  'openingHours': {
    'status': 'known',
    'weekly': [
      {
        'dayOfWeek': 5,
        'isClosed': false,
        'periods': [
          {'open': '07:00', 'close': '17:30'},
        ],
      },
    ],
    'closedDates': <String>[],
    'source': 'nguồn',
    'updatedAt': null,
  },
  'visitDuration': {'minutes': 45, 'status': 'known', 'source': 'nhập tay', 'updatedAt': null},
  'price': {'amountVnd': 120000, 'status': 'known', 'unit': 'per_person', 'isEstimate': true},
  'rating': 4.6,
  'ratingCount': 12850,
  'providerUrl': null,
  'source': 'nguồn',
  'updatedAt': '2026-10-22T00:00:00Z',
  ...extra,
};

Map<String, Object?> _page(List<Object?> rows) => {
  'success': true,
  'data': rows,
  'pagination': {'limit': 50, 'offset': 0, 'total': rows.length},
};

ActivityPlace _place(String id, {String name = 'Nơi'}) => ActivityPlace(
  id: id,
  origin: PlaceOrigin.unknown,
  type: ActivityKind.attraction,
  name: name,
  destinationId: _destId,
  openingHours: const OpeningHours(status: DataStatus.unknown),
  price: const PlacePrice(status: DataStatus.unknown),
);

ItineraryActivity _act(String id, String placeId, DateTime date, int start, int end, {bool pinned = false}) =>
    ItineraryActivity(
      id: id,
      version: 1,
      position: 1,
      kind: ActivityKind.attraction,
      date: date,
      startTime: start,
      endTime: end,
      durationMinutes: end - start,
      place: _place(placeId),
      isPinned: pinned,
      warnings: const [],
    );

final _d1 = DateTime(2026, 12, 25);
final _d2 = DateTime(2026, 12, 26);
final _d3 = DateTime(2026, 12, 27);

/// Ba ngày: ngày 1 hai hoạt động (một cố định), ngày 2 trống, ngày 3 một hoạt động (TC-19).
Itinerary _itinerary({int version = 5}) => Itinerary(
  tripId: _tripId,
  version: version,
  days: [
    ItineraryDay(
      date: _d1,
      dayIndex: 1,
      destinationId: _destId,
      activities: [
        _act('a-1', 'p-a', _d1, 480, 540, pinned: true),
        _act('a-2', 'p-b', _d1, 600, 660),
      ],
      legs: const [],
    ),
    ItineraryDay(date: _d2, dayIndex: 2, destinationId: _destId, activities: const [], legs: const []),
    ItineraryDay(
      date: _d3,
      dayIndex: 3,
      destinationId: _destId,
      activities: [_act('a-3', 'p-c', _d3, 840, 900)],
      legs: const [],
    ),
  ],
);

/// Lịch sau khi nơi [placeId] đã vào ngày 2, như máy chủ trả.
Itinerary _withAdded(String placeId, {int start = 540, int end = 630, int version = 6}) {
  final base = _itinerary();
  return base.copyWith(
    version: version,
    days: [
      base.days[0],
      base.days[1].copyWith(activities: [_act('a-new', placeId, _d2, start, end)]),
      base.days[2],
    ],
  );
}

Map<String, Object?> _itineraryJson(Itinerary it) => {'success': true, 'data': itineraryToDto(it).toJson()};

/// Kho giả cho tầng state: mỗi lần gọi lấy một phản hồi theo thứ tự.
class _Repo implements ItineraryRepository, ItinerarySaveRepository {
  final loads = <FutureOr<Result<Itinerary>> Function()>[];
  final saves = <FutureOr<Result<Itinerary>> Function()>[];
  final sent = <ItinerarySaveDraft>[];
  var loadCount = 0;

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loadCount++;
    return loads.length > 1 ? loads.removeAt(0)() : loads.single();
  }

  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) async {
    sent.add(draft);
    return saves.removeAt(0)();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<(ProviderContainer, SavedItineraryController)> _controller(_Repo repo) async {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      itineraryRepositoryProvider.overrideWithValue(repo),
      itinerarySaveRepositoryProvider.overrideWithValue(repo),
    ],
  );
  addTearDown(container.dispose);
  // Giữ provider `autoDispose` sống như khi RD-63 đang mở.
  container.listen(savedItineraryProvider(_tripId), (_, _) {});
  await container.read(savedItineraryProvider(_tripId).future);
  return (container, container.read(savedItineraryProvider(_tripId).notifier));
}

(ItinerarySaveDraft, UnclearSave) _adding(String placeId, {Itinerary? base}) {
  final it = base ?? _itinerary();
  return (
    ItinerarySaveDraft.from(it).add(date: _d2, placeId: placeId, startTime: 540, endTime: 630),
    UnclearSave.on(it, placeId: placeId, placeName: 'Nơi mới', date: _d2, startTime: 540, endTime: 630),
  );
}

void main() {
  group('TC-17 · đọc `Place` đúng shape `PlaceResponse`', () {
    test('đủ field: tên, loại, giờ mở cửa, thời lượng, giá, điểm', () async {
      final (repo, _) = _remote((_) => _json(_page([_placeRow()])));

      final places = (await repo.search(_destId) as Ok<List<ActivityPlace>>).value;

      final place = places.single;
      expect((place.id, place.destinationId, place.name), ('p-1', _destId, 'Bãi biển Mỹ Khê'));
      expect(place.type, ActivityKind.attraction);
      expect(place.visitMinutes, 45);
      expect((place.rating, place.ratingCount), (4.6, 12850));
      expect(place.openingHours.periodsOn(_d1)!.single.open, 7 * 60);
      expect((place.price.status, place.price.amountVnd), (DataStatus.known, 120000));
    });

    test('thiếu là null, không phải 0; type lạ và field lạ không làm lỗi', () async {
      final (repo, _) = _remote(
        (_) => _json(
          _page([
            _placeRow(
              extra: {
                'type': 'kieu_moi',
                'visitDuration': {'minutes': null, 'status': 'unknown'},
                'openingHours': {'status': 'unknown', 'weekly': null, 'closedDates': <String>[]},
                'price': {'amountVnd': null, 'status': 'unknown', 'unit': 'per_person', 'isEstimate': true},
                'rating': null,
                'ratingCount': null,
                'truong_la': {'x': 1},
              },
            ),
          ]),
        ),
      );

      final place = (await repo.search(_destId) as Ok<List<ActivityPlace>>).value.single;

      expect(place.type, ActivityKind.unknown);
      expect(place.visitMinutes, isNull);
      expect(place.openingHours.periodsOn(_d1), isNull);
      expect(place.price.amountVnd, isNull);
      expect((place.rating, place.ratingCount), (null, null));
    });
  });

  group('TC-18 · tìm nơi', () {
    test('theo loại: query type, limit, offset, không có q', () async {
      final (repo, adapter) = _remote((_) => _json(_page([])));

      await repo.search(_destId, type: ActivityKind.dining);

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/api/app/v1/place/destinations/$_destId/places');
      expect(request.queryParameters, {'type': 'dining', 'limit': 50, 'offset': 0});
    });

    test('theo chữ: có q, không có type', () async {
      final (repo, adapter) = _remote((_) => _json(_page([])));

      await repo.search(_destId, q: 'biển');

      expect(adapter.requests.single.queryParameters, {'q': 'biển', 'limit': 50, 'offset': 0});
    });

    test('422 PLACE_QUERY_INVALID → ApiFailure đúng mã', () async {
      final (repo, _) = _remote(
        (_) => _json({
          'success': false,
          'error': {'code': 'PLACE_QUERY_INVALID', 'messageVi': 'Điều kiện tìm kiếm chưa hợp lệ.'},
        }, status: 422),
      );

      final result = await repo.search(_destId, q: 'a' * 101);

      expect(((result as Err).failure as ApiFailure).code, 'PLACE_QUERY_INVALID');
    });
  });

  group('TC-19 · bản nháp `PUT`', () {
    test('đủ ba ngày, hoạt động cũ y nguyên, thêm đúng một hoạt động id null vào ngày 2', () {
      final draft = ItinerarySaveDraft.from(
        _itinerary(),
      ).add(date: _d2, placeId: 'p-new', startTime: 540, endTime: 630);

      expect(draft.toJson(), {
        'version': 5,
        'days': [
          {
            'date': '2026-12-25',
            'activities': [
              {'id': 'a-1', 'placeId': 'p-a', 'startTime': '08:00', 'endTime': '09:00'},
              {'id': 'a-2', 'placeId': 'p-b', 'startTime': '10:00', 'endTime': '11:00'},
            ],
          },
          {
            'date': '2026-12-26',
            'activities': [
              {'id': null, 'placeId': 'p-new', 'startTime': '09:00', 'endTime': '10:30'},
            ],
          },
          {
            'date': '2026-12-27',
            'activities': [
              {'id': 'a-3', 'placeId': 'p-c', 'startTime': '14:00', 'endTime': '15:00'},
            ],
          },
        ],
      });
      final body = jsonEncode(draft.toJson());
      expect(body, isNot(contains('isPinned')));
      expect(body, isNot(contains('isManuallyEdited')));
    });

    test('ngày không có trong lịch thì ném lỗi, không lặng lẽ gửi thiếu hoạt động mới', () {
      final draft = ItinerarySaveDraft.from(_itinerary());

      expect(
        () => draft.add(date: DateTime(2027), placeId: 'p', startTime: 540, endTime: 600),
        throwsArgumentError,
      );
    });
  });

  group('TC-20 · saveActivities', () {
    final draft = ItinerarySaveDraft.from(_itinerary()).add(date: _d2, placeId: 'p-new', startTime: 540, endTime: 630);

    test('200: đúng PUT, đường dẫn, thân; lịch mới có version +1', () async {
      final (repo, adapter) = _remote((_) => _json(_itineraryJson(_withAdded('p-new'))));

      final result = await repo.saveActivities(_tripId, draft);

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, '/api/app/v1/itinerary/trips/$_tripId/itinerary/activities');
      expect(request.data, draft.toJson());
      expect(request.headers.containsKey(ApiHeaderInterceptor.idempotencyKeyHeader), isFalse);
      expect((result as Ok<Itinerary>).value.version, 6);
    });

    test('409 → ApiFailure ITINERARY_VERSION_CONFLICT', () async {
      final (repo, _) = _remote(
        (_) => _json({
          'success': false,
          'error': {'code': 'ITINERARY_VERSION_CONFLICT', 'messageVi': 'Đã sửa ở thiết bị khác.'},
        }, status: 409),
      );

      final result = await repo.saveActivities(_tripId, draft);

      expect(((result as Err).failure as ApiFailure).code, 'ITINERARY_VERSION_CONFLICT');
    });

    test('422 có fieldErrors → giữ mã của fieldError', () async {
      final (repo, _) = _remote(
        (_) => _json({
          'success': false,
          'error': {
            'code': 'ITINERARY_VALIDATION_FAILED',
            'messageVi': 'Chỉnh sửa chưa hợp lệ.',
            'details': {
              'fieldErrors': [
                {'field': 'days[1]', 'code': 'ITINERARY_PLACE_NOT_ALLOWED', 'messageVi': 'Địa điểm không thuộc.'},
              ],
            },
          },
        }, status: 422),
      );

      final failure = (await repo.saveActivities(_tripId, draft) as Err).failure as ApiFailure;

      expect(failure.fieldErrors.single.code, 'ITINERARY_PLACE_NOT_ALLOWED');
    });

    test('mất mạng → OfflineFailure', () async {
      final (repo, _) = _remote(
        (options) => throw DioException(requestOptions: options, type: DioExceptionType.connectionError),
      );

      expect((await repo.saveActivities(_tripId, draft) as Err).failure, isA<OfflineFailure>());
    });
  });

  group('§6 luật 6 · đối chiếu lần lưu chưa rõ', () {
    final (_, record) = _adding('p-new');

    test('có hoạt động mới trùng nơi, ngày, giờ → đã lưu', () {
      expect(record.checkAgainst(_withAdded('p-new')), SaveCheck.saved);
    });

    test('không trùng giờ: version lớn hơn → lần cũ không vào được nữa; version bằng → còn có thể tới muộn', () {
      expect(record.checkAgainst(_withAdded('p-new', start: 600)), SaveCheck.superseded);
      expect(record.checkAgainst(_itinerary()), SaveCheck.pending);
    });

    test('hoạt động có sẵn trong lịch gốc trùng nơi, ngày, giờ không tính là đã lưu', () {
      final base = _withAdded('p-new', version: 5);
      final again = UnclearSave.on(base, placeId: 'p-new', placeName: 'x', date: _d2, startTime: 540, endTime: 630);

      expect(again.checkAgainst(base), SaveCheck.pending);
    });
  });

  group('TC-31 · reload()', () {
    Future<void> check(Failure failure, {required bool keeps}) async {
      final repo = _Repo()..loads.add(() => Ok(_itinerary()));
      final (container, controller) = await _controller(repo);
      repo.loads
        ..clear()
        ..add(() => Err(failure));

      final result = await controller.reload();

      expect((result as Err).failure, same(failure));
      final state = container.read(savedItineraryProvider(_tripId));
      if (keeps) {
        expect(state.hasError, isFalse);
        expect(state.requireValue.version, 5);
      } else {
        expect(state.error, same(failure));
      }
    }

    test('Ok → lịch mới, không về trạng thái đang tải', () async {
      final repo = _Repo()..loads.add(() => Ok(_itinerary()));
      final (container, controller) = await _controller(repo);
      final gate = Completer<Result<Itinerary>>();
      repo.loads
        ..clear()
        ..add(() => gate.future);

      final reading = controller.reload();
      expect(container.read(savedItineraryProvider(_tripId)).isLoading, isFalse);
      gate.complete(Ok(_itinerary(version: 7)));
      await reading;

      expect(container.read(savedItineraryProvider(_tripId)).requireValue.version, 7);
    });

    test('OfflineFailure giữ lịch cũ', () => check(const OfflineFailure(), keeps: true));
    test('NetworkFailure giữ lịch cũ', () => check(const NetworkFailure(), keeps: true));
    test('ServerFailure giữ lịch cũ', () => check(const ServerFailure(), keeps: true));
    test('TRIP_NOT_FOUND đặt lỗi', () => check(const ApiFailure(code: 'TRIP_NOT_FOUND'), keeps: false));
    test('ITINERARY_NOT_FOUND đặt lỗi', () => check(const ApiFailure(code: 'ITINERARY_NOT_FOUND'), keeps: false));
  });

  group('TC-31 · save() và bản ghi lần lưu chưa rõ', () {
    test('đang chờ: đã có bản ghi; lần lưu thứ hai bị bỏ qua; 200: xoá mọi bản ghi, state là lịch mới', () async {
      final repo = _Repo()..loads.add(() => Ok(_itinerary()));
      final (container, controller) = await _controller(repo);
      final gate = Completer<Result<Itinerary>>();
      repo.saves.add(() => gate.future);
      final (draft, record) = _adding('p-new');

      final saving = controller.save(draft, unclear: record);
      expect(container.read(unclearSavesProvider(_tripId)), [record]);
      expect(await controller.save(draft, unclear: record), isNull);
      gate.complete(Ok(_withAdded('p-new')));
      final result = await saving;

      expect(result, isA<Ok<Itinerary>>());
      expect(repo.sent, hasLength(1));
      expect(container.read(unclearSavesProvider(_tripId)), isEmpty);
      expect(container.read(savedItineraryProvider(_tripId)).requireValue.version, 6);
    });

    test('ServerFailure: còn bản ghi; "Thử lại" nhận 409: vẫn còn tới khi đối chiếu', () async {
      final repo = _Repo()..loads.add(() => Ok(_itinerary()));
      final (container, controller) = await _controller(repo);
      final (draft, record) = _adding('p-new');
      repo.saves
        ..add(() => const Err(ServerFailure()))
        ..add(() => const Err(ApiFailure(code: 'ITINERARY_VERSION_CONFLICT')));

      await controller.save(draft, unclear: record);
      expect(container.read(unclearSavesProvider(_tripId)), [record]);
      await controller.save(draft, unclear: record);
      expect(container.read(unclearSavesProvider(_tripId)), [record]);

      repo.loads
        ..clear()
        ..add(() => Ok(_withAdded('p-new')));
      await controller.reload();
      expect(container.read(unclearSavesProvider(_tripId)), isEmpty);
    });

    test('409 ở lần gửi đầu: xoá bản ghi của thân đó, giữ bản ghi chưa rõ khác', () async {
      final repo = _Repo()..loads.add(() => Ok(_itinerary()));
      final (container, controller) = await _controller(repo);
      final (draftA, a) = _adding('p-a-new');
      final (draftB, b) = _adding('p-b-new');
      repo.saves
        ..add(() => const Err(NetworkFailure()))
        ..add(() => const Err(ApiFailure(code: 'ITINERARY_VERSION_CONFLICT')));

      await controller.save(draftA, unclear: a);
      await controller.save(draftB, unclear: b);

      expect(container.read(unclearSavesProvider(_tripId)), [a]);
    });

    test('build() thấy lần lưu đã vào: để lại đúng một câu báo cho RD-63', () async {
      final repo = _Repo()..loads.add(() => Ok(_itinerary()));
      final (container, controller) = await _controller(repo);
      final (draft, record) = _adding('p-new');
      repo.saves.add(() => const Err(NetworkFailure()));
      await controller.save(draft, unclear: record);
      repo.loads
        ..clear()
        ..add(() => Ok(_withAdded('p-new')));

      container.invalidate(savedItineraryProvider(_tripId));
      await container.read(savedItineraryProvider(_tripId).future);

      expect(container.read(unclearSavesProvider(_tripId)), isEmpty);
      final notices = container.read(itineraryNoticeProvider(_tripId).notifier);
      expect(notices.take(), isA<SaveConfirmed>().having((n) => n.record, 'record', record));
      expect(notices.take(), isNull);
    });
  });

  test('TC-27: devOverrides và remoteOverrides gắn bản nối backend cho hai provider mới', () {
    for (final overrides in [devOverrides, remoteOverrides]) {
      final container = ProviderContainer(overrides: overrides);
      addTearDown(container.dispose);
      expect(container.read(itinerarySaveRepositoryProvider), isA<RemoteItineraryRepository>());
      expect(container.read(placeSearchRepositoryProvider), isA<RemoteItineraryRepository>());
    }
  });

  group('TASK-033 · nơi tự nhập', () {
    const key = '01900000-0000-7000-8000-00000000aaaa';
    final request = CustomActivityRequest(
      itineraryVersion: 5,
      name: 'Thăm nhà cô Ba',
      kind: ActivityKind.attraction,
      date: _d1,
      startTime: 630,
      endTime: 690,
    );

    ItineraryActivity custom(
      String id,
      String name,
      DateTime date,
      int start,
      int end, {
      PlaceOrigin? origin = PlaceOrigin.userManual,
    }) => ItineraryActivity(
      id: id,
      version: 1,
      position: 1,
      kind: ActivityKind.attraction,
      date: date,
      startTime: start,
      endTime: end,
      durationMinutes: end - start,
      place: ActivityPlace(
        id: 'u-$id',
        origin: origin ?? PlaceOrigin.unknown,
        type: ActivityKind.attraction,
        name: name,
        destinationId: _destId,
        openingHours: const OpeningHours(status: DataStatus.unknown),
        price: const PlacePrice(status: DataStatus.unknown),
      ),
      isPinned: false,
      warnings: const [],
    );

    Itinerary withCustom(ItineraryActivity a, {int version = 6}) {
      final base = _itinerary();
      return base.copyWith(
        version: version,
        days: [
          base.days[0].copyWith(activities: [...base.days[0].activities, a]),
          base.days[1],
          base.days[2],
        ],
      );
    }

    test('TC-14: một POST tới §5.1, có Idempotency-Key, thân đúng, không có placeId và address', () async {
      final (repo, adapter) = _remote(
        (_) => _json({
          'success': true,
          'data': {
            'itinerary': itineraryToDto(withCustom(custom('a-new', 'Thăm nhà cô Ba', _d1, 630, 690))).toJson(),
            'changedActivityIds': ['a-new'],
          },
        }, status: 201),
      );

      await repo.add(_tripId, request, key);

      final sent = adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, '/api/app/v1/itinerary/trips/$_tripId/itinerary/activities');
      expect(sent.headers[ApiHeaderInterceptor.idempotencyKeyHeader], key);
      expect(sent.data, {
        'itineraryVersion': 5,
        'source': 'manual',
        'custom': {'name': 'Thăm nhà cô Ba', 'kind': 'attraction', 'coordinates': null},
        'date': '2026-12-25',
        'startTime': '10:30',
        'durationMinutes': 60,
      });
      final body = jsonEncode(sent.data);
      expect(body, isNot(contains('placeId')));
      expect(body, isNot(contains('address')));
    });

    test('TC-15: 201 có hoạt động user_manual → lịch mới, version 6', () async {
      final (repo, _) = _remote(
        (_) => _json({
          'success': true,
          'data': {'itinerary': itineraryToDto(withCustom(custom('a-new', 'Thăm nhà cô Ba', _d1, 630, 690))).toJson()},
        }, status: 201),
      );

      final itinerary = ((await repo.add(_tripId, request, key)) as Ok<Itinerary>).value;

      expect(itinerary.version, 6);
      expect(itinerary.days[0].activities.last.place.origin, PlaceOrigin.userManual);
    });

    test('TC-15: thiếu itinerary → ServerFailure, không ném lỗi', () async {
      final (repo, _) = _remote(
        (_) => _json({
          'success': true,
          'data': {'changedActivityIds': <String>[]},
        }, status: 201),
      );

      expect((await repo.add(_tripId, request, key) as Err).failure, isA<ServerFailure>());
    });

    test('kind của thân theo ActivityKind: dining, lodging; tour không lọt vào', () async {
      final kinds = <Object?>[];
      final (repo, _) = _remote((o) {
        kinds.add(((o.data as Map)['custom'] as Map)['kind']);
        return _json({'success': false, 'error': {'code': 'X'}}, status: 422);
      });

      for (final kind in [ActivityKind.dining, ActivityKind.lodging]) {
        await repo.add(
          _tripId,
          CustomActivityRequest(
            itineraryVersion: 5,
            name: 'x',
            kind: kind,
            date: _d1,
            startTime: 600,
            endTime: 660,
          ),
          key,
        );
      }

      expect(kinds, ['dining', 'lodging']);
    });

    test('409 COMMON_IDEMPOTENCY_IN_PROGRESS → ApiFailure đúng mã', () async {
      final (repo, _) = _remote(
        (_) => _json({
          'success': false,
          'error': {'code': 'COMMON_IDEMPOTENCY_IN_PROGRESS', 'messageVi': 'Đang xử lý.'},
        }, status: 409),
      );

      expect(((await repo.add(_tripId, request, key) as Err).failure as ApiFailure).code,
          'COMMON_IDEMPOTENCY_IN_PROGRESS');
    });

    group('TC-18 · đối chiếu theo tên', () {
      final record = UnclearSave.on(
        _itinerary(),
        customName: 'Thăm nhà cô Ba',
        placeName: 'Thăm nhà cô Ba',
        date: _d1,
        startTime: 630,
        endTime: 690,
      );

      test('trùng đủ → đã lưu', () {
        expect(record.checkAgainst(withCustom(custom('n', 'Thăm nhà cô Ba', _d1, 630, 690))), SaveCheck.saved);
      });

      test('trùng tên nhưng khác giờ → chưa lưu', () {
        expect(
          record.checkAgainst(withCustom(custom('n', 'Thăm nhà cô Ba', _d1, 660, 720))),
          SaveCheck.superseded,
        );
      });

      test('trùng tên và giờ nhưng origin catalog → chưa lưu', () {
        expect(
          record.checkAgainst(withCustom(custom('n', 'Thăm nhà cô Ba', _d1, 630, 690, origin: PlaceOrigin.catalog))),
          SaveCheck.superseded,
        );
      });

      test('trùng đủ nhưng id có trong lịch gốc → chưa lưu', () {
        final base = withCustom(custom('n', 'Thăm nhà cô Ba', _d1, 630, 690), version: 5);
        final again = UnclearSave.on(
          base,
          customName: 'Thăm nhà cô Ba',
          placeName: 'Thăm nhà cô Ba',
          date: _d1,
          startTime: 630,
          endTime: 690,
        );

        expect(again.checkAgainst(base), SaveCheck.pending);
      });

      test('tên máy chủ thừa khoảng trắng → đã lưu', () {
        expect(record.checkAgainst(withCustom(custom('n', '  Thăm  nhà cô Ba ', _d1, 630, 690))), SaveCheck.saved);
      });

      test('origin vắng hoặc lạ → vẫn đã lưu', () {
        expect(
          record.checkAgainst(withCustom(custom('n', 'Thăm nhà cô Ba', _d1, 630, 690, origin: null))),
          SaveCheck.saved,
        );
      });

      test('khoá nơi tự nhập là tên đã gộp khoảng trắng; nơi có sẵn là placeId; hai loại không bằng nhau', () {
        expect(PlaceKey.custom('  a   b '), PlaceKey.custom('a b'));
        expect(PlaceKey.custom('p-1'), isNot(PlaceKey.catalog('p-1')));
        expect(collapseSpaces('  Thăm \t nhà\n cô Ba '), 'Thăm nhà cô Ba');
      });
    });

    test('COMMON_IDEMPOTENCY_IN_PROGRESS tính là chưa rõ kết quả, giữ bản ghi', () {
      expect(isOutcomeUnknown(const ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS')), isTrue);
      expect(isOutcomeUnknown(const ApiFailure(code: 'ITINERARY_VERSION_CONFLICT')), isFalse);
    });

    test('provider: devOverrides và remoteOverrides gắn bản nối backend cho CustomActivityRepository', () {
      for (final overrides in [devOverrides, remoteOverrides]) {
        final container = ProviderContainer(overrides: overrides);
        addTearDown(container.dispose);
        expect(container.read(customActivityRepositoryProvider), isA<RemoteItineraryRepository>());
      }
    });
  });
}
