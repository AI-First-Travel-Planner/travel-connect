// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationTargetDto _$NotificationTargetDtoFromJson(
  Map<String, dynamic> json,
) => _NotificationTargetDto(
  kind: json['kind'] as String,
  available: json['available'] as bool,
  tripId: json['tripId'] as String?,
  jobId: json['jobId'] as String?,
  postId: json['postId'] as String?,
  commentId: json['commentId'] as String?,
  accountId: json['accountId'] as String?,
);

Map<String, dynamic> _$NotificationTargetDtoToJson(
  _NotificationTargetDto instance,
) => <String, dynamic>{
  'kind': instance.kind,
  'available': instance.available,
  'tripId': instance.tripId,
  'jobId': instance.jobId,
  'postId': instance.postId,
  'commentId': instance.commentId,
  'accountId': instance.accountId,
};

_NotificationActorDto _$NotificationActorDtoFromJson(
  Map<String, dynamic> json,
) => _NotificationActorDto(
  avatar: json['avatar'] == null
      ? null
      : MediaRefDto.fromJson(json['avatar'] as Map<String, dynamic>),
);

Map<String, dynamic> _$NotificationActorDtoToJson(
  _NotificationActorDto instance,
) => <String, dynamic>{'avatar': instance.avatar};

_NotificationDto _$NotificationDtoFromJson(Map<String, dynamic> json) =>
    _NotificationDto(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      actor: json['actor'] == null
          ? null
          : NotificationActorDto.fromJson(
              json['actor'] as Map<String, dynamic>,
            ),
      groupedCount: (json['groupedCount'] as num).toInt(),
      target: NotificationTargetDto.fromJson(
        json['target'] as Map<String, dynamic>,
      ),
      readAt: json['readAt'] == null
          ? null
          : DateTime.parse(json['readAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$NotificationDtoToJson(_NotificationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'title': instance.title,
      'body': instance.body,
      'actor': instance.actor,
      'groupedCount': instance.groupedCount,
      'target': instance.target,
      'readAt': instance.readAt?.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
    };
