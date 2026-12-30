import '../../../result/result.dart';
import '../../community/data/community_mapper.dart';
import '../domain/notification_models.dart';
import '../domain/notification_repository.dart';
import 'dto/notification_dto.dart';
import 'notification_api.dart';

/// Hộp thông báo qua `travel-backend` (notification-api v0.1, TASK-149).
class RemoteNotificationRepository implements NotificationRepository {
  RemoteNotificationRepository({required this._api});

  final NotificationApi _api;

  @override
  Future<Result<NotificationPage>> fetchPage({int limit = 20, int offset = 0}) async => switch (await _api.list(
    limit: limit,
    offset: offset,
  )) {
    Ok(:final value) => Ok(NotificationPage(items: [for (final n in value.items) _toDomain(n)], total: value.total)),
    Err(:final failure) => Err(failure),
  };

  @override
  Future<Result<({AppNotification notification, int unreadCount})>> markRead(String id) async =>
      switch (await _api.read(id)) {
        Ok(:final value) => Ok((notification: _toDomain(value.notification), unreadCount: value.unreadCount)),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<({int markedCount, int unreadCount})>> readAll() => _api.readAll();

  @override
  Future<Result<int>> fetchUnreadCount() => _api.unreadCount();

  static AppNotification _toDomain(NotificationDto dto) => AppNotification(
    id: dto.id,
    type: dto.type,
    title: dto.title,
    body: dto.body,
    groupedCount: dto.groupedCount,
    actorPhotoUrl: toPhoto(dto.actor?.avatar)?.url,
    target: NotificationTarget(
      kind: dto.target.kind,
      available: dto.target.available,
      tripId: dto.target.tripId,
      jobId: dto.target.jobId,
      postId: dto.target.postId,
      commentId: dto.target.commentId,
      accountId: dto.target.accountId,
    ),
    readAt: dto.readAt,
    createdAt: dto.createdAt,
  );
}
