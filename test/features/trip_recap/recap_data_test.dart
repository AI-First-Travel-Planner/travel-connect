// TASK-043 · TC-01, TC-02, TC-03, TC-07, TC-15: dữ liệu phim nhìn lại ở tầng data.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/trip_recap/data/remote_recap_repository.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';
import 'package:travel_connect/features/trip_recap/state/recap_controller.dart';

import '../../support/trip_map_sample.dart';

typedef _Json = Map<String, dynamic>;

/// Máy chủ giả: trả lần lượt từng câu cho mỗi route, câu cuối lặp lại.
class _Server implements HttpClientAdapter {
  _Server({List<ResponseBody Function()>? map, List<ResponseBody Function()>? itinerary})
    : map = map ?? [() => _ok(sampleMapJson())],
      itinerary = itinerary ?? [() => _ok(sampleItineraryJson())];

  final List<ResponseBody Function()> map;
  final List<ResponseBody Function()> itinerary;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    paths.add('${options.method} ${options.uri.path}${options.uri.hasQuery ? '?' : ''}');
    final replies = options.path.endsWith('/map') ? map : itinerary;
    return replies.length > 1 ? replies.removeAt(0)() : replies.single();
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _reply(Object body, int status) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

ResponseBody _ok(Object data) => _reply({'success': true, 'data': data}, 200);

ResponseBody _broken() => _reply({'success': false}, 500);

Never _offline() => throw DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError);

Future<Result<RecapFilm>> _load(_Server server) {
  final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: server);
  addTearDown(client.close);
  return RemoteRecapRepository(client).load(sampleTripId);
}

Future<RecapFilm> _film({_Json? map, _Json? itinerary}) async {
  final result = await _load(
    _Server(map: [() => _ok(map ?? sampleMapJson())], itinerary: [() => _ok(itinerary ?? sampleItineraryJson())]),
  );
  return (result as Ok<RecapFilm>).value;
}

_Json _day(_Json json, int i) => (json['days'] as List<dynamic>)[i] as _Json;

