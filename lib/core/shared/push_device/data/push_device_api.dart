import '../../../network/api_client.dart';
import '../../../result/result.dart';

/// Đường dẫn đăng ký máy của notification-api, gom một chỗ.
abstract final class PushDevicePaths {
  static String device(String deviceId) => '/api/app/v1/notification/devices/${Uri.encodeComponent(deviceId)}';
}

/// Client HTTP typed cho `notification-api.md` v0.1 §2.5 (TASK-153). Chỉ tầng `data` gọi lớp này (rule 03 luật 2).
/// `PUT` và `DELETE` tự idempotent nên không gửi `Idempotency-Key`. App không đọc `data` của phản hồi.
class PushDeviceApi {
  const PushDeviceApi(this._client);

  final ApiClient _client;

  Future<Result<void>> put(
    String deviceId, {
    required String fcmToken,
    required String permission,
    required String appVersion,
  }) => _client.put<void>(
    PushDevicePaths.device(deviceId),
    body: {'fcmToken': fcmToken, 'permission': permission, 'platform': 'android', 'appVersion': appVersion},
    parse: (_) {},
  );

  Future<Result<void>> delete(String deviceId) => _client.delete<void>(PushDevicePaths.device(deviceId), parse: (_) {});
}
