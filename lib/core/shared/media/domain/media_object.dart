import '../../../result/failure.dart';

/// Loại ảnh của `media-api.md` v0.1.1 §3.3; [wire] là giá trị trên API.
enum MediaKind {
  tripCover('trip_cover'),
  tripMemory('trip_memory'),
  receipt('receipt'),
  assistantAttachment('assistant_attachment'),
  checkin('checkin'),
  avatar('avatar'),
  chatImage('chat_image'),
  contribution('contribution');

  const MediaKind(this.wire);

  final String wire;
}

enum MediaStatus {
  awaitingUpload('awaiting_upload'),
  processing('processing'),
  ready('ready'),
  rejected('rejected'),
  failed('failed');

  const MediaStatus(this.wire);

  final String wire;

  bool get isFinal => this == ready || this == rejected || this == failed;
}

enum ModerationStatus {
  notRequired('not_required'),
  pending('pending'),
  passed('passed'),
  failed('failed');

  const ModerationStatus(this.wire);

  final String wire;
}

enum RejectionReason {
  tooLarge('too_large'),
  unsupportedType('unsupported_type'),
  unreadableImage('unreadable_image'),

  /// Màn gọi hiện "Ảnh này không phù hợp quy tắc cộng đồng" (AC-NN-87.3).
  moderationFailed('moderation_failed');

  const RejectionReason(this.wire);

  final String wire;
}

enum FailureReason {
  /// Ảnh vẫn còn GPS sau khi kho xử lý: mời chọn ảnh khác.
  gpsStripFailed('gps_strip_failed'),

  /// Kiểm nội dung quá 60 giây: cho thử lại chính ảnh đó.
  moderationTimeout('moderation_timeout');

  const FailureReason(this.wire);

  final String wire;
}

/// Ảnh đã đăng ký ở Backend (§3.1). Giá trị enum máy chủ thêm sau này là `null`, riêng [status] lạ là `processing`.
class MediaObject {
  const MediaObject({
    required this.mediaId,
    required this.kind,
    required this.status,
    required this.moderation,
    required this.rejectionReason,
    required this.failureReason,
    required this.width,
    required this.height,
    required this.url,
    required this.thumbUrl,
  });

  final String mediaId;
  final MediaKind? kind;
  final MediaStatus status;
  final ModerationStatus? moderation;
  final RejectionReason? rejectionReason;
  final FailureReason? failureReason;
  final int? width;
  final int? height;

  /// [url], [thumbUrl] là URL ký: không lưu lâu, không log (§1.3).
  final String? url;
  final String? thumbUrl;
}

/// Chữ ký tải một ảnh lên kho (§3.2). [fields] là bí mật ngắn hạn: gửi nguyên văn, không đọc, không log.
class MediaUploadTicket {
  const MediaUploadTicket({
    required this.url,
    required this.method,
    required this.fileField,
    required this.fields,
    required this.expiresAt,
  });

  final String url;
  final String method;
  final String fileField;
  final Map<String, String> fields;
  final DateTime expiresAt;
}

/// Lỗi phát hiện ở app hoặc ở kho, không có mã của Backend. Màn gọi tự đặt chữ.
enum MediaUploadIssue {
  /// Không mở được thư viện hoặc máy ảnh.
  pickerFailed,

  /// Người dùng không cho dùng máy ảnh.
  cameraDenied,
  tooLarge,
  unsupported,
  metadataNotRemoved,

  /// Kho trả 4xx: ảnh chưa được lưu.
  storeRejected,

  /// Quá 60 giây chưa có kết quả kiểm: xử lý như [FailureReason.moderationTimeout].
  checkTimeout,
}

sealed class MediaUploadError {
  const MediaUploadError();
}

final class MediaIssue extends MediaUploadError {
  const MediaIssue(this.issue);

  final MediaUploadIssue issue;
}

/// Lỗi mạng hoặc lỗi Backend trả về (`MEDIA_*`, `COMMON_*`).
final class MediaRequestFailed extends MediaUploadError {
  const MediaRequestFailed(this.failure);

  final Failure failure;
}
