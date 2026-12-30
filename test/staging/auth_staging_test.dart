// Gọi `travel-backend` staging thật, không mock. Bỏ qua khi không truyền API_BASE_URL, nên bộ test
// thường (CI) không phụ thuộc mạng. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Chỉ gồm các ca không cần tài khoản hay hộp thư. Đăng ký, xác minh và đặt lại mật khẩu đầy đủ
// cần tài khoản thử và hộp thư nhận mail (journal 2026-12-21-bo-tai-khoan-gia.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/data/auth_api.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  late ApiClient client;
  late AuthApi api;

  setUp(() {
    client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(null));
    api = AuthApi(client);
  });
  tearDown(() => client.close());

  group('account-api trên staging', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET /account/legal trả phiên bản điều khoản và hai liên kết', () async {
      final result = await api.getLegal();

      final legal = (result as Ok).value;
      expect(legal.termsVersion, isNotEmpty);
      expect(Uri.parse(legal.termsUrl).hasScheme, isTrue);
      expect(Uri.parse(legal.privacyPolicyUrl).hasScheme, isTrue);
    });

    test('quên mật khẩu với email chưa có tài khoản trả ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE', () async {
      final result = await api.requestPasswordReset(
        email: 'khong-co-${generateUuidV7()}@example.com',
        idempotencyKey: generateUuidV7(),
      );

      final failure = (result as Err).failure;
      expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', 'ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE'));
      expect((failure as ApiFailure).reason, 'not_found');
    });

    test('GET /account/me không có token thì bị từ chối', () async {
      final result = await api.getMe();

      expect(result, isA<Err>());
    });

    test('TC-T173-20 · đăng nhập bằng số sai dạng trả 422 ACCOUNT_PHONE_NOT_SUPPORTED', () async {
      final result = await api.signInWithPhone(phoneNumber: '123', password: 'khong-dung-1');

      expect((result as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', 'ACCOUNT_PHONE_NOT_SUPPORTED'));
    });
  });
}
