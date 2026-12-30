import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../domain/my_profile.dart';
import '../domain/profile_repository.dart';

/// Nguồn hồ sơ; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => throw UnimplementedError('profileRepositoryProvider chưa được override'),
);

/// Hồ sơ của mình trên RD-36. `autoDispose`: rời màn hoặc đăng xuất là bỏ, mở lại đọc từ máy chủ, nên tài khoản sau
/// không thấy hồ sơ của tài khoản trước (TASK-016 §6, AC-09).
final myProfileControllerProvider =
    AsyncNotifierProvider.autoDispose<MyProfileController, MyProfile>(MyProfileController.new);

class MyProfileController extends AsyncNotifier<MyProfile> {
  @override
  Future<MyProfile> build() async {
    return switch (await ref.watch(profileRepositoryProvider).fetchMine()) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Nút Thử lại: đọc lại `GET /community/me/profile`.
  void retry() => ref.invalidateSelf();

  /// Lưu hồ sơ. Thành công thì state là hồ sơ máy chủ trả về và bản đang sửa bị xoá; lỗi thì giữ nguyên cả hai.
  /// Ảnh đang hiện được giữ: lưu hồ sơ không đổi ảnh, còn phản hồi về muộn có thể mang ảnh cũ (TASK-169 §6 mục 2).
  Future<Result<MyProfile>> save(ProfileEdit edit) async {
    final result = await ref.read(profileRepositoryProvider).saveMine(edit);
    if (result case Ok(:final value) when ref.mounted) {
      final shown = _sameAccount(value);
      state = AsyncData(shown == null ? value : value.withAvatar(shown.avatar));
      ref.read(profileDraftProvider.notifier).clear();
    }
    return result;
  }

  /// Đặt ảnh đại diện, [mediaId] `null` là bỏ ảnh. Nằm ở đây chứ không ở `AvatarController`: máy chủ đã nhận thì hồ sơ
  /// phải đổi theo dù Trang cá nhân đã đóng (TASK-169 §6 mục 6). Chỉ thay ảnh, tên và giới thiệu giữ như đang hiện.
  Future<Result<MyProfile>> setAvatar(String? mediaId) async {
    // Giữ hồ sơ tới khi có trả lời, kể cả khi không còn màn nào theo dõi.
    final link = ref.keepAlive();
    try {
      final repository = ref.read(profileRepositoryProvider);
      final result = await (mediaId == null ? repository.removeAvatar() : repository.setAvatar(mediaId));
      if (result case Ok(:final value) when ref.mounted) {
        if (_sameAccount(value) case final shown?) state = AsyncData(shown.withAvatar(value.avatar));
      }
      return result;
    } finally {
      link.close();
    }
  }

  /// Hồ sơ đang hiện nếu cùng tài khoản với [reply].
  MyProfile? _sameAccount(MyProfile reply) {
    final shown = state.value;
    return shown?.accountId == reply.accountId ? shown : null;
  }

  Future<Result<bool>> checkUsername(String username) =>
      ref.read(profileRepositoryProvider).isUsernameAvailable(username);
}

/// Bản đang sửa của tấm Sửa hồ sơ, sống suốt phiên chạy app (không ghi xuống máy). Màn chỉ dùng khi
/// [ProfileDraft.belongsTo] đúng tài khoản đang mở, nên tài khoản khác không thấy bản của tài khoản trước.
final profileDraftProvider = NotifierProvider<ProfileDraftStore, ProfileDraft?>(ProfileDraftStore.new);

class ProfileDraftStore extends Notifier<ProfileDraft?> {
  @override
  ProfileDraft? build() => null;

  void keep(ProfileDraft draft) => state = draft;

  void clear() => state = null;
}
