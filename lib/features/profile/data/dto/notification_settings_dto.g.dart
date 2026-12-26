// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationSettingsDto _$NotificationSettingsDtoFromJson(
  Map<String, dynamic> json,
) => _NotificationSettingsDto(
  tripChanges: json['tripChanges'] as bool?,
  community: json['community'] as bool?,
);

Map<String, dynamic> _$NotificationSettingsDtoToJson(
  _NotificationSettingsDto instance,
) => <String, dynamic>{
  'tripChanges': instance.tripChanges,
  'community': instance.community,
};
