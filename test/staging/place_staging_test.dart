// TASK-114 · TC-T114-22: chi tiết địa điểm và nơi gần trên staging thật, chỉ đọc. Bỏ qua khi không truyền API_BASE_URL.
// Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca có token cần `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/place/data/place_api.dart';
import 'package:travel_connect/features/place/data/remote_place_repository.dart';
import 'package:travel_connect/features/place/domain/place_detail.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

void main() {
  test('không token: chi tiết và nơi gần đều bị từ chối', () async {
    final repo = RemotePlaceRepository(api: PlaceApi(_client(null)));
    const id = '01900000-0000-7000-8000-0000000e0101';

    expect(((await repo.fetchDetail(id)) as Err).failure, isA<UnauthenticatedFailure>());
    expect(((await repo.fetchNearby(id, PlaceKind.attraction)) as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('có token: lấy một nơi thật, đọc chi tiết và nơi gần, gần trước', () async {
    final client = _client(_idToken);
    // Tìm một placeId thật: điểm đến đầu, rồi nơi tham quan đầu của điểm đến đó.
    final destinations = await client.get(
      '/api/app/v1/trip/destinations',
      parse: (data) => [for (final d in data as List) (d as Map<String, dynamic>)['id'] as String],
    );
    final destinationId = (destinations as Ok<List<String>>).value.first;
    final places = await client.get(
      '/api/app/v1/place/destinations/${Uri.encodeComponent(destinationId)}/places',
      query: {'type': 'attraction', 'limit': 1},
      parse: (data) => [for (final p in data as List) (p as Map<String, dynamic>)['id'] as String],
    );
    final placeId = (places as Ok<List<String>>).value.first;

    final repo = RemotePlaceRepository(api: PlaceApi(client));
    final detail = ((await repo.fetchDetail(placeId)) as Ok<PlaceDetail>).value;
    expect(detail.place.id, placeId);
    expect(detail.place.name, isNotEmpty);
    // TC-T138-24: chưa chắc staging đã nạp ảnh, nên không có ảnh vẫn qua.
    expect(detail.photos.length, lessThanOrEqualTo(5));
    for (final photo in [...detail.photos, ?detail.place.coverPhoto]) {
      expect(photo.url.scheme, 'https');
      expect(photo.author, isNotEmpty);
    }

    final near = ((await repo.fetchNearby(placeId, PlaceKind.attraction)) as Ok<List<NearbyPlace>>).value;
    for (var i = 1; i < near.length; i++) {
      expect(near[i].distanceMeters, greaterThanOrEqualTo(near[i - 1].distanceMeters));
    }
    for (final photo in [for (final n in near) ?n.place.coverPhoto]) {
      expect(photo.url.scheme, 'https');
      expect(photo.author, isNotEmpty);
    }
    expect(near.every((n) => n.place.id != placeId), isTrue, reason: 'không gồm chính nơi đang mở');
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
