/// Mức log, tăng dần theo độ nghiêm trọng.
enum DebugLogLevel {
  /// Chi tiết nhất (logger `trace`).
  verbose,

  /// Gỡ lỗi.
  debug,

  /// Thông tin.
  info,

  /// Cảnh báo (vd HTTP 4xx).
  warning,

  /// Lỗi (HTTP 5xx, timeout, exception).
  error,
}

/// Nguồn sinh ra dòng log.
enum DebugLogCategory {
  /// Request/response qua Dio.
  network,

  /// Exception/crash (FlutterError · PlatformDispatcher · zone).
  error,

  /// `debugPrint` + gọi tay `DebugLogger.log`.
  console,
}

/// Chi tiết một lượt gọi mạng — request và response gộp chung một entry.
class NetworkDetail {
  /// Tạo chi tiết network. Header/body đã qua redactor trước khi vào đây.
  const NetworkDetail({
    required this.method,
    required this.url,
    required this.requestHeaders,
    this.requestBody,
    this.statusCode,
    this.responseHeaders = const <String, String>{},
    this.responseBody,
    this.durationMs,
    this.errorType,
    this.errorMessage,
  });

  /// `GET` · `POST`…
  final String method;

  /// URL đầy đủ, query đã redact.
  final String url;

  /// Header request đã redact.
  final Map<String, String> requestHeaders;

  /// Body request đã redact (JSON thụt 2 cách nếu parse được).
  final String? requestBody;

  /// Mã HTTP — `null` khi chưa có response (đang chờ hoặc lỗi mạng).
  final int? statusCode;

  /// Header response đã redact.
  final Map<String, String> responseHeaders;

  /// Body response đã redact.
  final String? responseBody;

  /// Thời gian từ lúc request rời interceptor tới lúc có response/lỗi.
  final int? durationMs;

  /// `DioExceptionType.name` khi lỗi (`connectionTimeout`, `badResponse`…).
  final String? errorType;

  /// Thông điệp lỗi Dio.
  final String? errorMessage;

  /// Chưa có response lẫn lỗi.
  bool get isPending => statusCode == null && errorType == null;

  /// Bản sao với phần response đã điền.
  NetworkDetail complete({
    int? statusCode,
    Map<String, String>? responseHeaders,
    String? responseBody,
    int? durationMs,
    String? errorType,
    String? errorMessage,
  }) => NetworkDetail(
    method: method,
    url: url,
    requestHeaders: requestHeaders,
    requestBody: requestBody,
    statusCode: statusCode,
    responseHeaders: responseHeaders ?? const <String, String>{},
    responseBody: responseBody,
    durationMs: durationMs,
    errorType: errorType,
    errorMessage: errorMessage,
  );
}

/// Một dòng trong buffer.
class DebugLogEntry {
  /// Tạo entry. [detail] là payload đầy đủ (dùng cho search + màn chi tiết).
  DebugLogEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.category,
    required this.title,
    required this.detail,
    this.tag,
    this.network,
    this.errorType,
    this.stackTrace,
    this.screen,
  });

  /// Tăng dần trong một lần chạy app.
  final int id;

  /// Thời điểm tạo.
  final DateTime timestamp;

  /// Mức log.
  final DebugLogLevel level;

  /// Nguồn.
  final DebugLogCategory category;

  /// Dòng tóm tắt hiện trong list.
  final String title;

  /// Payload đầy đủ.
  final String detail;

  /// Nhãn tuỳ chọn (`logger`, `debugPrint`, `zone`…).
  final String? tag;

  /// Có khi [category] là [DebugLogCategory.network].
  final NetworkDetail? network;

  /// Kiểu exception (`runtimeType`) — entry lỗi và console có kèm error.
  final String? errorType;

  /// Stack trace đầy đủ, nếu có.
  final String? stackTrace;

  /// Mã màn đang mở lúc tạo (với lượt gọi mạng là lúc gửi đi); `null` khi chưa có màn nào.
  final int? screen;

  /// Chuỗi thường-hoá để search — tính một lần, không tính lại mỗi phím gõ.
  late final String searchText = [
    title,
    detail,
    tag ?? '',
    errorType ?? '',
    network?.url ?? '',
    network?.requestBody ?? '',
    network?.responseBody ?? '',
  ].join('\n').toLowerCase();

  /// Bản sao đổi [level]/[title]/[network] — dùng khi response về.
  DebugLogEntry copyWith({
    DebugLogLevel? level,
    String? title,
    NetworkDetail? network,
  }) => DebugLogEntry(
    id: id,
    timestamp: timestamp,
    level: level ?? this.level,
    category: category,
    title: title ?? this.title,
    detail: detail,
    tag: tag,
    network: network ?? this.network,
    errorType: errorType,
    stackTrace: stackTrace,
    screen: screen,
  );
}
