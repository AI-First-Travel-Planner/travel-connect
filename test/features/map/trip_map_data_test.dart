// TASK-086 · TC-02, TC-03, TC-04, TC-22, TC-23: dữ liệu bản đồ chuyến đi (RD-56) ở tầng data.

import 'dart:convert';
import 'dart:io';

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
import 'package:travel_connect/features/map/data/dto/trip_map_dto.dart';
import 'package:travel_connect/features/map/data/remote_trip_map_repository.dart';
import 'package:travel_connect/features/map/data/trip_map_api.dart';
import 'package:travel_connect/features/map/data/trip_map_mapper.dart';
import 'package:travel_connect/features/map/data/trip_map_repository_provider.dart';
import 'package:travel_connect/features/map/domain/trip_map.dart';

import '../../support/fake_trip_map_repository.dart';
import '../../support/trip_map_sample.dart';

TripMap _map(Map<String, dynamic> map, Map<String, dynamic> itinerary) =>
    tripMapFromDtos(ItineraryMapDto.fromJson(map), MapItineraryDto.fromJson(itinerary));

List<Map<String, dynamic>> _list(Object? value) => [for (final e in value! as List<dynamic>) e as Map<String, dynamic>];

Map<String, dynamic> _day(Map<String, dynamic> json, int i) => _list(json['days'])[i];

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

