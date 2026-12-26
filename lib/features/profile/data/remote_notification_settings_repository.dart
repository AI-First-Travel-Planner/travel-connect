import '../../../core/result/result.dart';
import '../domain/notification_settings.dart';
import '../domain/notification_settings_repository.dart';
import 'dto/notification_settings_dto.dart';
import 'notification_settings_api.dart';

/// Loại thông báo qua `travel-backend` (notification-api v0.1, TASK-102).
class RemoteNotificationSettingsRepository implements NotificationSettingsRepository {
  RemoteNotificationSettingsRepository({required this._api});

  final NotificationSettingsApi _api;

  @override
  Future<Result<NotificationSettings>> fetch() async => _settings(await _api.fetch());

  @override
  Future<Result<NotificationSettings>> update(NotificationKind kind, {required bool on}) async =>
      _settings(await _api.update({_field(kind): on}));

  static String _field(NotificationKind kind) => switch (kind) {
        NotificationKind.tripChanges => 'tripChanges',
        NotificationKind.community => 'community',
      };

  static Result<NotificationSettings> _settings(Result<NotificationSettingsDto> result) => switch (result) {
        Ok(:final value) => Ok(NotificationSettings(tripChanges: value.tripChanges, community: value.community)),
        Err(:final failure) => Err(failure),
      };
}
