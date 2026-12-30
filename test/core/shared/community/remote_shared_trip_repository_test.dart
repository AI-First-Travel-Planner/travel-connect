// TASK-113 · TC-T113-1 đến 7, 10, 11, 13: chuyến được chia sẻ (RD-10) và chép chuyến qua community-api v0.1.3 §2.6, §2.9
// cùng place-api v0.2 §2.2.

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
import 'package:travel_connect/core/shared/community/data/place_name_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_shared_trip_repository.dart';
import 'package:travel_connect/core/shared/community/data/shared_trip_api.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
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

ResponseBody _data(Object? data, {int status = 200}) => _json({'success': true, 'data': data}, status: status);

ResponseBody _error(int status, String code, String messageVi) => _json({
      'success': false,
      'error': {'code': code, 'messageVi': messageVi},
    }, status: status);

const _sharedPath = '/api/app/v1/community/shared-trips/t1';
const _copyPath = '/api/app/v1/community/shared-trips/t1/copies';

(RemoteSharedTripRepository, _Adapter) _repo(FutureOr<ResponseBody> Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteSharedTripRepository(trips: SharedTripApi(client), places: PlaceNameApi(client)), adapter);
}

Map<String, Object?> _trip(List<List<String>> days, {bool withItinerary = true, bool showDates = true}) => {
      'id': 't1',
      'author': {'accountId': 'a1', 'displayName': 'Minh Anh', 'username': 'minhanh', 'isFollowing': false},
      'isMine': false,
      'destinations': [
        {'id': 'd1', 'name': 'Đà Nẵng'},
      ],
      'dayCount': days.length,
      'activityCount': days.fold<int>(0, (n, d) => n + d.length),
      'stopCountsByType': <Object>[],
      'likeCount': 0,
      'commentCount': 0,
      'isLiked': false,
      'isSaved': false,
      'publishedAt': '2026-12-18T01:00:00Z',
      'updatedAt': '2026-12-18T01:00:00Z',
      'itinerary': withItinerary
          ? {
              'days': [
                for (final (i, ids) in days.indexed)
                  {
                    'date': showDates ? '2027-01-${(10 + i).toString().padLeft(2, '0')}' : null,
                    'activities': [
                      for (final (j, id) in ids.indexed)
                        {'place': {'id': id}, 'startTime': '${8 + j}:00', 'endTime': '${9 + j}:00'},
                    ],
                  },
              ],
            }
          : null,
    };

Map<String, Object?> _place(String id, String name, String type, {String? category}) => {
      'place': {'id': id, 'type': type, 'name': name, 'category': category},
    };

/// Trả chuyến `t1` và tên nơi theo [places]; id không có trong [places] thì `404 PLACE_NOT_FOUND`.
FutureOr<ResponseBody> Function(RequestOptions) _server(
  Map<String, Object?> trip,
  Map<String, Map<String, Object?>> places,
) =>
    (options) {
      final path = options.uri.path;
      if (path == _sharedPath) return _data(trip);
      final id = path.split('/').last;
      final place = places[id];
      return place == null ? _error(404, 'PLACE_NOT_FOUND', 'Không tìm thấy địa điểm.') : _data(place);
    };

Map<String, Map<String, Object?>> _places(List<String> ids) =>
    {for (final id in ids) id: _place(id, 'Nơi $id', 'attraction')};

int _placeCalls(_Adapter adapter) => adapter.requests.where((r) => r.uri.path.contains('/place/places/')).length;

