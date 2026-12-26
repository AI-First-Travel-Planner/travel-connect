import '../../../core/result/result.dart';
import 'notification_settings.dart';

/// Loại thông báo đẩy của tài khoản đang đăng nhập (`notification-api.md` v0.1 §2.6).
abstract interface class NotificationSettingsRepository {
  /// `GET /notification/settings`.
  Future<Result<NotificationSettings>> fetch();

  /// `PATCH /notification/settings`, chỉ gửi [kind]. Trả về đủ các công tắc theo máy chủ.
  Future<Result<NotificationSettings>> update(NotificationKind kind, {required bool on});
}
