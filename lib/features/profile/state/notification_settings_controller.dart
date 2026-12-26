import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../domain/notification_settings.dart';
import '../domain/notification_settings_repository.dart';

/// Nguồn loại thông báo; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final notificationSettingsRepositoryProvider = Provider<NotificationSettingsRepository>(
  (ref) => throw UnimplementedError('notificationSettingsRepositoryProvider chưa được override'),
);

@immutable
class NotificationSettingsState {
  const NotificationSettingsState(this.settings, {this.saving = false});

  final NotificationSettings settings;

  /// Đang gửi một công tắc: [settings] đã có lựa chọn mới, mọi công tắc khoá.
  final bool saving;
}

/// Loại thông báo, dùng chung cho RD-39e và nhãn ở RD-47. `autoDispose`: đóng cả hai màn là bỏ, mở lại đọc từ máy chủ.
final notificationSettingsControllerProvider =
    AsyncNotifierProvider.autoDispose<NotificationSettingsController, NotificationSettingsState>(
  NotificationSettingsController.new,
);

class NotificationSettingsController extends AsyncNotifier<NotificationSettingsState> {
  @override
  Future<NotificationSettingsState> build() async {
    // Hết phiên thì đọc lại, kể cả khi một lần lưu của người trước còn giữ provider này.
    ref.watch(communitySessionProvider);
    return switch (_checked(await ref.watch(notificationSettingsRepositoryProvider).fetch())) {
      Ok(:final value) => NotificationSettingsState(value),
      Err(:final failure) => throw failure,
    };
  }

  /// Nút Thử lại của cả màn; `asReload` để màn hiện lại đang tải.
  void retry() => ref.invalidateSelf(asReload: true);

  /// Đổi một công tắc: hiện ngay, lỗi thì về như cũ và trả lỗi. Đang lưu thì bỏ qua lần gọi này.
  Future<Failure?> setKind(NotificationKind kind, {required bool on}) async {
    final now = state.value;
    if (now == null || now.saving) return null;
    // `ref` của lần dựng này: đã đọc lại cho phiên khác thì bỏ kết quả cũ.
    final ref = this.ref;
    // Giữ tới khi lưu xong, để rời màn rồi mở lại không đọc phải giá trị trước khi lưu.
    final link = ref.keepAlive();
    state = AsyncData(NotificationSettingsState(now.settings.withKind(kind, on: on), saving: true));
    final result = _checked(await ref.read(notificationSettingsRepositoryProvider).update(kind, on: on));
    if (ref.mounted) {
      state = AsyncData(NotificationSettingsState(result is Ok<NotificationSettings> ? result.value : now.settings));
      link.close();
    }
    return result is Err<NotificationSettings> ? result.failure : null;
  }

  /// Phản hồi không có công tắc nào app biết là lỗi máy chủ (phiếu §4).
  static Result<NotificationSettings> _checked(Result<NotificationSettings> result) =>
      result is Ok<NotificationSettings> && result.value.isEmpty ? const Err(ServerFailure()) : result;
}
