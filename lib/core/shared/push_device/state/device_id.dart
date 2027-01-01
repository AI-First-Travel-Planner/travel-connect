import '../../../network/uuid_v7.dart';
import '../../../security/secure_key_value_store.dart';

const deviceIdKey = 'push.deviceId';

/// UUID của lần cài đặt này, tạo một lần rồi giữ ở kho bảo mật. Dùng cho thông báo đẩy (TASK-153) và kết nối tức thì
/// (TASK-199). Ném lỗi khi kho bảo mật không dùng được.
Future<String> readOrCreateDeviceId(SecureKeyValueStore store) async {
  final stored = await store.read(deviceIdKey);
  if (stored != null && stored.isNotEmpty) return stored;
  final id = generateUuidV7();
  await store.write(deviceIdKey, id);
  return id;
}