void main() {
  test('TC-01 · ghép hai nguồn: bỏ nơi không định vị được và ngày trống, giữ thứ tự', () async {
    final film = await _film();
    expect([for (final d in film.days) d.dayNumber], [1, 3]);

    final day1 = film.days.first;
    expect([for (final s in day1.stops) (s.order, s.name)], [
      (1, 'Bán đảo Sơn Trà'),
      (2, 'Bảo tàng Điêu khắc Chăm'),
      (4, 'Cầu Rồng'),
    ]);
    expect(day1.stops.first.position, const MapLatLng(16.1180, 108.2780));
    expect(day1.stops.first.startTime, '08:30');
    expect(day1.stops.first.address, sonTraAddress);
    expect(day1.stops.last.address, isNull);

    expect(day1.moves, hasLength(2));
    expect((day1.moves[0].mode, day1.moves[0].minutes, day1.moves[0].meters), (StopTravel.taxi, 25, 11800));
    expect(day1.moves[0].sourceName, 'Vietmap');
    // Chăm → Cầu Rồng đi qua Quán D không có toạ độ: không có đoạn chung, không có chặng chung.
    expect(day1.moves[1].path, isNull);
    expect((day1.moves[1].mode, day1.moves[1].minutes, day1.moves[1].meters), (null, null, null));
  });

  test('TC-01 · đoạn unavailable thì không có đường dù còn chuỗi polyline', () async {
    final map = sampleMapJson();
    ((_day(map, 0)['segments'] as List<dynamic>).first as _Json)['status'] = 'unavailable';
    expect((await _film(map: map)).days.first.moves.first.path, isNull);
  });

  test('TC-01 · đọc destinationId và endTime của lịch', () async {
    final itinerary = sampleItineraryJson();
    _day(itinerary, 0)['destinationId'] = 'dn';
    ((_day(itinerary, 0)['activities'] as List<dynamic>).first as _Json)['endTime'] = '10:30';
    final day = (await _film(itinerary: itinerary)).days.first;
    expect(day.destinationId, 'dn');
    expect(day.stops.first.endTime, '10:30');
  });

  test('TC-02 · mọi ngày không có nơi định vị được thì phim rỗng', () async {
    final map = sampleMapJson();
    for (var i = 0; i < 3; i++) {
      dropCoordinates(map, i);
    }
    expect((await _film(map: map)).isEmpty, isTrue);
  });

  test('TC-02 · field lạ bị bỏ qua', () async {
    final map = sampleMapJson()..['campaign'] = 'x';
    _day(map, 0)['extra'] = 1;
    final itinerary = sampleItineraryJson()..['extra'] = true;
    ((_day(itinerary, 0)['legs'] as List<dynamic>).first as _Json)['transportMode'] = 'hoverboard';
    final film = await _film(map: map, itinerary: itinerary);
    expect(film.isEmpty, isFalse);
    expect(film.days.first.moves.first.mode, isNull);
  });

  test('TC-03 · giải chuỗi polyline ví dụ của contract; mã hoá lạ thì không có đường', () async {
    expect((await _film()).days.first.moves.first.path, const [
      MapLatLng(38.5, -120.2),
      MapLatLng(40.7, -120.95),
      MapLatLng(43.252, -126.453),
    ]);
    final other = sampleMapJson()..['polylineEncoding'] = 'geojson';
    expect((await _film(map: other)).days.first.moves.first.path, isNull);
  });

  test('TC-07 · gọi đúng hai GET, không gửi query', () async {
    final server = _Server();
    await _load(server);
    expect(server.paths, unorderedEquals([
      'GET /api/app/v1/routing/trips/$sampleTripId/itinerary/map',
      'GET /api/app/v1/itinerary/trips/$sampleTripId/itinerary',
    ]));
  });

  test('TC-07 · một bên lỗi máy chủ, mất mạng thì trả đúng lỗi', () async {
    expect((await _load(_Server(itinerary: [_broken])) as Err<RecapFilm>).failure, isA<ServerFailure>());
    expect((await _load(_Server(map: [_offline])) as Err<RecapFilm>).failure, isA<OfflineFailure>());
  });

  test('TC-07 · thân sai dạng thì là lỗi máy chủ, không ném qua lớp', () async {
    final map = sampleMapJson();
    _day(map, 0)['date'] = 5;
    expect((await _load(_Server(map: [() => _ok(map)])) as Err<RecapFilm>).failure, isA<ServerFailure>());
  });

  group('TC-07 · lệch phiên bản', () {
    ResponseBody drifted() => _ok(sampleItineraryJson()..['version'] = 8);

    test('tải lại đúng một lần', () async {
      final server = _Server(itinerary: [drifted, () => _ok(sampleItineraryJson())]);
      expect(await _load(server), isA<Ok<RecapFilm>>());
      expect(server.paths, hasLength(4));
    });

    test('vẫn lệch thì dùng dữ liệu lần hai', () async {
      final server = _Server(itinerary: [drifted]);
      expect((await _load(server) as Ok<RecapFilm>).value.isEmpty, isFalse);
      expect(server.paths, hasLength(4));
    });

    test('lần tải lại lỗi thì giữ kết quả lần đầu', () async {
      final server = _Server(itinerary: [drifted, _broken]);
      expect((await _load(server) as Ok<RecapFilm>).value.isEmpty, isFalse);
    });
  });

  test('TC-15 · devOverrides và remoteOverrides đều gắn RemoteRecapRepository', () {
    for (final overrides in [devOverrides, remoteOverrides]) {
      final container = ProviderContainer(overrides: overrides);
      addTearDown(container.dispose);
      expect(container.read(recapRepositoryProvider), isA<RemoteRecapRepository>());
    }
  });
}
