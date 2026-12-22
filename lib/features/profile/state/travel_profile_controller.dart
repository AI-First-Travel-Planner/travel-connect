import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../domain/travel_preferences.dart';
import '../domain/travel_profile_repository.dart';

/// Nguồn hồ sơ du lịch; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final travelProfileRepositoryProvider = Provider<TravelProfileRepository>(
  (ref) => throw UnimplementedError('travelProfileRepositoryProvider chưa được override'),
);

/// Hồ sơ du lịch trên RD-73. `autoDispose`: rời màn hoặc đăng xuất là bỏ, mở lại đọc từ máy chủ (TASK-014 §6).
final travelProfileControllerProvider =
    AsyncNotifierProvider.autoDispose<TravelProfileController, TravelPreferences>(TravelProfileController.new);

class TravelProfileController extends AsyncNotifier<TravelPreferences> {
  @override
  Future<TravelPreferences> build() async {
    return switch (await ref.watch(travelProfileRepositoryProvider).fetch()) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Nút Thử lại: đọc lại `GET /account/me/travel-profile`.
  void retry() => ref.invalidateSelf();

  /// Lưu hồ sơ. Thành công thì state là hồ sơ máy chủ trả về; lỗi thì state giữ nguyên.
  Future<Result<TravelPreferences>> save(TravelPreferences preferences) async {
    final result = await ref.read(travelProfileRepositoryProvider).save(preferences);
    if (result case Ok(:final value) when ref.mounted) state = AsyncData(value);
    return result;
  }
}
