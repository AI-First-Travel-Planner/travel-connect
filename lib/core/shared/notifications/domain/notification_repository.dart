import '../../../result/result.dart';
import 'notification_models.dart';

/// Hộp thông báo của tài khoản (`notification-api.md` v0.1 §2.1–2.3). Nguồn chân lý ở máy chủ.
abstract interface class NotificationRepository {
  Future<Result<NotificationPage>> fetchPage({int limit = 20, int offset = 0});

  /// Đọc một thông báo; trả bản mới của dòng và số chưa đọc còn lại (TASK-150 dùng số này).
  Future<Result<({AppNotification notification, int unreadCount})>> markRead(String id);

  /// Đọc hết thông báo tạo tới lúc gọi (§2.3).
  Future<Result<({int markedCount, int unreadCount})>> readAll();

  /// Số chưa đọc của tài khoản (§2.4), không tính thông báo đang ẩn vì chặn (§1.3).
  Future<Result<int>> fetchUnreadCount();
}
