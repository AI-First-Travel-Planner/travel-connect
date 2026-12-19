import 'package:dio/dio.dart';

import 'uuid_v7.dart';

/// Nguồn access token. Trả `null` khi chưa đăng nhập thì không gắn `Authorization`.
abstract interface class AccessTokenSource {
  Future<String?> token();
}

/// Token cố định: bản giả (`mock:user-a`) và bản thật khi chưa có backend.
class StaticAccessTokenSource implements AccessTokenSource {
  const StaticAccessTokenSource(this._token);

  final String? _token;

  @override
  Future<String?> token() async => _token;
}

/// Gắn 4 header theo quy ước contract (README §1.1). Không log header hay body (NFR-02).
class ApiHeaderInterceptor extends Interceptor {
  ApiHeaderInterceptor(this._tokens);

  final AccessTokenSource _tokens;

  static const idempotencyKeyHeader = 'Idempotency-Key';

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokens.token();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    options.headers['X-Correlation-Id'] = generateUuidV7();
    options.headers['Accept-Language'] = 'vi';
    // NFR-13: thử lại giữ nguyên key. Request đã có key (caller truyền hoặc gửi lại
    // cùng RequestOptions) thì không sinh mới.
    if (options.method == 'POST' && options.headers[idempotencyKeyHeader] == null) {
      options.headers[idempotencyKeyHeader] = generateUuidV7();
    }
    handler.next(options);
  }
}
