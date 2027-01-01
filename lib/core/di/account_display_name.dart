import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/community/domain/community_models.dart';

/// Tên hiển thị của người đang đăng nhập, cho màn ngoài feature `profile` cần chào hoặc nêu tên (Trang chủ, BUG-012).
///
/// `core` chỉ khai báo điểm nối, không import feature: `core/di/data_overrides.dart` gắn nguồn thật
/// (hồ sơ đọc từ máy chủ, cùng nguồn với tab Tài khoản). Chưa gắn thì `null`.
/// `null` khi đang tải, lỗi, chưa đặt tên hoặc tên chỉ có dấu cách; nơi dùng tự chọn câu thay thế, không hiện chuỗi trống.
final accountDisplayNameProvider = Provider.autoDispose<String?>((ref) => null);

/// Ảnh đại diện nhỏ của người đang đăng nhập, nối như [accountDisplayNameProvider] (TASK-170).
/// `null` khi chưa có ảnh, đang tải hoặc lỗi; nơi dùng giữ hình mặc định của mình.
final accountAvatarProvider = Provider.autoDispose<CommunityPhoto?>((ref) => null);

/// Tên người dùng (không kèm "@") của người đang đăng nhập, nối như [accountDisplayNameProvider] (TASK-224).
/// `null` khi chưa đặt, chỉ có dấu cách, đang tải hoặc lỗi.
final accountUsernameProvider = Provider.autoDispose<String?>((ref) => null);
