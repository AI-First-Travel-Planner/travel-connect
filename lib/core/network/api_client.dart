import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../result/failure.dart';
import '../result/result.dart';
import 'api_envelope.dart';
import 'api_interceptors.dart';

/// Thời gian chờ tạm: nguồn im lặng, suy luận chưa đo (TASK-002 §11 A3). Đổi ở đây, một chỗ.
const _connectTimeout = Duration(seconds: 15);
const _receiveTimeout = Duration(seconds: 30);

/// Mã 401 mà app coi là phải đăng nhập lại (README §1.3). Mã 401 khác là lỗi nghiệp vụ của feature.
const _unauthenticatedCodes = {
  'AUTH_TOKEN_MISSING',
  'AUTH_TOKEN_INVALID',
  'AUTH_TOKEN_EXPIRED',
  'AUTH_SESSION_REVOKED',
};

/// Client API chung: gắn 4 header, đọc envelope, đổi mọi lỗi về [Failure]. Không throw.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required AccessTokenSource tokens,
    HttpClientAdapter? adapter,
    List<Interceptor> interceptors = const [],
  }) : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: _connectTimeout,
            receiveTimeout: _receiveTimeout,
            // Đọc body dạng chữ rồi tự giải mã: body 5xx của proxy có thể không phải JSON.
            responseType: ResponseType.plain,
            validateStatus: (_) => true,
          ),
        ) {
    // Không tự ghi log: header có token, body có email (NFR-02). [interceptors] chỉ có ở bản dev và staging,
    // là màn log lắc máy, tự che dữ liệu trước khi giữ trong bộ nhớ.
    dio.interceptors
      ..add(ApiHeaderInterceptor(tokens))
      ..addAll(interceptors);
    if (adapter != null) dio.httpClientAdapter = adapter;
  }

  final Dio dio;

  Future<Result<Map<String, dynamic>>> getEnvelope(String path, {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query, envelope: true, parse: (body) => body as Map<String, dynamic>);

  Future<Result<T>> get<T>(String path, {Map<String, dynamic>? query, required T Function(Object? data) parse}) =>
      _send('GET', path, query: query, parse: parse);

  /// [idempotencyKey] bắt buộc: repository sinh bằng `generateUuidV7()` một lần cho mỗi thao tác
  /// của người dùng và truyền lại đúng key đó khi thử lại, để máy chủ nhận ra bản trùng (NFR-13).
  /// Client không tự sinh key vì không biết hai lần gọi có cùng một thao tác hay không.
  Future<Result<T>> post<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required String idempotencyKey,
    required T Function(Object? data) parse,
  }) =>
      _send('POST', path, body: body, query: query, idempotencyKey: idempotencyKey, parse: parse);

  /// Chỉ dùng cho POST mà contract ghi rõ không cần `Idempotency-Key` (vd `POST /account/sign-out`).
  Future<Result<T>> postWithoutIdempotency<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(Object? data) parse,
  }) =>
      _send('POST', path, body: body, query: query, skipIdempotency: true, parse: parse);

  Future<Result<T>> put<T>(String path, {Object? body, required T Function(Object? data) parse}) =>
      _send('PUT', path, body: body, parse: parse);

  /// [contentType] cho contract đòi kiểu riêng, vd `application/merge-patch+json` (trip-api §2.5).
  Future<Result<T>> patch<T>(
    String path, {
    Object? body,
    String? contentType,
    required T Function(Object? data) parse,
  }) =>
      _send('PATCH', path, body: body, contentType: contentType, parse: parse);

  Future<Result<T>> delete<T>(String path, {Map<String, dynamic>? query, required T Function(Object? data) parse}) =>
      _send('DELETE', path, query: query, parse: parse);

  void close() => dio.close();

  Future<Result<T>> _send<T>(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    String? contentType,
    String? idempotencyKey,
    bool skipIdempotency = false,
    bool envelope = false,
    required T Function(Object? data) parse,
  }) async {
    try {
      final response = await dio.request<String>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          contentType: contentType,
          headers: {ApiHeaderInterceptor.idempotencyKeyHeader: ?idempotencyKey},
          extra: skipIdempotency ? const {ApiHeaderInterceptor.skipIdempotencyKeyExtra: true} : null,
        ),
      );
      return _fromResponse(response, parse, envelope);
    } on DioException catch (e) {
      return Err(_fromDioException(e));
    }
  }

  Result<T> _fromResponse<T>(Response<String> response, T Function(Object? data) parse, bool envelope) {
    final status = response.statusCode ?? 0;
    final body = _decode(response.data);

    if (status >= 200 && status < 300) {
      // Contract có 204 không body (account, place, profile, saved): thành công, dữ liệu là null.
      final noBody = response.data == null || response.data!.trim().isEmpty;
      if (noBody) return _parsed(parse, null);
      if (body is! Map<String, dynamic> || body['success'] != true) return const Err(ServerFailure());
      return _parsed(parse, envelope ? body : body['data']);
    }
    return Err(_failureFromError(status, body, retryAfter: response.headers.value('retry-after')));
  }

  Result<T> _parsed<T>(T Function(Object? data) parse, Object? data) {
    try {
      return Ok(parse(data));
    } catch (_) {
      // parse sai nghĩa là máy chủ trả hình dạng khác contract: coi như lỗi máy chủ, không hiện chi tiết.
      return const Err(ServerFailure());
    }
  }

  /// Bảng đổi lỗi ở TASK-002 §7: nơi duy nhất quyết một phản hồi lỗi thành nhánh nào của [Failure].
  Failure _failureFromError(int status, Object? body, {String? retryAfter}) {
    final retrySeconds = int.tryParse(retryAfter ?? '');
    final envelope = _errorEnvelope(body);
    if (envelope == null) return const ServerFailure();

    final error = envelope.error;
    final correlationId = error.details?.correlationId;
    if (status == 401 && _unauthenticatedCodes.contains(error.code)) {
      return UnauthenticatedFailure(code: error.code, messageVi: error.messageVi, correlationId: correlationId);
    }
    if (status >= 500) {
      return ServerFailure(code: error.code, messageVi: error.messageVi, correlationId: correlationId);
    }
    return ApiFailure(
      code: error.code,
      messageVi: error.messageVi,
      messageEn: error.messageEn,
      fieldErrors: [
        for (final f in error.details?.fieldErrors ?? const <FieldErrorDto>[])
          FieldError(field: f.field, code: f.code, messageVi: f.messageVi),
      ],
      reason: error.details?.reason,
      correlationId: correlationId,
      retryAfter: retrySeconds == null ? null : Duration(seconds: retrySeconds),
    );
  }

  ApiErrorEnvelopeDto? _errorEnvelope(Object? body) {
    if (body is! Map<String, dynamic> || body['success'] != false) return null;
    try {
      return ApiErrorEnvelopeDto.fromJson(body);
    } catch (_) {
      return null;
    }
  }

  Failure _fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        return const OfflineFailure();
      case DioExceptionType.unknown:
        return e.error is SocketException ? const OfflineFailure() : const NetworkFailure();
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      // Huỷ chưa có nhánh riêng; TASK-007 quyết có thêm `cancelled` hay không (A6).
      case DioExceptionType.cancel:
        return const NetworkFailure();
    }
  }

  Object? _decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }
}
