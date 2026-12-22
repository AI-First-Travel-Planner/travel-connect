import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'my_profile_controller.dart';

/// Tên hiển thị lấy từ hồ sơ đọc ở máy chủ, cùng nguồn với tab Tài khoản và Cài đặt.
///
/// Gắn vào `accountDisplayNameProvider` của `core` ở `core/di/data_overrides.dart`, để màn ngoài
/// feature `profile` (Trang chủ, BUG-012) đọc tên mà không import feature này.
/// `null` khi đang tải, lỗi, chưa đặt tên hoặc tên chỉ có dấu cách.
final profileDisplayNameProvider = Provider.autoDispose<String?>((ref) {
  final name = ref.watch(myProfileControllerProvider).value?.displayName?.trim();
  return name == null || name.isEmpty ? null : name;
});
