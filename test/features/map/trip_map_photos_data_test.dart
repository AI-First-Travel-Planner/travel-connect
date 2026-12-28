// TASK-145 · TC-T145-1 → 5, 15, 22: ảnh của nơi ở tầng data và state.
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/map/data/dto/trip_map_dto.dart';
import 'package:travel_connect/features/map/data/dto/trip_map_photos_dto.dart';
import 'package:travel_connect/features/map/data/remote_trip_map_photos_repository.dart';
import 'package:travel_connect/features/map/data/trip_map_api.dart';
import 'package:travel_connect/features/map/data/trip_map_mapper.dart';
import 'package:travel_connect/features/map/domain/trip_map_photos.dart';
import 'package:travel_connect/features/map/state/trip_map_photos_controller.dart';

import '../../support/fake_trip_map_photos_repository.dart';
import '../../support/trip_map_sample.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.status, this.body);
  final int status;
  final Object body;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    if (status == 0) throw DioException.connectionError(requestOptions: options, reason: 'mất mạng');
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _photo(Object? url, {Object? width = 1200}) => {'url': url, 'width': width, 'height': 800};

void main() {
  (RemoteTripMapPhotosRepository, _Adapter) repo(int status, Object body) {
    final adapter = _Adapter(status, body);
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('t'), adapter: adapter);
    addTearDown(client.close);
    return (RemoteTripMapPhotosRepository(api: TripMapApi(client)), adapter);
  }

  test('TC-T145-1 bỏ riêng ảnh sai: http, thiếu url, url không phải chuỗi; giữ thứ tự', () async {
    final (r, adapter) = repo(200, {
      'success': true,
      'data': {
        'photos': [_photo('https://a.test/1'), _photo('http://a.test/2'), {'width': 1}, _photo(123), _photo('https://a.test/5')],
      },
    });
    final photos = (await r.load('p1') as Ok<List<MapPhoto>>).value;
    expect([for (final p in photos) p.url.path], ['/1', '/5']);
    expect(adapter.requests.single.path, endsWith('/api/app/v1/place/places/p1'));
  });

  test('TC-T145-2 quá 5 ảnh: giữ 5 ảnh đầu', () {
    final photos = mapPhotosFromPlaceDetail({'photos': [for (var i = 0; i < 7; i++) _photo('https://a.test/$i')]});
    expect([for (final p in photos) p.url.path], ['/0', '/1', '/2', '/3', '/4']);
  });

  test('TC-T145-3 thiếu, null, rỗng: danh sách rỗng; width sai kiểu vẫn giữ ảnh', () {
    expect(mapPhotosFromPlaceDetail(<String, dynamic>{}), isEmpty);
    expect(mapPhotosFromPlaceDetail(<String, dynamic>{'photos': null}), isEmpty);
    expect(mapPhotosFromPlaceDetail(<String, dynamic>{'photos': <Object>[]}), isEmpty);
    final photo = mapPhotosFromPlaceDetail(<String, dynamic>{'photos': [_photo('https://a.test/1', width: '1200')]}).single;
    expect(photo.width, isNull);
    expect(photo.height, 800);
  });

  for (final (name, status) in [('404', 404), ('500', 500), ('mất mạng', 0)]) {
    test('TC-T145-4 $name: repository trả Err, provider trả rỗng', () async {
      final (r, _) = repo(status, {'success': false, 'error': {'code': 'PLACE_NOT_FOUND', 'messageVi': 'Không có'}});
      expect(await r.load('p1'), isA<Err<List<MapPhoto>>>());
      final c = ProviderContainer(overrides: [tripMapPhotosRepositoryProvider.overrideWithValue(r)]);
      addTearDown(c.dispose);
      expect(await c.read(tripMapPhotosProvider('p1').future), isEmpty);
    });
  }

  test('TC-T145-5 placeId của điểm và của nơi không định vị: có, rỗng, thiếu', () {
    final map = sampleMapJson();
    final day = (map['days'] as List).first as Map<String, dynamic>;
    final points = (day['points'] as List).cast<Map<String, dynamic>>();
    points[1]['placeId'] = ' ';
    points[2].remove('placeId');
    final stops = tripMapFromDtos(ItineraryMapDto.fromJson(map), MapItineraryDto.fromJson(sampleItineraryJson())).days.first.stops;
    expect([for (final s in stops) s.placeId], ['p-$sonTraId', null, 'p-$quanDId', null]);
  });

  test('TC-T145-15 bản dev và bản thật đều gắn repository nối backend', () {
    for (final overrides in [devOverrides, remoteOverrides]) {
      final c = ProviderContainer(overrides: overrides);
      addTearDown(c.dispose);
      expect(c.read(tripMapPhotosRepositoryProvider), isA<RemoteTripMapPhotosRepository>());
    }
  });

  testWidgets('TC-T145-22 giữ kết quả 5 phút rồi mới tải lại; lỗi cũng giữ', (tester) async {
    final fake = FakeTripMapPhotosRepository(samplePhotos(1))..byPlace['loi'] = const Err(ServerFailure());
    final c = ProviderContainer(overrides: [tripMapPhotosRepositoryProvider.overrideWithValue(fake)]);
    for (final id in ['a', 'loi']) {
      c.listen(tripMapPhotosProvider(id), (_, _) {}).close();
    }
    await tester.pump(const Duration(minutes: 4));
    c.listen(tripMapPhotosProvider('a'), (_, _) {}).close();
    c.listen(tripMapPhotosProvider('loi'), (_, _) {}).close();
    expect(fake.loaded, ['a', 'loi']);
    await tester.pump(const Duration(minutes: 2));
    c.listen(tripMapPhotosProvider('a'), (_, _) {}).close();
    expect(fake.loaded, ['a', 'loi', 'a']);
    c.dispose();
  });
}
