import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../data/itinerary_repository_provider.dart';
import '../domain/trip_memory.dart';

/// Các ảnh Kỷ niệm đã tải, theo thứ tự máy chủ trả.
class TripMemoryList {
  const TripMemoryList({required this.items, required this.nextOffset, required this.hasMore, this.isLoadingMore = false});

  final List<TripMemory> items;
  final int nextOffset;
  final bool hasMore;
  final bool isLoadingMore;
}

/// Không giữ khi rời tab: mở lại thì thấy ảnh vừa gắn.
final tripMemoryProvider = AsyncNotifierProvider.autoDispose.family<TripMemoryController, TripMemoryList, String>(
  TripMemoryController.new,
  retry: (_, _) => null,
);

class TripMemoryController extends AsyncNotifier<TripMemoryList> {
  TripMemoryController(this.tripId);

  static const pageSize = 30;

  final String tripId;

  @override
  Future<TripMemoryList> build() async {
    // Mở bài từ tab này rồi sửa hoặc xoá: ảnh ở đây đổi theo.
    ref.listen(sharedPostRevisionProvider, (_, _) => ref.invalidateSelf());
    return switch (await _fetch(0)) {
      Ok(:final value) => _append(const [], 0, value),
      Err(:final failure) => throw failure,
    };
  }

  /// Tải trang kế. Lỗi thì giữ ảnh đang có và trả lỗi để màn báo.
  Future<Failure?> loadMore() async {
    final list = state.value;
    if (list == null || state.isLoading || list.isLoadingMore || !list.hasMore) return null;
    final loading = TripMemoryList(
      items: list.items,
      nextOffset: list.nextOffset,
      hasMore: true,
      isLoadingMore: true,
    );
    state = AsyncData(loading);
    final result = await _fetch(list.nextOffset);
    // Danh sách đã đọc lại từ đầu trong lúc chờ: bỏ trang này.
    if (!ref.mounted || state.isLoading || !identical(state.value, loading)) return null;
    switch (result) {
      case Ok(:final value):
        state = AsyncData(_append(list.items, list.nextOffset, value));
        return null;
      case Err(:final failure):
        state = AsyncData(list);
        return failure;
    }
  }

  Future<Result<TripMemoryPage>> _fetch(int offset) =>
      ref.read(tripMemoryRepositoryProvider).fetchMemories(tripId, limit: pageSize, offset: offset);

  static TripMemoryList _append(List<TripMemory> old, int offset, TripMemoryPage page) {
    // Có người gắn thêm bài giữa hai trang thì ảnh cuối trang trước lặp lại ở trang sau.
    final ids = {for (final memory in old) memory.id};
    final next = offset + page.rowCount;
    return TripMemoryList(
      items: [
        ...old,
        for (final memory in page.items)
          if (ids.add(memory.id)) memory,
      ],
      nextOffset: next,
      hasMore: page.rowCount > 0 && next < page.total,
    );
  }
}
