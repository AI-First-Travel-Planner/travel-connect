import 'dart:convert';
import 'dart:io';

import 'launch_store.dart';

/// Đọc và ghi trạng thái khởi động vào tệp trong thư mục dữ liệu của app.
class LaunchPersistence {
  LaunchPersistence._(this._file, [this._memory]);

  final File? _file;
  final LaunchStore? _memory;

  /// Bản lưu tạm trong bộ nhớ, dùng cho test và preview.
  static Future<LaunchPersistence> memory() async => LaunchPersistence._(null, LaunchStore());

  static Future<LaunchPersistence> open() async {
    try {
      final base = Platform.environment['APPDATA'] ?? Platform.environment['HOME'];
      if (base == null) return LaunchPersistence._(null);
      final dir = Directory('$base${Platform.pathSeparator}TravelConnect');
      await dir.create(recursive: true);
      return LaunchPersistence._(File('${dir.path}${Platform.pathSeparator}launch.json'));
    } catch (_) {
      return LaunchPersistence._(null);
    }
  }

  Future<LaunchStore> load() async {
    try {
      final memory = _memory;
      if (memory != null) return LaunchStore(onboarded: memory.onboarded, signedIn: memory.signedIn, expired: memory.expired);
      final file = _file;
      if (file == null || !await file.exists()) return LaunchStore();
      final data = jsonDecode(await file.readAsString());
      if (data is Map<String, Object?>) return LaunchStore.fromJson(data);
      if (data is Map) return LaunchStore.fromJson(data.cast<String, Object?>());
    } catch (_) {}
    return LaunchStore();
  }

  Future<void> save(LaunchStore store) async {
    try {
      final memory = _memory;
      if (memory != null) {
        memory.onboarded = store.onboarded;
        memory.signedIn = store.signedIn;
        memory.expired = store.expired;
        return;
      }
      await _file?.writeAsString(jsonEncode(store.toJson()));
    } catch (_) {}
  }
}
