import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/notifications/domain/notification_models.dart';
import 'package:travel_connect/core/shared/notifications/domain/notification_repository.dart';

/// Thông báo mẫu cho test (TASK-149). Mặc định chưa đọc, đích có thể mở.
AppNotification sampleNotification(
  String id, {
  String type = 'profile.follower.new',
  String title = 'Hà',
  String body = 'đã theo dõi bạn',
  String kind = 'profile',
  bool available = true,
  String? tripId,
  String? postId,
  String? accountId,
  bool unread = true,
  DateTime? createdAt,
}) => AppNotification(
  id: id,
  type: type,
  title: title,
  body: body,
  target: NotificationTarget(
    kind: kind,
    available: available,
    tripId: tripId,
    postId: postId,
    accountId: accountId,
  ),
  readAt: unread ? null : DateTime.utc(2027, 1, 8, 9, 5),
  createdAt: createdAt ?? DateTime.now().toUtc(),
);

/// Hộp thông báo giả: mặc định trả [items] theo `offset`, `limit`; ghi lại mọi lời gọi.
class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository({List<AppNotification>? items, this.total}) : items = items ?? [];

  List<AppNotification> items;

  /// Khác `null` thì thay cho số dòng của [items] ở `pagination.total`.
  int? total;

  Future<Result<NotificationPage>> Function(int offset, int limit)? onFetch;
  Future<Result<({AppNotification notification, int unreadCount})>> Function(String id)? onMarkRead;
  Future<Result<({int markedCount, int unreadCount})>> Function()? onReadAll;

  /// Số chưa đọc mặc định của §2.4 (TASK-150); [onUnreadCount] khác `null` thì thay.
  int unreadCount = 0;
  Future<Result<int>> Function()? onUnreadCount;

  final fetchOffsets = <int>[];
  final markReadIds = <String>[];
  var readAllCalls = 0;
  var unreadCountCalls = 0;

  @override
  Future<Result<NotificationPage>> fetchPage({int limit = 20, int offset = 0}) async {
    fetchOffsets.add(offset);
    final handler = onFetch;
    if (handler != null) return handler(offset, limit);
    return Ok(NotificationPage(items: items.skip(offset).take(limit).toList(), total: total ?? items.length));
  }

  @override
  Future<Result<({AppNotification notification, int unreadCount})>> markRead(String id) async {
    markReadIds.add(id);
    final handler = onMarkRead;
    if (handler != null) return handler(id);
    final index = items.indexWhere((n) => n.id == id);
    if (index < 0) {
      return const Err(ApiFailure(code: 'NOTIFICATION_NOT_FOUND', messageVi: 'Thông báo này không còn.'));
    }
    final read = items[index].read(DateTime.utc(2027, 1, 8, 9, 5));
    items = [...items]..[index] = read;
    return Ok((notification: read, unreadCount: items.where((n) => n.isUnread).length));
  }

  @override
  Future<Result<({int markedCount, int unreadCount})>> readAll() async {
    readAllCalls++;
    final handler = onReadAll;
    if (handler != null) return handler();
    final marked = items.where((n) => n.isUnread).length;
    items = [for (final n in items) n.isUnread ? n.read(DateTime.utc(2027, 1, 8, 9, 5)) : n];
    return Ok((markedCount: marked, unreadCount: 0));
  }

  @override
  Future<Result<int>> fetchUnreadCount() async {
    unreadCountCalls++;
    final handler = onUnreadCount;
    if (handler != null) return handler();
    return Ok(unreadCount);
  }
}
