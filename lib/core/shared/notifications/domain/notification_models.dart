/// Đích của một thông báo (`notification-api.md` v0.1 §3.2). `kind` giữ chuỗi gốc: loại lạ thì app không mở đích.
class NotificationTarget {
  const NotificationTarget({
    required this.kind,
    required this.available,
    this.tripId,
    this.jobId,
    this.postId,
    this.commentId,
    this.accountId,
  });

  final String kind;

  /// `false`: đích không còn hoặc không còn quyền xem; dòng vẫn hiện, chạm thì báo "Nội dung này không còn".
  final bool available;
  final String? tripId;
  final String? jobId;
  final String? postId;
  final String? commentId;
  final String? accountId;
}

/// Một thông báo trong hộp (§3.1). `title`, `body` có tên người nên không ghi log (NFR-02).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.groupedCount = 1,
    this.actorPhotoUrl,
    required this.target,
    this.readAt,
    required this.createdAt,
  });

  final String id;

  /// Giữ chuỗi gốc, không đổi thành enum đóng: loại lạ vẫn hiện `title`, `body`.
  final String type;
  final String title;
  final String body;
  final int groupedCount;

  /// Ảnh nhỏ của người gây ra; `null` khi do hệ thống hoặc người đó chưa có ảnh. URL ký, không lưu, không log.
  final String? actorPhotoUrl;
  final NotificationTarget target;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isUnread => readAt == null;

  /// Bản đã đọc lúc [at]; đã đọc từ trước thì giữ `readAt` cũ như máy chủ (§2.2).
  AppNotification read(DateTime at) => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    groupedCount: groupedCount,
    actorPhotoUrl: actorPhotoUrl,
    target: target,
    readAt: readAt ?? at,
    createdAt: createdAt,
  );
}

/// Một trang của hộp thông báo; [total] là `pagination.total` của máy chủ.
class NotificationPage {
  const NotificationPage({required this.items, required this.total});

  final List<AppNotification> items;
  final int total;
}
