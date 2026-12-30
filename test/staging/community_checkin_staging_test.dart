// TASK-191 · TC-T191-19: gọi `travel-backend` staging thật cho community-api v0.3 §2.12, không mock. Bỏ qua khi không
// truyền API_BASE_URL. Chạy:
//   flutter test test/staging/community_checkin_staging_test.dart --dart-define-from-file=config/staging.json
//
// Ca có token chỉ đọc, chạy khi truyền thêm `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/checkin/data/checkin_api.dart';
import 'package:travel_connect/features/checkin/data/remote_checkin_repository.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

/// Trung tâm Đà Nẵng, không phải vị trí của ai.
const _center = GeoPoint(16.0678, 108.2208);

CheckinRepository _repo(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemoteCheckinRepository(CheckinApi(client));
}

void main() {
  test('không token thì bị từ chối', () async {
    final result = await _repo(null).suggestPlaces();
    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('TC-T191-19: gợi ý quanh trung tâm Đà Nẵng, tìm không dấu', () async {
    final repo = _repo(_idToken);
    final suggestions = (await repo.suggestPlaces(near: _center) as Ok<CheckinSuggestions>).value;
    expect(suggestions.nearby, isNotEmpty);
    expect([for (final p in suggestions.nearby) p.distanceMeters], everyElement(lessThanOrEqualTo(2000)));

    final found = (await repo.searchPlaces('bao tang', near: _center) as Ok<List<CheckinPlace>>).value;
    expect(found, isNotEmpty);
    expect(found.length, lessThanOrEqualTo(8));
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'cần API_BASE_URL và STAGING_ID_TOKEN' : null);
}
