/// Mọi lỗi lấy dữ liệu về một kiểu, đủ để màn tách 4 trạng thái (NFR-10):
/// `offline` là mất mạng; `network`, `server`, `api` là lỗi có Thử lại;
/// `unauthenticated` đưa về đăng nhập lại.
sealed class Failure {
  const Failure();

  /// Câu hiện cho người dùng. `null` thì màn tự hiện câu chung: không bao giờ trả chuỗi rỗng (BR-02).
  String? get displayMessage => null;
}

/// Mất kết nối tới máy chủ.
final class OfflineFailure extends Failure {
  const OfflineFailure();
}

/// Hết thời gian chờ hoặc request bị huỷ.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// Lỗi nghiệp vụ 4xx có envelope; feature tự xử lý theo [code].
final class ApiFailure extends Failure {
  const ApiFailure({
    required this.code,
    this.messageVi,
    this.messageEn,
    this.fieldErrors = const [],
    this.reason,
    this.correlationId,
    this.retryAfter,
  });

  final String code;
  final String? messageVi;
  final String? messageEn;
  final List<FieldError> fieldErrors;

  /// Lý do phụ trong `error.details.reason` (vd `google_only`, `email_unverified`, `not_found`).
  final String? reason;

  /// Giữ để gửi kèm góp ý sau này; không hiện, không log (NFR-02).
  final String? correlationId;

  /// Máy chủ bảo chờ chừng này rồi mới gọi lại (header `Retry-After`).
  final Duration? retryAfter;

  @override
  String? get displayMessage => _firstNonBlank(messageVi, messageEn);
}

/// 5xx, hoặc body không đọc được: [code] null khi máy chủ không gửi envelope.
final class ServerFailure extends Failure {
  const ServerFailure({this.code, this.messageVi, this.correlationId});

  final String? code;
  final String? messageVi;
  final String? correlationId;

  @override
  String? get displayMessage => _firstNonBlank(messageVi, null);
}

/// 401 do token thiếu, sai, hết hạn hoặc phiên bị thu hồi.
final class UnauthenticatedFailure extends Failure {
  const UnauthenticatedFailure({required this.code, this.messageVi, this.correlationId});

  final String code;
  final String? messageVi;
  final String? correlationId;

  @override
  String? get displayMessage => _firstNonBlank(messageVi, null);
}

/// Thao tác app chưa gửi được vì máy chủ chưa có route (vd sửa lịch trình, TASK-051 FR-T051-5).
/// Lỗi của app với [code] nội bộ, không phải mã lỗi của contract; không gọi mạng. Là một [ApiFailure]
/// (TASK-051 §11 A2) để các `switch` đầy đủ trên [Failure] không phải thêm nhánh.
final class UnsupportedFailure extends ApiFailure {
  const UnsupportedFailure() : super(code: unsupportedCode);

  static const unsupportedCode = 'APP_UNSUPPORTED';
}

/// Một ô sai trong request; [field] là đường dẫn JSON (vd `interests[2]`).
final class FieldError {
  const FieldError({required this.field, required this.code, required this.messageVi});

  final String field;
  final String code;
  final String messageVi;
}

String? _firstNonBlank(String? first, String? second) {
  if (first != null && first.isNotEmpty) return first;
  if (second != null && second.isNotEmpty) return second;
  return null;
}
