import '../../../core/result/result.dart';
import 'travel_preferences.dart';

/// Hồ sơ du lịch của tài khoản đang đăng nhập (RD-73, account-api v1.2 §2.7, §2.8).
abstract interface class TravelProfileRepository {
  Future<Result<TravelPreferences>> fetch();

  /// Thay toàn bộ hồ sơ; trả hồ sơ máy chủ đã lưu.
  Future<Result<TravelPreferences>> save(TravelPreferences preferences);
}
