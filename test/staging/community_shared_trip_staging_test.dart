// TASK-113 · TC-T113-12: gọi `travel-backend` staging thật cho community-api §2.6, không mock. Bỏ qua
// khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json --dart-define=STAGING_ID_TOKEN=<token>
//
// Cần ID token của một tài khoản thử trên staging; không truyền thì bỏ qua (CI chưa có tài khoản thật). Chỉ đọc, không
// chép chuyến. Bảng tin không có chuyến nào thì bỏ qua. TASK-221 · TC-T221-18: vị trí của các nơi.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/remote_shared_trip_repository.dart';
import 'package:travel_connect/core/shared/community/data/shared_trip_api.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

/// Mã các chuyến chia sẻ trong bảng tin; bỏ bài check-in (community-api §3.8).
Future<List<String>> _sharedTripIds(ApiClient client) async {
  final feed = await client.getEnvelope('/api/app/v1/community/feed', query: {'tab': 'for_you', 'limit': 20});
  final items = ((feed as Ok<Map<String, dynamic>>).value['data'] as List).cast<Map<String, dynamic>>();
  return [
    for (final item in items)
      if (item['kind'] == 'shared_trip') (item['sharedTrip'] as Map<String, dynamic>)['id'] as String,
  ];
}

void main() {
  test('TC-T113-12: mở một chuyến lấy từ bảng tin thì Ok và mỗi hoạt động có tên khác rỗng', () async {
    final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
    addTearDown(client.close);

    final ids = await _sharedTripIds(client);
    if (ids.isEmpty) {
      markTestSkipped('bảng tin staging không có chuyến nào để mở');
      return;
    }
    final sharedTripId = ids.first;

    final repo = RemoteSharedTripRepository(trips: SharedTripApi(client));
    final result = await repo.fetchSharedTrip(sharedTripId);

    final detail = (result as Ok<SharedTripDetail>).value;
    expect(detail.summary.id, sharedTripId);
    for (final day in detail.days ?? const <SharedDay>[]) {
      for (final activity in day.activities) {
        expect(activity.name, isNotEmpty);
      }
    }
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);

  test('TC-T221-18: có chuyến mà nơi trong lịch có vị trí ở Việt Nam', () async {
    final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
    addTearDown(client.close);
    final repo = RemoteSharedTripRepository(trips: SharedTripApi(client));

    var activities = 0;
    for (final id in await _sharedTripIds(client)) {
      final detail = ((await repo.fetchSharedTrip(id)) as Ok<SharedTripDetail>).value;
      final places = [for (final day in detail.days ?? const <SharedDay>[]) ...day.activities];
      activities += places.length;
      final position = [for (final p in places) ?p.position].firstOrNull;
      if (position == null) continue;
      expect(position.lat, inInclusiveRange(6, 24));
      expect(position.lng, inInclusiveRange(102, 118));
      return;
    }
    if (activities == 0) {
      markTestSkipped('không chuyến nào trên bảng tin staging còn hoạt động trong lịch');
      return;
    }
    fail('$activities hoạt động trên staging, không nơi nào có vị trí');
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);

  // TASK-195: link không có thật, chỉ đọc.
  Future<Failure> openMissingLink(String? token) async {
    final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
    addTearDown(client.close);
    final repo = RemoteSharedTripRepository(trips: SharedTripApi(client));
    return ((await repo.resolveLink('khong-co-that')) as Err<String>).failure;
  }

  test('TC-T195-17: mở link khi không có token đăng nhập thì lỗi chưa đăng nhập', () async {
    expect(await openMissingLink(null), isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('TC-T195-17: đã đăng nhập, link không có thật thì không tìm thấy chuyến', () async {
    final failure = await openMissingLink(_idToken);
    expect((failure as ApiFailure).code, 'COMMUNITY_SHARED_TRIP_NOT_FOUND');
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
