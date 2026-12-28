// TASK-145 · TC-T145-16: ảnh thật của một nơi trong chuyến trên staging, không mock.
// Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//     --dart-define=STAGING_ID_TOKEN=<ID token tài khoản thử> --dart-define=STAGING_TRIP_ID=<chuyến đã chọn phương án>
// Thiếu biến thì tự bỏ qua. Không in URL ảnh, tên nơi, placeId.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/map/data/remote_trip_map_photos_repository.dart';
import 'package:travel_connect/features/map/data/remote_trip_map_repository.dart';
import 'package:travel_connect/features/map/data/trip_map_api.dart';
import 'package:travel_connect/features/map/domain/trip_map.dart';
import 'package:travel_connect/features/map/domain/trip_map_photos.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _tripId = String.fromEnvironment('STAGING_TRIP_ID');

void main() {
  test(
    'TC-T145-16 ảnh của các nơi trong chuyến: https, tối đa 5',
    skip: (_baseUrl.isEmpty || _idToken.isEmpty || _tripId.isEmpty) ? 'chưa truyền STAGING_ID_TOKEN, STAGING_TRIP_ID' : null,
    () async {
      final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(_idToken));
      addTearDown(client.close);
      final api = TripMapApi(client);
      final map = (await RemoteTripMapRepository(api: api).load(_tripId) as Ok<TripMap>).value;
      final ids = {
        for (final d in map.days)
          for (final s in d.stops)
            if (s.placeId != null) s.placeId!,
      };
      expect(ids, isNotEmpty);
      var withPhotos = 0;
      for (final id in ids.take(5)) {
        final photos = (await RemoteTripMapPhotosRepository(api: api).load(id) as Ok<List<MapPhoto>>).value;
        expect(photos.length, lessThanOrEqualTo(5));
        expect(photos.every((p) => p.url.scheme == 'https'), isTrue);
        if (photos.isNotEmpty) withPhotos++;
      }
      // ignore: avoid_print
      print('TC-T145-16: $withPhotos/${ids.take(5).length} nơi có ảnh');
    },
  );
}