void main() {
  group('TC-02 · DTO và mapper với mẫu trip_map', () {
    test('ngày 1 có 4 nơi theo order, "Quán D" không có vị trí, chặng đọc đúng, mapVersionMatches = true', () {
      final map = sampleMapJson();
      final itinerary = sampleItineraryJson();
      // Field lạ ở mọi tầng; `type` lạ và `transportMode` lạ ở ngày 3.
      map['campaign'] = 'bỏ qua';
      _day(map, 0)['extra'] = 1;
      (_list(_day(map, 0)['points']).first)['color'] = 'đỏ';
      _list(_day(map, 2)['points']).first['type'] = 'castle';
      itinerary['extra'] = true;
      _list(_day(itinerary, 2)['legs']).first['transportMode'] = 'hoverboard';

      final result = _map(map, itinerary);
      final day1 = result.days.first;

      expect(result.mapVersionMatches, isTrue);
      expect(result.days.map((d) => d.dayNumber), [1, 2, 3]);
      expect(day1.stops.map((s) => (s.order, s.name)), [
        (1, 'Bán đảo Sơn Trà'),
        (2, 'Bảo tàng Điêu khắc Chăm'),
        (3, 'Quán D'),
        (4, 'Cầu Rồng'),
      ]);
      final quanD = day1.stops[2];
      expect(quanD.position, isNull);
      expect(quanD.order, 3);
      expect(quanD.type, TripMapPlaceType.dining);
      expect(day1.stops.first.position, const MapLatLng(16.1180, 108.2780));
      expect(day1.stops.first.startTime, '08:30');
      expect(day1.stops.first.rating, 4.6);
      expect(day1.stops.first.ratingCount, 1280);
      expect(quanD.rating, isNull);
      expect(quanD.ratingCount, isNull);

      expect(day1.segments, hasLength(3));
      final first = day1.segments[0];
      expect((first.fromActivityId, first.toActivityId), (sonTraId, chamId));
      expect(first.routePoints, hasLength(3));
      expect(first.mode, StopTravel.taxi);
      expect((first.minutes, first.meters), (25, 11800));
      expect(first.sourceName, 'Vietmap');
      expect(first.isEstimate, isTrue);

      final second = day1.segments[1];
      expect((second.fromActivityId, second.toActivityId), (chamId, quanDId));
      expect(second.routePoints, isNull, reason: 'đoạn 2→3 không có tuyến');
      expect((second.mode, second.minutes, second.meters), (null, null, null), reason: 'không có chặng');

      final third = day1.segments[2];
      expect(third.routePoints, isNull);
      expect(third.mode, StopTravel.taxi);
      expect(third.minutes, isNull, reason: 'chặng taxi thiếu thời gian');
      expect(third.meters, 3200);

      expect(result.days[1].stops, isEmpty);
      expect(result.days[2].stops.first.type, isNull, reason: 'type lạ');
      expect(result.days[2].segments.single.mode, isNull, reason: 'transportMode lạ');
      expect(result.days[2].segments.single.routePoints, hasLength(3));
    });

    test('ngày lấy dayNumber từ dayIndex của lịch; lịch thiếu ngày thì đếm theo thứ tự', () {
      final itinerary = sampleItineraryJson();
      _day(itinerary, 2)['dayIndex'] = 9;
      (itinerary['days'] as List<dynamic>).removeAt(1);

      final result = _map(sampleMapJson(), itinerary);

      expect(result.days.map((d) => d.dayNumber), [1, 2, 9]);
    });

    test('phiên bản lệch → mapVersionMatches = false', () {
      expect(sampleTripMap(versionDrift: true).mapVersionMatches, isFalse);
    });

    test('hoạt động có ở bản đồ mà không có ở lịch: vẫn hiện nơi, bỏ giờ và đánh giá', () {
      final itinerary = sampleItineraryJson();
      (_day(itinerary, 0)['activities'] as List<dynamic>).removeAt(0);

      final stop = _map(sampleMapJson(), itinerary).days.first.stops.first;

      expect(stop.name, 'Bán đảo Sơn Trà');
      expect(stop.startTime, isNull);
      expect(stop.rating, isNull);
      expect(stop.ratingCount, isNull);
    });

    // TASK-147 · TC-T147-1, 2, 3: địa chỉ thật của nơi.
    test('TC-T147-1 · address của Place thành TripMapStop.address', () {
      final stops = sampleTripMap().days.first.stops;

      expect(stops[0].address, sonTraAddress);
      expect(stops[1].address, chamAddress);
      expect(stops[2].address, quanDAddress, reason: 'nơi không toạ độ vẫn giữ địa chỉ trong dữ liệu');
      expect(stops[3].address, isNull, reason: 'Cầu Rồng không có địa chỉ');
    });

    test('TC-T147-2 · address null, rỗng, chỉ khoảng trắng → null; khoảng trắng hai đầu bị cắt', () {
      Object? addressFor(Object? raw) {
        final itinerary = sampleItineraryJson();
        final place = (_day(itinerary, 0)['activities'] as List<dynamic>).first['place'] as Map<String, dynamic>;
        place['address'] = raw;
        return _map(sampleMapJson(), itinerary).days.first.stops.first.address;
      }

      expect(addressFor(null), isNull);
      expect(addressFor(''), isNull);
      expect(addressFor('   '), isNull);
      expect(addressFor('  Hội An  '), 'Hội An');
    });

    test('TC-T147-3 · hoạt động có ở bản đồ mà không có ở lịch: address là null như rating', () {
      final itinerary = sampleItineraryJson();
      (_day(itinerary, 0)['activities'] as List<dynamic>).removeAt(0);

      final stop = _map(sampleMapJson(), itinerary).days.first.stops.first;

      expect(stop.name, 'Bán đảo Sơn Trà');
      expect(stop.address, isNull);
    });

    test('thứ tự theo order của máy chủ, nơi có toạ độ và không có toạ độ được gộp theo order', () {
      final map = sampleMapJson();
      final unlocatable = _list(_day(map, 0)['unlocatable']).single;
      unlocatable['order'] = 0;

      final names = _map(map, sampleItineraryJson()).days.first.stops.map((s) => s.name).toList();

      expect(names.first, 'Quán D');
      expect(names, hasLength(4));
    });

    test('type và transportMode đủ giá trị hợp lệ', () {
      final map = sampleMapJson();
      final types = ['attraction', 'dining', 'lodging'];
      final points = _list(_day(map, 2)['points']);
      points[0]['type'] = types[2];
      final stops = _map(map, sampleItineraryJson()).days[2].stops;

      expect(stops[0].type, TripMapPlaceType.lodging);
      expect(stops[1].type, TripMapPlaceType.dining);

      const modes = {
        'walking': StopTravel.walking,
        'motorbike': StopTravel.motorbike,
        'private_car': StopTravel.car,
        'coach': StopTravel.coach,
        'train': StopTravel.train,
        'ferry': StopTravel.ferry,
        'plane': StopTravel.plane,
        'taxi_ride_hailing': StopTravel.taxi,
        'unknown': null,
      };
      for (final MapEntry(key: raw, value: expected) in modes.entries) {
        final itinerary = sampleItineraryJson();
        _list(_day(itinerary, 2)['legs']).first['transportMode'] = raw;
        expect(_map(sampleMapJson(), itinerary).days[2].segments.single.mode, expected, reason: raw);
      }
    });
  });

  group('TC-22 · đoạn và chặng', () {
    test('xoá đoạn 1→2 khỏi segments, giữ chặng ở legs → không tuyến, vẫn 25 phút, 11800 m', () {
      final map = sampleMapJson();
      (_day(map, 0)['segments'] as List<dynamic>).removeAt(0);

      final segment = _map(map, sampleItineraryJson()).days.first.segments.first;

      expect(segment.routePoints, isNull);
      expect((segment.minutes, segment.meters), (25, 11800));
    });

    test('polyline hỏng (cụt, ký tự lạ) → không tuyến', () {
      for (final broken in ['_p~iF~ps|U_ulL', '!!!']) {
        final map = sampleMapJson();
        _list(_day(map, 0)['segments']).first['encodedPolyline'] = broken;

        final segment = _map(map, sampleItineraryJson()).days.first.segments.first;

        expect(segment.routePoints, isNull, reason: broken);
        expect(segment.minutes, 25, reason: 'chặng vẫn đọc được');
      }
    });

    test('polylineEncoding khác polyline5 → mọi đoạn không có tuyến', () {
      final map = sampleMapJson()..['polylineEncoding'] = 'geojson';

      final result = _map(map, sampleItineraryJson());

      expect(result.days.expand((d) => d.segments).every((s) => s.routePoints == null), isTrue);
    });

    test('đoạn có tuyến nhưng legId không khớp chặng nào → ghép theo cặp hoạt động', () {
      final map = sampleMapJson();
      _list(_day(map, 0)['segments']).first['legId'] = 'khong-khop';

      final segment = _map(map, sampleItineraryJson()).days.first.segments.first;

      expect(segment.routePoints, hasLength(3));
      expect(segment.mode, StopTravel.taxi);
      expect((segment.minutes, segment.meters), (25, 11800));
      expect(segment.sourceName, 'Vietmap');
      expect(segment.isEstimate, isTrue);
    });

    test('đoạn unavailable hoặc encodedPolyline null → không tuyến, các đoạn khác vẫn có', () {
      final map = sampleMapJson();
      _list(_day(map, 0)['segments']).first
        ..['status'] = 'unavailable'
        ..['encodedPolyline'] = null;

      final result = _map(map, sampleItineraryJson());

      expect(result.days.first.segments.first.routePoints, isNull);
      expect(result.days[2].segments.single.routePoints, hasLength(3));
    });

    test('chặng không có source → isEstimate = false, sourceName null', () {
      final itinerary = sampleItineraryJson();
      _list(_day(itinerary, 0)['legs']).first.remove('source');

      final segment = _map(sampleMapJson(), itinerary).days.first.segments.first;

      expect(segment.sourceName, isNull);
      expect(segment.isEstimate, isFalse);
    });
  });

  group('TC-03 · bản giả', () {
    test('kịch bản error, offline, empty · lệch phiên bản', () async {
      final repo = FakeTripMapRepository(scenario: TripMapScenario.error);
      expect(((await repo.load(sampleTripId)) as Err).failure, isA<ServerFailure>());

      repo.scenario = TripMapScenario.offline;
      expect(((await repo.load(sampleTripId)) as Err).failure, isA<OfflineFailure>());

      repo.scenario = TripMapScenario.empty;
      final empty = ((await repo.load(sampleTripId)) as Ok<TripMap>).value;
      expect(empty.days.every((d) => d.stops.isEmpty), isTrue);

      repo
        ..scenario = TripMapScenario.normal
        ..setItineraryVersionDrift();
      final drift = ((await repo.load(sampleTripId)) as Ok<TripMap>).value;
      expect(drift.mapVersionMatches, isFalse);
      expect(repo.loads, 4);
    });
  });

  group('TC-04 · gắn provider', () {
    test('devOverrides và remoteOverrides đều gắn RemoteTripMapRepository', () {
      final dev = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(dev.dispose);
      addTearDown(remote.dispose);

      expect(dev.read(tripMapRepositoryProvider), isA<RemoteTripMapRepository>());
      expect(remote.read(tripMapRepositoryProvider), isA<RemoteTripMapRepository>());
    });

    test('không override thì ném UnimplementedError', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(() => container.read(tripMapRepositoryProvider), throwsA(anything));
    });
  });

  group('TC-23 · RemoteTripMapRepository', () {
    late _Adapter adapter;
    late RemoteTripMapRepository repo;

    void build(ResponseBody Function(RequestOptions) handler) {
      adapter = _Adapter(handler);
      final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
      addTearDown(client.close);
      repo = RemoteTripMapRepository(api: TripMapApi(client));
    }

    final mapPath = '/api/app/v1/routing/trips/$sampleTripId/itinerary/map';
    final itineraryPath = '/api/app/v1/itinerary/trips/$sampleTripId/itinerary';

    ResponseBody ok(RequestOptions o) => _json({
      'success': true,
      'data': o.path == mapPath ? sampleMapJson() : sampleItineraryJson(),
    });

    test('hai 200 → Ok, gọi đúng hai đường dẫn, không có date', () async {
      build(ok);

      final result = await repo.load(sampleTripId);

      expect(result, isA<Ok<TripMap>>());
      expect(adapter.requests.map((r) => r.path).toSet(), {mapPath, itineraryPath});
      expect(adapter.requests.every((r) => r.method == 'GET'), isTrue);
      expect(adapter.requests.every((r) => !r.queryParameters.containsKey('date')), isTrue);
      expect(((result as Ok<TripMap>).value).days.first.stops, hasLength(4));
    });

    test('bản đồ 404 ITINERARY_NOT_FOUND → ApiFailure cùng mã', () async {
      build(
        (o) => o.path == mapPath
            ? _json({
                'success': false,
                'error': {'code': 'ITINERARY_NOT_FOUND', 'messageVi': 'Chuyến đi chưa có lịch trình.'},
              }, status: 404)
            : ok(o),
      );

      final failure = ((await repo.load(sampleTripId)) as Err).failure;

      expect(failure, isA<ApiFailure>());
      expect((failure as ApiFailure).code, 'ITINERARY_NOT_FOUND');
    });

    test('lịch 500 → ServerFailure', () async {
      build((o) => o.path == itineraryPath ? _json({'success': false}, status: 500) : ok(o));

      expect(((await repo.load(sampleTripId)) as Err).failure, isA<ServerFailure>());
    });

    test('cả hai lỗi → trả lỗi của bản đồ', () async {
      build(
        (o) => o.path == mapPath
            ? _json({
                'success': false,
                'error': {'code': 'TRIP_NOT_FOUND', 'messageVi': 'Không tìm thấy chuyến đi.'},
              }, status: 404)
            : _json({'success': false}, status: 500),
      );

      final failure = ((await repo.load(sampleTripId)) as Err).failure;

      expect((failure as ApiFailure).code, 'TRIP_NOT_FOUND');
    });

    test('mất mạng → OfflineFailure', () async {
      build((_) => throw const SocketException('mất mạng'));

      expect(((await repo.load(sampleTripId)) as Err).failure, isA<OfflineFailure>());
    });

    test('ngày sai dạng trong thân → ServerFailure, không ném qua lớp', () async {
      build((o) {
        final data = o.path == mapPath ? sampleMapJson() : sampleItineraryJson();
        _day(data, 0)['date'] = 'không-phải-ngày';
        return _json({'success': true, 'data': data});
      });

      expect(((await repo.load(sampleTripId)) as Err).failure, isA<ServerFailure>());
    });
  });
}
