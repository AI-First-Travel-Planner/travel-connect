// TASK-185 · TC-T185-13: lịch trình công khai có ghé một nơi trên staging thật, chỉ đọc. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca có token cần `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/place/data/place_shared_trip_api.dart';
import 'package:travel_connect/features/place/data/remote_place_shared_trip_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

/// `placeId` đầu tiên trong cây JSON của một chuyến.
String? _firstPlaceId(Object? node) {
  if (node is Map) {
    if (node['placeId'] case final String id) return id;
    if (node['place'] case {'id': final String id}) return id;
    for (final value in node.values) {
      if (_firstPlaceId(value) case final id?) return id;
    }
  } else if (node is List) {
    for (final value in node) {
      if (_firstPlaceId(value) case final id?) return id;
    }
  }
  return null;
}

void main() {
  test('không token: bị từ chối', () async {
    final repo = RemotePlaceSharedTripRepository(api: PlaceSharedTripApi(_client(null)));
    final result = await repo.fetch('01900000-0000-7000-8000-0000000e0101', limit: 20, offset: 0);

    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('TC-T185-13 · nơi có trong một chuyến công khai: total từ 1 và có chuyến đó', () async {
    final client = _client(_idToken);
    final feed = await client.get(
      '/api/app/v1/community/feed',
      query: {'tab': 'for_you', 'limit': 50, 'offset': 0},
      parse: (data) => [
        for (final row in data as List)
          if (row case {'kind': 'shared_trip', 'sharedTrip': {'id': final String id}}) id,
      ],
    );
    for (final tripId in (feed as Ok<List<String>>).value) {
      final detail = await client.get(
        '/api/app/v1/community/shared-trips/${Uri.encodeComponent(tripId)}',
        parse: _firstPlaceId,
      );
      final placeId = detail is Ok<String?> ? detail.value : null;
      if (placeId == null) continue;

      final repo = RemotePlaceSharedTripRepository(api: PlaceSharedTripApi(client));
      final ids = <String>{};
      var total = 1;
      for (var offset = 0; offset < total && !ids.contains(tripId); offset += 50) {
        final page =
            ((await repo.fetch(placeId, limit: 50, offset: offset)) as Ok<CommunityPage<SharedTripSummary>>).value;
        total = page.total;
        ids.addAll(page.items.map((t) => t.id));
      }
      expect(total, greaterThanOrEqualTo(1));
      expect(ids, contains(tripId));
      return;
    }
    markTestSkipped('bảng tin staging không có chuyến công khai nào có nơi trong lịch');
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
