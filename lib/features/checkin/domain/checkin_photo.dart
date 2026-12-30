import 'dart:typed_data';

/// Số ảnh tối đa của một bài check-in (AC-KP-62.1).
const maxCheckinPhotos = 6;

enum CheckinPhotoStatus {
  /// Đang bỏ vị trí và thu nhỏ trên máy, chưa có [CheckinPhoto.bytes].
  preparing,

  /// Sẵn sàng tải, chờ người dùng bấm Tiếp.
  idle,

  /// Đang tải lên, hoặc chờ tới lượt.
  uploading,

  /// Đã lên kho, chờ kiểm nội dung.
  checking,

  /// Dùng được, có [CheckinPhoto.mediaId].
  ready,
  failed,
}

/// Vì sao ảnh không dùng được (TASK-190 §7).
enum CheckinPhotoIssue {
  rejected(canRetry: false),
  tooBig(canRetry: false),
  unsupported(canRetry: false),
  unusable(canRetry: false),
  notReceived(canRetry: true),
  uploadFailed(canRetry: true),
  checkTimeout(canRetry: true),
  offline(canRetry: true);

  const CheckinPhotoIssue({required this.canRetry});

  /// `false`: tải lại chính ảnh này vẫn hỏng, chỉ xoá được.
  final bool canRetry;
}

/// Một ảnh của bài check-in. [bytes], [url] không log.
class CheckinPhoto {
  /// Ảnh vừa chọn. [id] chỉ dùng trong app.
  const CheckinPhoto.picked(this.id)
    : bytes = null,
      url = null,
      mediaId = null,
      status = CheckinPhotoStatus.preparing,
      issue = null,
      serverMessage = null;

  /// Ảnh đã có trong bài trên máy chủ: không tải lại.
  const CheckinPhoto.onServer({required String this.mediaId, required this.url})
    : id = mediaId,
      bytes = null,
      status = CheckinPhotoStatus.ready,
      issue = null,
      serverMessage = null;

  const CheckinPhoto._({
    required this.id,
    required this.bytes,
    required this.url,
    required this.mediaId,
    required this.status,
    required this.issue,
    required this.serverMessage,
  });

  final String id;

  /// JPEG đã bỏ vị trí; `null` khi đang chuẩn bị, hoặc ảnh đã có trên máy chủ.
  final Uint8List? bytes;

  /// URL ký của ảnh đã có trên máy chủ.
  final String? url;

  /// Có khi và chỉ khi [status] là `ready`.
  final String? mediaId;
  final CheckinPhotoStatus status;

  /// Có khi và chỉ khi [status] là `failed`.
  final CheckinPhotoIssue? issue;

  /// Câu của máy chủ, thay cho câu theo [issue].
  final String? serverMessage;

  bool get canRetry => issue?.canRetry ?? false;
  bool get isBusy => switch (status) {
    CheckinPhotoStatus.preparing || CheckinPhotoStatus.uploading || CheckinPhotoStatus.checking => true,
    CheckinPhotoStatus.idle || CheckinPhotoStatus.ready || CheckinPhotoStatus.failed => false,
  };

  CheckinPhoto prepared(Uint8List bytes) => _next(CheckinPhotoStatus.idle, bytes: bytes);
  CheckinPhoto uploaded(String mediaId) => _next(CheckinPhotoStatus.ready, mediaId: mediaId);
  CheckinPhoto failed(CheckinPhotoIssue issue, [String? serverMessage]) =>
      _next(CheckinPhotoStatus.failed, issue: issue, serverMessage: serverMessage);

  /// Sang bước [status] không kèm kết quả: `idle`, `uploading`, `checking`.
  CheckinPhoto at(CheckinPhotoStatus status) => _next(status);

  CheckinPhoto _next(
    CheckinPhotoStatus status, {
    Uint8List? bytes,
    String? mediaId,
    CheckinPhotoIssue? issue,
    String? serverMessage,
  }) => CheckinPhoto._(
    id: id,
    bytes: bytes ?? this.bytes,
    url: url,
    mediaId: mediaId,
    status: status,
    issue: issue,
    serverMessage: serverMessage,
  );
}
