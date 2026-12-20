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
  static const skipIdempotencyKeyExtra = 'skipIdempotencyKey';

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokens.token();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    options.headers['X-Correlation-Id'] = generateUuidV7();
    options.headers['Accept-Language'] = 'vi';
    final skipIdempotency = options.extra[skipIdempotencyKeyExtra] == true;
    // NFR-13: key do repository sinh một lần cho mỗi thao tác của người dùng và giữ khi thử lại.
    // Interceptor mà tự sinh thì lần thử lại có thể mang key mới và tạo bản ghi trùng.
    assert(
      options.method != 'POST' ||
          skipIdempotency ||
          (options.headers[idempotencyKeyHeader] as String?)?.isNotEmpty == true,
      'POST thiếu Idempotency-Key: dùng ApiClient.post và truyền idempotencyKey',
    );
    handler.next(options);
  }
}
