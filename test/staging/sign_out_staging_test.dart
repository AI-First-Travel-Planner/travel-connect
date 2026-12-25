// TASK-015 · TC-05: đăng xuất trên staging thật. Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca có token cần `--dart-define=STAGING_SIGN_OUT_TOKEN=<token>` của một tài khoản thử. Token bị thu hồi sau khi
// chạy nên dùng khoá riêng, không chung `STAGING_ID_TOKEN` với các bộ test khác.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/data/auth_api.dart';
import 'package:travel_connect/features/auth/data/dto/auth_dto.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _token = String.fromEnvironment('STAGING_SIGN_OUT_TOKEN');

AuthApi _api(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return AuthApi(client);
}

void main() {
  test('không token: 401', () async {
    expect(((await _api(null).signOut()) as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test(
    'có token: đăng xuất xong thì token cũ bị từ chối',
    () async {
      final api = _api(_token);
      expect(await api.signOut(), isA<Ok<SignOutDto>>());
      final failure = ((await api.getMe()) as Err).failure;
      expect((failure as UnauthenticatedFailure).code, 'AUTH_SESSION_REVOKED');
    },
    skip: _baseUrl.isEmpty || _token.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_SIGN_OUT_TOKEN' : null,
  );
}
