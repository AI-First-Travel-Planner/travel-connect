import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/shared/community/domain/community_models.dart';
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

/// Ảnh đại diện nhỏ của mình, cùng nguồn với tên. Gắn vào `accountAvatarProvider` (TASK-170).
final profileAvatarProvider = Provider.autoDispose<CommunityPhoto?>((ref) {
  final url = ref.watch(myProfileControllerProvider.select((profile) => profile.value?.avatar?.thumbUrl));
  return url == null ? null : CommunityPhoto.network(url);
});

/// Tên người dùng của mình, cùng nguồn với tên. Gắn vào `accountUsernameProvider` (TASK-224).
final profileUsernameProvider = Provider.autoDispose<String?>((ref) {
  final username = ref.watch(myProfileControllerProvider).value?.username?.trim();
  return username == null || username.isEmpty ? null : username;
});
