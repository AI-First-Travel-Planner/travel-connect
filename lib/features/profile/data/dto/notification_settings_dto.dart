import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_settings_dto.freezed.dart';
part 'notification_settings_dto.g.dart';

/// `NotificationSettings` của `notification-api.md` v0.1 §3.4. Field vắng là `null` để app ẩn công tắc.
@freezed
abstract class NotificationSettingsDto with _$NotificationSettingsDto {
  const factory NotificationSettingsDto({bool? tripChanges, bool? community}) = _NotificationSettingsDto;
  factory NotificationSettingsDto.fromJson(Map<String, dynamic> json) => _$NotificationSettingsDtoFromJson(json);
}
