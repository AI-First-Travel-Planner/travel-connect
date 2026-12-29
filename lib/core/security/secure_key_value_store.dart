import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Kho bảo mật của hệ điều hành (rule 02). Vùng này đã loại khỏi sao lưu (`data_extraction_rules.xml`).
abstract interface class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

/// Seam duy nhất import `flutter_secure_storage` (rule 03 luật 4). Dữ liệu mã hoá bằng khoá trong Android Keystore.
class DeviceSecureKeyValueStore implements SecureKeyValueStore {
  const DeviceSecureKeyValueStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);
}

/// Chưa gắn kho (test): đọc ra trống, ghi báo lỗi để nơi gọi không dùng giá trị chưa được lưu.
class UnavailableSecureKeyValueStore implements SecureKeyValueStore {
  const UnavailableSecureKeyValueStore();

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async => throw StateError('chưa gắn kho bảo mật');
}
