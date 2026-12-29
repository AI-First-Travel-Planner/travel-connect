import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/notification_models.dart';
import '../domain/notification_repository.dart';
import 'unread_count_controller.dart';

/// Gắn ở `core/di/data_overrides.dart`. `lib/` không có bản giả (BLOCKERS B-16).
final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => throw UnimplementedError('notificationRepositoryProvider chưa được override'),
);

/// Hộp thông báo đã tải của RD-05 và tình trạng tải trang tiếp.
class NotificationInboxState {
  const NotificationInboxState({
    required this.items,
    required this.total,
    required this.received,
    this.generation = 0,
    this.exhausted = false,
    this.loadingMore = false,
    this.moreFailure,
  });

  final List<AppNotification> items;
  final int total;

  /// Số dòng máy chủ đã trả, kể cả dòng bị bỏ vì trùng: `offset` của trang tiếp.
  final int received;

  /// Lần dựng lại của hộp: màn ghép vào khoá của phần tải thêm, để sau khi đọc lại thì xin trang tiếp lại từ đầu.
  final int generation;

  /// Trang vừa tải trả rỗng: dừng tải thêm dù `total` còn lớn hơn (thông báo hết hạn giữ trong lúc cuộn).
  final bool exhausted;
  final bool loadingMore;

  /// Trang tiếp tải hỏng: giữ dòng đã có, chờ người dùng bấm Thử lại.
  final Failure? moreFailure;

  bool get hasMore => !exhausted && received < total;

  NotificationInboxState copyWith({
    List<AppNotification>? items,
    int? total,
    int? received,
    bool? exhausted,
    bool loadingMore = false,
    Failure? moreFailure,
  }) => NotificationInboxState(
    items: items ?? this.items,
    total: total ?? this.total,
    received: received ?? this.received,
    generation: generation,
    exhausted: exhausted ?? this.exhausted,
    loadingMore: loadingMore,
    moreFailure: moreFailure,
  );
}

/// Sống theo màn RD-05 (TASK-149 FR-T149-2). Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final notificationInboxControllerProvider =
    AsyncNotifierProvider.autoDispose<NotificationInboxController, NotificationInboxState>(
      NotificationInboxController.new,
      retry: (_, _) => null,
    );

class NotificationInboxController extends AsyncNotifier<NotificationInboxState> {
  static const _pageSize = 20;

  /// Tăng mỗi lần dựng lại, để trang của lần tải trước đó không đè lên hộp vừa đọc lại.
  int _generation = 0;

  @override
  Future<NotificationInboxState> build() async {
    _generation++;
    final repository = ref.watch(notificationRepositoryProvider);
    return switch (await repository.fetchPage(limit: _pageSize, offset: 0)) {
      Ok(:final value) => NotificationInboxState(
        items: _unique(const [], value.items),
        total: value.total,
        received: value.items.length,
        generation: _generation,
        exhausted: value.items.isEmpty,
      ),
      Err(:final failure) => throw failure,
    };
  }

  /// Đọc lại từ đầu (Thử lại, hoặc sau `404 NOTIFICATION_NOT_FOUND`).
  void reload() => ref.invalidateSelf();

  Future<void> loadMore() async {
    // Đang đọc lại thì `state.value` còn là hộp cũ: bỏ qua, lần dựng mới tự xin trang tiếp.
    if (state.isLoading) return;
    final current = state.value;
    if (current == null || current.loadingMore || !current.hasMore) return;
    final generation = _generation;
    state = AsyncData(current.copyWith(loadingMore: true));
    final result = await ref.read(notificationRepositoryProvider).fetchPage(limit: _pageSize, offset: current.received);
    // Đã đóng màn, hoặc đã tải lại cả hộp trong lúc chờ: bỏ trang cũ.
    if (!ref.mounted || generation != _generation) return;
    // Gộp vào bản mới nhất: trong lúc chờ có thể đã đọc một dòng.
    final latest = state.value ?? current;
    state = AsyncData(switch (result) {
      Ok(:final value) => latest.copyWith(
        items: _unique(latest.items, value.items),
        total: value.total,
        received: latest.received + value.items.length,
        exhausted: value.items.isEmpty,
      ),
      Err(:final failure) => latest.copyWith(moreFailure: failure),
    });
  }

  /// Đọc một dòng (§2.2). `Ok` thì thay dòng bằng bản của máy chủ; lỗi thì dòng giữ nguyên.
  Future<Result<AppNotification>> markRead(String id) async {
    final result = await ref.read(notificationRepositoryProvider).markRead(id);
    switch (result) {
      case Ok(:final value):
        final read = value.notification;
        // Đã đóng màn trong lúc chờ: controller đã bị huỷ, không đọc `state` nữa.
        if (!ref.mounted) return Ok(read);
        // Chuông Trang chủ theo số của máy chủ ngay, không chờ gọi §2.4 (TASK-150 FR-T150-3).
        ref.read(unreadCountControllerProvider.notifier).set(value.unreadCount);
        final current = state.value;
        if (current != null) {
          state = AsyncData(
            current.copyWith(
              items: [for (final n in current.items) n.id == read.id ? read : n],
              loadingMore: current.loadingMore,
              moreFailure: current.moreFailure,
            ),
          );
        }
        return Ok(read);
      case Err(:final failure):
        return Err(failure);
    }
  }

  /// Đọc hết (§2.3). `Ok` thì đổi mọi dòng đang hiện thành đã đọc; lỗi thì không đổi dòng nào.
  Future<Result<void>> readAll() async {
    final result = await ref.read(notificationRepositoryProvider).readAll();
    switch (result) {
      case Ok(:final value):
        if (!ref.mounted) return const Ok(null);
        ref.read(unreadCountControllerProvider.notifier).set(value.unreadCount);
        final current = state.value;
        if (current != null) {
          final now = DateTime.now().toUtc();
          state = AsyncData(
            current.copyWith(
              items: [for (final n in current.items) n.read(now)],
              loadingMore: current.loadingMore,
              moreFailure: current.moreFailure,
            ),
          );
        }
        return const Ok(null);
      case Err(:final failure):
        return Err(failure);
    }
  }

  /// Thông báo mới tới trong lúc cuộn làm trang sau lặp dòng (contract §1.4): bỏ dòng có `id` đã có.
  static List<AppNotification> _unique(List<AppNotification> current, List<AppNotification> page) {
    final seen = {for (final n in current) n.id};
    return [
      ...current,
      for (final n in page)
        if (seen.add(n.id)) n,
    ];
  }
}
