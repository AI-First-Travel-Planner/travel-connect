import '../../../result/result.dart';
import '../domain/push_device.dart';
import 'push_device_api.dart';

/// Đăng ký máy nhận đẩy qua `travel-backend` (TASK-153).
class RemotePushDeviceRepository implements PushDeviceRepository {
  RemotePushDeviceRepository({required this._api});

  final PushDeviceApi _api;

  @override
  Future<Result<void>> register(
    String deviceId, {
    required String fcmToken,
    required PushPermission permission,
    required String appVersion,
  }) =>
      // Tên enum trùng giá trị của contract §3.5.
      _api.put(deviceId, fcmToken: fcmToken, permission: permission.name, appVersion: appVersion);

  @override
  Future<Result<void>> unregister(String deviceId) => _api.delete(deviceId);
}
