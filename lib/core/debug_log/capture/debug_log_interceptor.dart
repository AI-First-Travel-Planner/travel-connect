import 'package:dio/dio.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';

/// Interceptor Dio ghi mỗi lượt gọi thành MỘT entry: `onRequest` mở entry,
/// `onResponse`/`onError` điền status · header · body · duration theo id
/// giấu trong `options.extra`.
///
/// Gắn cuối chuỗi interceptor để thấy header thật đã gắn. Mọi thứ đã che trước khi lưu.
class DebugLogInterceptor extends Interceptor {
  DebugLogInterceptor({DebugLogger? logger}) : _logger = logger ?? DebugLogger.instance;

  final DebugLogger _logger;

  static const String _idKey = 'debug_log.id';
  static const String _startKey = 'debug_log.startMicros';

  /// Lỗi của công cụ log không được đổi kết quả lượt gọi.
  void _safely(void Function() record) {
    try {
      record();
    } catch (error) {
      _logger.w('Không ghi được lượt gọi (${error.runtimeType})', tag: 'debug_log');
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _safely(() => _start(options));
    handler.next(options);
  }

  void _start(RequestOptions options) {
    final redactor = _logger.redactor;
    final id = _logger.startNetwork(
      NetworkDetail(
        method: options.method,
        url: redactor.url(options.uri),
        requestHeaders: redactor.headers(options.headers),
        requestBody: redactor.body(_describe(options.data), isRequest: true),
      ),
    );
    // Gán mới mỗi lượt: gửi lại bằng cùng `options` phải ra mục mới, không đè mục cũ.
    options.extra[_idKey] = id;
    options.extra[_startKey] = DateTime.now().microsecondsSinceEpoch;
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _safely(() => _complete(response.requestOptions, response: response));
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _safely(() => _complete(err.requestOptions, response: err.response, error: err));
    handler.next(err);
  }

  void _complete(
    RequestOptions options, {
    Response<Object?>? response,
    DioException? error,
  }) {
    final id = options.extra[_idKey];
    if (id is! int) return;
    final start = options.extra[_startKey];
    final durationMs = start is int
        ? (DateTime.now().microsecondsSinceEpoch - start) ~/ 1000
        : null;
    final redactor = _logger.redactor;
    final responseHeaders = response == null
        ? null
        : redactor.headers(response.headers.map);
    final responseBody = redactor.body(response?.data, isRequest: false);
    _logger.completeNetwork(
      id,
      (request) => request.complete(
        statusCode: response?.statusCode,
        responseHeaders: responseHeaders,
        responseBody: responseBody,
        durationMs: durationMs,
        errorType: error?.type.name,
        errorMessage: error?.message == null ? null : redactor.text(error!.message!),
      ),
    );
  }

  /// `FormData` không encode JSON được và `toString()` in nguyên giá trị field
  /// ⇒ đổi sang Map để redactor che theo khoá như body thường.
  static Object? _describe(Object? data) => switch (data) {
    final FormData form => <String, Object?>{
      'fields': <String, String>{
        for (final MapEntry(:key, :value) in form.fields) key: value,
      },
      'files': [
        for (final MapEntry(:key, :value) in form.files)
          '$key: ${value.filename ?? '-'} (${value.length} bytes)',
      ],
    },
    _ => data,
  };
}
