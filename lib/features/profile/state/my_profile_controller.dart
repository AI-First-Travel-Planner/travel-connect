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
  Future<Result<MyProfile>> save(ProfileEdit edit) async {
    final result = await ref.read(profileRepositoryProvider).saveMine(edit);
    if (result case Ok(:final value) when ref.mounted) {
      state = AsyncData(value);
      ref.read(profileDraftProvider.notifier).clear();
    }
    return result;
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
