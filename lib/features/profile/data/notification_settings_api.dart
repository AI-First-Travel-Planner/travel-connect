import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'dto/notification_settings_dto.dart';

/// Client HTTP typed cho `notification-api.md` v0.1 §2.6. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class NotificationSettingsApi {
  const NotificationSettingsApi(this._client);

  static const path = '/api/app/v1/notification/settings';

  final ApiClient _client;

  Future<Result<NotificationSettingsDto>> fetch() => _client.get(path, parse: _parse);

  /// [changes] chỉ có công tắc cần đổi: `null` hoặc field lạ là `422`.
  Future<Result<NotificationSettingsDto>> update(Map<String, bool> changes) =>
      _client.patch(path, body: changes, parse: _parse);

  static NotificationSettingsDto _parse(Object? data) =>
      NotificationSettingsDto.fromJson(data as Map<String, dynamic>);
}
