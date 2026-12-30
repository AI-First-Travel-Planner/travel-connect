import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../community/data/dto/community_dto.dart';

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

/// Người gây ra thông báo (§3.1 `actor`). Chỉ đọc ảnh: `title` đã có tên người, và thiếu field khác không được làm hỏng
/// cả hộp thông báo (TASK-171 §6 mục 3).
@freezed
abstract class NotificationActorDto with _$NotificationActorDto {
  const factory NotificationActorDto({MediaRefDto? avatar}) = _NotificationActorDto;
  factory NotificationActorDto.fromJson(Map<String, dynamic> json) => _$NotificationActorDtoFromJson(json);
}

/// Ảnh chỉ để trang trí: `actor` sai kiểu thì coi như không có, không để mất cả hộp thông báo.
NotificationActorDto? _actorOrNull(Object? json) {
  if (json is! Map<String, dynamic>) return null;
  try {
    return NotificationActorDto.fromJson(json);
  } catch (_) {
    return null;
  }
}

/// `Notification` của `notification-api.md` v0.1.1 §3.1. `actor` `null` là do hệ thống. Field lạ bỏ qua (rule 04).
@freezed
abstract class NotificationDto with _$NotificationDto {
  const factory NotificationDto({
    required String id,
    required String type,
    required String title,
    required String body,
    @JsonKey(fromJson: _actorOrNull) NotificationActorDto? actor,
    required int groupedCount,
    required NotificationTargetDto target,
    DateTime? readAt,
    required DateTime createdAt,
  }) = _NotificationDto;
  factory NotificationDto.fromJson(Map<String, dynamic> json) => _$NotificationDtoFromJson(json);
}
