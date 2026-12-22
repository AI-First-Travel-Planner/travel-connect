import 'package:shared_preferences/shared_preferences.dart';

/// Kho cờ không nhạy cảm của app (rule 02): file seam duy nhất import `shared_preferences` (rule 03 luật 4).
///
/// Không ghi email, token hay mật khẩu vào đây (rule 04): token ở kho bảo mật của hệ điều hành.
class FlagStore {
  FlagStore._(this._prefs);

  final SharedPreferences _prefs;

  /// `null` khi không mở được kho; nơi dùng chạy tiếp mà không lưu.
  static Future<FlagStore?> open() async {
    try {
      return FlagStore._(await SharedPreferences.getInstance());
    } catch (_) {
      return null;
    }
  }

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) => _prefs.setString(key, value);
}
