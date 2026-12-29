import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/result.dart';
import '../domain/notification_repository.dart';
import 'notification_inbox_controller.dart';

/// Số thông báo chưa đọc trên máy chủ cho chuông Trang chủ (TASK-150 FR-T150-2). Sống theo phiên: `lib/app/app.dart`
/// dọn khi đổi phiên. `null` là chưa biết (đang tải, lỗi, chưa gắn repository); chuông tính phần này là 0.
/// Lỗi không hiện ở chuông nên không để Riverpod tự thử lại.
final unreadCountControllerProvider = AsyncNotifierProvider<UnreadCountController, int?>(
  UnreadCountController.new,
  retry: (_, _) => null,
);

class UnreadCountController extends AsyncNotifier<int?> {
  /// Tăng ở mỗi `build()` và mỗi [set]: lượt hỏi về sau đó thì số đã cũ, bỏ (§6.5).
  int _generation = 0;

  /// Lượt hỏi máy chủ đang chạy, của `build()` hoặc [refresh]: còn lượt chạy thì [refresh] bỏ qua, không gọi chồng.
  /// Riverpod giữ instance qua các lần dựng lại nên `build()` thay bằng lượt của mình.
  Object? _inFlight;

  @override
  Future<int?> build() async {
    final generation = ++_generation;
    final token = Object();
    _inFlight = token;
    try {
      final NotificationRepository repository;
      try {
        repository = ref.watch(notificationRepositoryProvider);
      } on Object {
        // Chưa gắn repository (test dựng Trang chủ không cần hộp thông báo): coi như chưa biết.
        return null;
      }
      final value = await _fetch(repository);
      // RD-05 đã đặt số trong lúc chờ: số đó mới hơn.
      if (generation != _generation) return state.value;
      return value;
    } finally {
      if (identical(_inFlight, token)) _inFlight = null;
    }
  }

  /// Hỏi lại máy chủ, giữ số cũ trong lúc chờ. Lượt trước chưa xong thì bỏ lượt này.
  Future<void> refresh() async {
    if (_inFlight != null) return;
    final token = Object();
    _inFlight = token;
    final generation = _generation;
    try {
      final NotificationRepository repository;
      try {
        repository = ref.read(notificationRepositoryProvider);
      } on Object {
        return;
      }
      final value = await _fetch(repository);
      if (!ref.mounted || generation != _generation) return;
      state = AsyncData(value);
    } finally {
      if (identical(_inFlight, token)) _inFlight = null;
    }
  }

  /// Số của phản hồi §2.2, §2.3 ở RD-05 (FR-T150-3). Số máy chủ thắng, không tự trừ.
  void set(int count) {
    _generation++;
    state = AsyncData(count);
  }

  static Future<int?> _fetch(NotificationRepository repository) async {
    try {
      return switch (await repository.fetchUnreadCount()) {
        Ok(:final value) => value,
        Err() => null,
      };
    } on Object {
      return null;
    }
  }
}
