import 'dart:typed_data';

import 'photo_look.dart';

/// Số ảnh tối đa của một bài check-in (AC-KP-62.1).
const maxCheckinPhotos = 6;

enum CheckinPhotoStatus {
  /// Đang bỏ vị trí và thu nhỏ trên máy, chưa có [CheckinPhoto.bytes].
  preparing,

  /// Sẵn sàng tải, chờ người dùng bấm Tiếp. Ảnh có khung in tên nơi thì chờ cả lúc bài có nơi.
  idle,

  /// Đang dựng bản có bộ lọc và khung, hoặc chờ tới lượt.
  rendering,

  /// Đang tải lên, hoặc chờ tới lượt.
  uploading,

  /// Đã lên kho, chờ kiểm nội dung.
  checking,

  /// Dùng được, có [CheckinPhoto.mediaId].
  ready,
  failed,
}

/// Vì sao ảnh không dùng được (TASK-190 §7, TASK-194 §7).
enum CheckinPhotoIssue {
  rejected(canRetry: false),
  tooBig(canRetry: false),
  unsupported(canRetry: false),
  unusable(canRetry: false),
  notReceived(canRetry: true),
  uploadFailed(canRetry: true),
  checkTimeout(canRetry: true),

  /// Không áp được bộ lọc hoặc khung.
  lookFailed(canRetry: true),
  offline(canRetry: true);

  const CheckinPhotoIssue({required this.canRetry});

  /// `false`: tải lại chính ảnh này vẫn hỏng, chỉ xoá hoặc đổi bộ lọc, khung được.
  final bool canRetry;
}

/// Một ảnh của bài check-in. [bytes], [rendered], [url], [caption] không log.
class CheckinPhoto {
  /// Ảnh vừa chọn. [id] chỉ dùng trong app.
  const CheckinPhoto.picked(this.id, {this.caption = _noCaption})
    : bytes = null,
      look = originalLook,
      rendered = null,
      url = null,
      mediaId = null,
      status = CheckinPhotoStatus.preparing,
      issue = null,
      serverMessage = null;

  /// Ảnh đã có trong bài trên máy chủ: không tải lại.
  const CheckinPhoto.onServer({required String this.mediaId, required this.url})
    : id = mediaId,
      bytes = null,
      look = originalLook,
      caption = _noCaption,
      rendered = null,
      status = CheckinPhotoStatus.ready,
      issue = null,
      serverMessage = null;

  const CheckinPhoto._({
    required this.id,
    required this.bytes,
    required this.look,
    required this.caption,
    required this.rendered,
    required this.url,
    required this.mediaId,
    required this.status,
    required this.issue,
    required this.serverMessage,
  });

  static const PhotoCaption _noCaption = (place: null, day: null);

  final String id;

  /// JPEG đã bỏ vị trí; `null` khi đang chuẩn bị, hoặc ảnh đã có trên máy chủ.
  final Uint8List? bytes;

  /// Bộ lọc và khung người dùng chọn.
  final PhotoLook look;

  /// Tên nơi và ngày của bài, để in lên khung.
  final PhotoCaption caption;

  /// JPEG đã dựng theo [look], [caption]; `null` khi chưa dựng hoặc không cần dựng.
  final Uint8List? rendered;

  /// URL ký của ảnh đã có trên máy chủ.
  final String? url;

  /// Có khi và chỉ khi [status] là `ready`.
  final String? mediaId;
  final CheckinPhotoStatus status;

  /// Có khi và chỉ khi [status] là `failed`.
  final CheckinPhotoIssue? issue;

  /// Câu của máy chủ, thay cho câu theo [issue].
  final String? serverMessage;

  /// Ảnh gửi lên máy chủ; chỉ dùng khi [needsRender] là `false`.
  Uint8List get upload => rendered ?? bytes!;

  bool get needsRender => look != originalLook && rendered == null;

  /// Khung in tên nơi mà bài chưa có nơi: chưa dựng và tải được (TASK-194 §6.3).
  bool get awaitsPlace => look.frame.showsCaption && caption.place == null;

  bool get canRetry => issue?.canRetry ?? false;
  bool get isBusy => switch (status) {
    CheckinPhotoStatus.preparing ||
    CheckinPhotoStatus.rendering ||
    CheckinPhotoStatus.uploading ||
    CheckinPhotoStatus.checking => true,
    CheckinPhotoStatus.idle || CheckinPhotoStatus.ready || CheckinPhotoStatus.failed => false,
  };

  CheckinPhoto prepared(Uint8List bytes) => _next(CheckinPhotoStatus.idle, bytes: bytes);
  CheckinPhoto uploaded(String mediaId) => _next(CheckinPhotoStatus.ready, mediaId: mediaId);
  CheckinPhoto failed(CheckinPhotoIssue issue, [String? serverMessage]) =>
      _next(CheckinPhotoStatus.failed, issue: issue, serverMessage: serverMessage);

  /// Dựng xong, chờ tới lượt tải.
  CheckinPhoto drawn(Uint8List rendered) => _next(CheckinPhotoStatus.uploading, rendered: () => rendered);

  /// Đổi bộ lọc, khung: bản đã dựng, đã tải trước đó không dùng nữa.
  CheckinPhoto withLook(PhotoLook look) => _next(CheckinPhotoStatus.idle, look: look, rendered: () => null);

  /// Bài đổi nơi hoặc ngày. Ảnh không in chữ thì giữ nguyên bản đã tải.
  CheckinPhoto withCaption(PhotoCaption caption) => look.frame.showsCaption
      ? _next(CheckinPhotoStatus.idle, caption: caption, rendered: () => null)
      : _next(status, caption: caption, mediaId: mediaId, issue: issue, serverMessage: serverMessage);

  /// Sang bước [status] không kèm kết quả: `idle`, `rendering`, `uploading`, `checking`.
  CheckinPhoto at(CheckinPhotoStatus status) => _next(status);

  CheckinPhoto _next(
    CheckinPhotoStatus status, {
    Uint8List? bytes,
    PhotoLook? look,
    PhotoCaption? caption,
    Uint8List? Function()? rendered,
    String? mediaId,
    CheckinPhotoIssue? issue,
    String? serverMessage,
  }) => CheckinPhoto._(
    id: id,
    bytes: bytes ?? this.bytes,
    look: look ?? this.look,
    caption: caption ?? this.caption,
    rendered: rendered == null ? this.rendered : rendered(),
    url: url,
    mediaId: mediaId,
    status: status,
    issue: issue,
    serverMessage: serverMessage,
  );
}
