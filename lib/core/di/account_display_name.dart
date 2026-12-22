import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/state/my_profile_controller.dart';

/// Tên hiển thị của người đang đăng nhập, cho màn ngoài feature `profile` cần chào hoặc nêu tên (Trang chủ, BUG-012).
///
/// Cùng nguồn với tab Tài khoản và Cài đặt: hồ sơ đọc từ máy chủ, nên đổi tên ở Sửa hồ sơ thì nơi chào đổi theo.
/// `null` khi đang tải, lỗi, chưa đặt tên hoặc tên chỉ có dấu cách; nơi dùng tự chọn câu thay thế, không hiện chuỗi trống.
final accountDisplayNameProvider = Provider.autoDispose<String?>((ref) {
  final name = ref.watch(myProfileControllerProvider).value?.displayName?.trim();
  return name == null || name.isEmpty ? null : name;
});