void main() {
  test('TC-T113-1: 1 request chuyến, mỗi placeId khác nhau một request nơi; ngày đánh số từ 1', () async {
    final trip = _trip([
      ['p1', 'p2'],
      ['p1', 'p3', 'p4'],
    ]);
    final (repo, adapter) = _repo(_server(trip, _places(['p1', 'p2', 'p3', 'p4'])));

    final result = await repo.fetchSharedTrip('t1');

    final detail = (result as Ok<SharedTripDetail>).value;
    expect(adapter.requests.where((r) => r.uri.path == _sharedPath), hasLength(1));
    expect(_placeCalls(adapter), 4);
    expect(detail.summary.id, 't1');
    expect(detail.days!.length, 2);
    expect(detail.days![0].dayIndex, 1);
    expect(detail.days![1].dayIndex, 2);
    expect(detail.days![1].date, '2027-01-11');
    expect(detail.days![1].lodgingName, isNull);
    final first = detail.days![0].activities.first;
    expect((first.placeId, first.name, first.startTime, first.endTime), ('p1', 'Nơi p1', '8:00', '9:00'));
    expect(detail.days![1].activities.first.name, 'Nơi p1');
  });

  test('§6.2: người đăng tắt hiện ngày thì mọi date của ngày là null', () async {
    final (repo, _) = _repo(_server(_trip([['p1']], showDates: false), _places(['p1'])));

    final detail = ((await repo.fetchSharedTrip('t1')) as Ok<SharedTripDetail>).value;

    expect(detail.days!.single.date, isNull);
    expect(detail.days!.single.dayIndex, 1);
  });

  test('TC-T113-2 / AC-T113-2: một nơi 404 thì hoạt động đó "chưa xác định", loại other; các nơi khác đúng', () async {
    final places = _places(['p1', 'p2', 'p3'])..remove('p2');
    final (repo, _) = _repo(_server(_trip([['p1', 'p2', 'p3']]), places));

    final detail = ((await repo.fetchSharedTrip('t1')) as Ok<SharedTripDetail>).value;

    final acts = detail.days!.single.activities;
    expect(acts.map((a) => a.name), ['Nơi p1', 'chưa xác định', 'Nơi p3']);
    expect(acts[1].type, StopType.other);
    expect(acts[0].type, StopType.attraction);
  });

  test('một nơi lỗi mạng hoặc 5xx cũng chỉ mất tên nơi đó, cả màn vẫn Ok', () async {
    final (repo, _) = _repo((options) {
      final id = options.uri.path.split('/').last;
      if (options.uri.path == _sharedPath) return _data(_trip([['p1', 'p2', 'p3']]));
      return switch (id) {
        'p1' => _error(500, 'COMMON_INTERNAL_ERROR', 'Lỗi máy chủ.'),
        'p2' => throw DioException(requestOptions: options, type: DioExceptionType.connectionError),
        _ => _data(_place(id, 'Nơi $id', 'dining')),
      };
    });

    final detail = ((await repo.fetchSharedTrip('t1')) as Ok<SharedTripDetail>).value;

    expect(detail.days!.single.activities.map((a) => a.name), ['chưa xác định', 'chưa xác định', 'Nơi p3']);
    expect(detail.days!.single.activities.map((a) => a.type), [StopType.other, StopType.other, StopType.dining]);
  });

  test('chuyến lỗi thì cả màn lỗi, không gọi nơi', () async {
    final (repo, adapter) =
        _repo((_) => _error(404, 'COMMUNITY_SHARED_TRIP_NOT_FOUND', 'Không tìm thấy chuyến đi được chia sẻ.'));

    final result = await repo.fetchSharedTrip('t1');

    expect(((result as Err<SharedTripDetail>).failure as ApiFailure).code, 'COMMUNITY_SHARED_TRIP_NOT_FOUND');
    expect(_placeCalls(adapter), 0);
  });

  test('TC-T113-3, 4: loại nơi theo type và category', () async {
    final places = {
      'a': _place('a', 'Chùa', 'attraction', category: 'temple_church'),
      'b': _place('b', 'Công viên giải trí', 'attraction', category: 'entertainment'),
      'c': _place('c', 'Bảo tàng', 'attraction', category: 'museum'),
      'd': _place('d', 'Quán', 'dining'),
      'e': _place('e', 'Khách sạn', 'lodging'),
      'f': _place('f', 'Biển', 'attraction', category: 'beach'),
      'g': _place('g', 'Rừng', 'attraction', category: 'park_nature'),
      'h': _place('h', 'Chợ', 'attraction', category: 'market_shopping'),
      'i': _place('i', 'Cầu', 'attraction', category: 'bridge'),
      'j': _place('j', 'Không category', 'attraction'),
      'k': _place('k', 'Loại lạ', 'spaceship'),
    };
    final (repo, _) = _repo(_server(_trip([places.keys.toList()]), places));

    final detail = ((await repo.fetchSharedTrip('t1')) as Ok<SharedTripDetail>).value;

    expect(detail.days!.single.activities.map((a) => a.type), [
      StopType.spiritual,
      StopType.entertainment,
      StopType.attraction,
      StopType.dining,
      StopType.lodging,
      StopType.beach,
      StopType.nature,
      StopType.shopping,
      StopType.attraction,
      StopType.attraction,
      StopType.other,
    ]);
  });

  test('TC-T113-5: itinerary null thì days null và không gọi nơi', () async {
    final (repo, adapter) = _repo(_server(_trip(const [], withItinerary: false), const {}));

    final detail = ((await repo.fetchSharedTrip('t1')) as Ok<SharedTripDetail>).value;

    expect(detail.days, isNull);
    expect(_placeCalls(adapter), 0);
  });

  test('TC-T113-13: 6 nơi khác nhau, lúc cao nhất đúng 4 request nơi đang chờ; xong đủ 6', () async {
    final gates = <String, Completer<void>>{};
    var inFlight = 0;
    var peak = 0;
    final ids = ['p1', 'p2', 'p3', 'p4', 'p5', 'p6'];
    final (repo, adapter) = _repo((options) async {
      if (options.uri.path == _sharedPath) return _data(_trip([ids]));
      inFlight++;
      if (inFlight > peak) peak = inFlight;
      final id = options.uri.path.split('/').last;
      await (gates[id] = Completer<void>()).future;
      inFlight--;
      return _data(_place(id, 'Nơi $id', 'attraction'));
    });

    final future = repo.fetchSharedTrip('t1');
    await pumpEventQueue();
    expect(gates.length, 4);
    expect(peak, 4);

    gates['p1']!.complete();
    await pumpEventQueue();
    expect(gates.length, 5);
    for (var round = 0; round < 3; round++) {
      for (final gate in gates.values) {
        if (!gate.isCompleted) gate.complete();
      }
      await pumpEventQueue();
    }

    final detail = ((await future) as Ok<SharedTripDetail>).value;
    expect(peak, 4);
    expect(_placeCalls(adapter), 6);
    expect(detail.days!.single.activities.map((a) => a.name), [for (final id in ids) 'Nơi $id']);
  });

  test('NFR-02: id nơi có ký tự lạ được mã hoá trong đường dẫn', () async {
    final (repo, adapter) = _repo((options) {
      if (options.uri.path == _sharedPath) return _data(_trip([['a/b']]));
      return _data(_place('a/b', 'Nơi', 'dining'));
    });

    await repo.fetchSharedTrip('t1');

    expect(adapter.requests.last.uri.toString(), 'https://api.example.com/api/app/v1/place/places/a%2Fb');
  });

  group('resolveLink', () {
    test('TC-T195-6: GET by-link, trả id của chuyến, không gọi API địa điểm', () async {
      final (repo, adapter) = _repo((_) => _data({..._trip([['p1']]), 'id': 'c0001'}));

      final result = await repo.resolveLink('tok-1');

      expect((result as Ok<String>).value, 'c0001');
      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.path, '/api/app/v1/community/shared-trips/by-link/tok-1');
    });

    test('TC-T195-7: 404, 500, mất mạng, thiếu id đều về đúng loại lỗi, không ném ngoại lệ', () async {
      Future<Failure> failureOf(FutureOr<ResponseBody> Function(RequestOptions) handler) async =>
          ((await _repo(handler).$1.resolveLink('tok-1')) as Err<String>).failure;

      final gone = await failureOf(
          (_) => _error(404, 'COMMUNITY_SHARED_TRIP_NOT_FOUND', 'Không tìm thấy chuyến đi được chia sẻ.'));
      expect((gone as ApiFailure).code, 'COMMUNITY_SHARED_TRIP_NOT_FOUND');
      expect(await failureOf((_) => _error(500, 'COMMON_INTERNAL_ERROR', 'Lỗi máy chủ.')), isA<ServerFailure>());
      expect(
        await failureOf((o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError)),
        isA<OfflineFailure>(),
      );
      expect(await failureOf((_) => _data({'isMine': false})), isA<ServerFailure>());
    });
  });

  group('copyTrip', () {
    test('TC-T113-6: body đúng, header Idempotency-Key, 201 đọc tripId và isNew từ data', () async {
      final (repo, adapter) = _repo((_) => _data({'tripId': 'trip-9', 'isNew': true}, status: 201));

      final result = await repo.copyTrip('t1',
          startDate: '2027-01-10', budgetVnd: 8000000, travelerCount: 2, idempotencyKey: 'k1');

      final value = (result as Ok<({String tripId, bool isNew})>).value;
      expect((value.tripId, value.isNew), ('trip-9', true));
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, _copyPath);
      expect(request.headers['Idempotency-Key'], 'k1');
      expect(request.data, {'startDate': '2027-01-10', 'budgetVnd': 8000000, 'travelerCount': 2});
    });

    test('travelerCount null thì không gửi khoá đó', () async {
      final (repo, adapter) = _repo((_) => _data({'tripId': 'trip-9', 'isNew': true}, status: 201));

      await repo.copyTrip('t1', startDate: '2027-01-10', budgetVnd: 8000000, idempotencyKey: 'k1');

      expect(adapter.requests.single.data, {'startDate': '2027-01-10', 'budgetVnd': 8000000});
    });

    test('TC-T113-7: 200 {isNew: false} và 201 {isNew: false} đều isNew == false (đọc body, không đọc mã HTTP)', () async {
      for (final status in [200, 201]) {
        final (repo, _) = _repo((_) => _data({'tripId': 'trip-9', 'isNew': false}, status: status));

        final result = await repo.copyTrip('t1', startDate: '2027-01-10', budgetVnd: 1, idempotencyKey: 'k');

        expect(((result as Ok<({String tripId, bool isNew})>).value).isNew, isFalse, reason: 'HTTP $status');
      }
    });

    test('TC-T113-8 (data): 422 TRIP_VALIDATION_FAILED mang fieldErrors tới tầng trên', () async {
      final (repo, _) = _repo((_) => _json({
            'success': false,
            'error': {
              'code': 'TRIP_VALIDATION_FAILED',
              'messageVi': 'Dữ liệu chưa hợp lệ.',
              'details': {
                'fieldErrors': [
                  {'field': 'budgetVnd', 'code': 'TRIP_BUDGET_TOO_LOW', 'messageVi': 'Ngân sách tối thiểu 100.000 đ'},
                ],
              },
            },
          }, status: 422));

      final result = await repo.copyTrip('t1', startDate: '2027-01-10', budgetVnd: 1, idempotencyKey: 'k');

      final failure = (result as Err<({String tripId, bool isNew})>).failure as ApiFailure;
      expect(failure.code, 'TRIP_VALIDATION_FAILED');
      expect(failure.fieldErrors.single.field, 'budgetVnd');
      expect(failure.fieldErrors.single.messageVi, 'Ngân sách tối thiểu 100.000 đ');
    });

    test('data sai hình dạng là ServerFailure, không lộ nội dung', () async {
      final (repo, _) = _repo((_) => _data({'tripId': 7}, status: 201));

      final result = await repo.copyTrip('t1', startDate: '2027-01-10', budgetVnd: 1, idempotencyKey: 'k');

      expect((result as Err<({String tripId, bool isNew})>).failure, isA<ServerFailure>());
    });
  });

  test('TC-T113-10 / FR-T113-6: requestAdjustment trả UnsupportedFailure, không có request', () async {
    final (repo, adapter) = _repo((_) => _data(null));

    final result = await repo.requestAdjustment('t1', dayCount: 3, companions: 'solo', idempotencyKey: 'k');

    expect((result as Err<String>).failure, isA<UnsupportedFailure>());
    expect(adapter.requests, isEmpty);
  });

  test('TC-T113-11: remoteOverrides gắn RemoteSharedTripRepository; hết phiên thì ra bản mới', () {
    final container = ProviderContainer(overrides: remoteOverrides);
    addTearDown(container.dispose);

    final first = container.read(sharedTripRepositoryProvider);
    expect(first, isA<RemoteSharedTripRepository>());
    expect(container.read(sharedTripRepositoryProvider), same(first));

    container.invalidate(communitySessionProvider);

    expect(container.read(sharedTripRepositoryProvider), isNot(same(first)));
  });
}
