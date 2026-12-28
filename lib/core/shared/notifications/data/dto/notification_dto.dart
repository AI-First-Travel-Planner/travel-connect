import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_dto.freezed.dart';
part 'notification_dto.g.dart';

/// `NotificationTarget` của `notification-api.md` v0.1 §3.2. Mọi response có đủ field, field không dùng là `null`.
@freezed
abstract class NotificationTargetDto with _$NotificationTargetDto {
  const factory NotificationTargetDto({
    required String kind,
    required bool available,
    String? tripId,
    String? jobId,
    String? postId,
    String? commentId,
    String? accountId,
  }) = _NotificationTargetDto;
  factory NotificationTargetDto.fromJson(Map<String, dynamic> json) => _$NotificationTargetDtoFromJson(json);
}

/// `Notification` của §3.1. Không đọc `actor`: `title` đã có tên người. Field lạ bỏ qua (rule 04).
@freezed
abstract class NotificationDto with _$NotificationDto {
  const factory NotificationDto({
    required String id,
    required String type,
    required String title,
    required String body,
    required int groupedCount,
    required NotificationTargetDto target,
    DateTime? readAt,
    required DateTime createdAt,
  }) = _NotificationDto;
  factory NotificationDto.fromJson(Map<String, dynamic> json) => _$NotificationDtoFromJson(json);
}
