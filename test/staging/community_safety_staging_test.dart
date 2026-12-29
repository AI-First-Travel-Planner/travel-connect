// TASK-112 · TC-T112-11: gọi `travel-backend` staging thật cho community-api §2.3, không mock. Bỏ qua khi không truyền
// API_BASE_URL hoặc STAGING_ID_TOKEN. Ẩn một id ngẫu nhiên nên không để lại dữ liệu. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json --dart-define=STAGING_ID_TOKEN=<token>

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/remote_safety_repository.dart';
import 'package:travel_connect/core/shared/community/data/safety_api.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

void main() {
  test('có token: ẩn người không tồn tại thì COMMUNITY_PROFILE_NOT_FOUND', () async {
    final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
    addTearDown(client.close);

    final result = await RemoteSafetyRepository(SafetyApi(client)).setAuthorHidden(generateUuidV7(), true);

    expect(((result as Err).failure as ApiFailure).code, 'COMMUNITY_PROFILE_NOT_FOUND');
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
