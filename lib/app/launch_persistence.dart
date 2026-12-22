import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'launch_store.dart';

/// Đọc và ghi trạng thái khởi động bằng `shared_preferences` (Android lưu ở kho riêng của app).
///
/// Chỉ lưu cờ không nhạy cảm (rule 02): đã xem hướng dẫn, đã đăng nhập, tuỳ chọn Cài đặt.
/// Email là dữ liệu cá nhân (rule 04) nên không ghi; lấy lại từ `GET /account/me` khi mở app.
class LaunchPersistence {
  LaunchPersistence._(this._prefs, [this._memory]);

  final SharedPreferences? _prefs;
  final LaunchStore? _memory;

  static const _key = 'launch.v1';

  /// Bản lưu tạm trong bộ nhớ, dùng cho test và preview.
  static Future<LaunchPersistence> memory() async => LaunchPersistence._(null, LaunchStore());

  /// Nếu không mở được kho thì không lưu gì (app vẫn chạy, chỉ phải xem lại hướng dẫn).
  static Future<LaunchPersistence> open() async {
    try {
      return LaunchPersistence._(await SharedPreferences.getInstance());
    } catch (_) {
      return LaunchPersistence._(null);
    }
  }

  Future<LaunchStore> load() async {
    try {
      final memory = _memory;
      if (memory != null) return memory.copy();
      final raw = _prefs?.getString(_key);
      if (raw == null) return LaunchStore();
      final data = jsonDecode(raw);
      if (data is Map) {
        // Bỏ email dù bản cũ lỡ có: email không đi qua kho preferences.
        return LaunchStore.fromJson(data.cast<String, Object?>()..remove('email'));
      }
    } catch (_) {}
    return LaunchStore();
  }

  Future<void> save(LaunchStore store) async {
    try {
      final memory = _memory;
      if (memory != null) {
        memory.copyFrom(store);
        return;
      }
      await _prefs?.setString(_key, jsonEncode(store.toJson()..remove('email')));
    } catch (_) {}
  }
}
