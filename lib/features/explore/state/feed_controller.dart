import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';

/// Bảng tin của một tab: phần đã tải và tình trạng tải trang tiếp.
class FeedState {
  const FeedState({required this.items, required this.total, this.loadingMore = false, this.moreFailure});

  final List<FeedPost> items;
  final int total;
  final bool loadingMore;

  /// Trang tiếp tải hỏng: giữ bài đã có, chờ người dùng bấm Thử lại.
  final Failure? moreFailure;
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final feedControllerProvider = AsyncNotifierProvider.autoDispose.family<FeedController, FeedState, FeedTab>(
  FeedController.new,
  retry: (_, _) => null,
);

class FeedController extends AsyncNotifier<FeedState> {
  FeedController(this.tab);

  final FeedTab tab;

  /// Máy chủ bỏ bài đã ẩn khỏi trang, nên phải trừ chúng khi tính vị trí trang tiếp.
  int _offset(List<FeedPost> items) => items.where(ref.read(communityInteractionsProvider).isVisible).length;

  @override
  Future<FeedState> build() async {
    final repository = ref.watch(feedRepositoryProvider);
    // Theo dõi thêm hoặc bỏ theo dõi thì tab Bạn bè đổi bài.
    if (tab == FeedTab.following) ref.watch(communityInteractionsProvider.select((s) => s.follows));
    _reloadOnUnhide();
    return switch (await repository.fetchFeed(tab)) {
      Ok(:final value) => FeedState(items: value.items, total: value.total),
      Err(:final failure) => throw failure,
    };
  }

  /// Tải lúc đang ẩn thì trang không có bài đó; Hoàn tác phải tải lại mới thấy.
  void _reloadOnUnhide() {
    Set<String> hidden(CommunityInteractions s) => {
          for (final e in s.hiddenPosts.entries)
            if (e.value) 'post:${e.key}',
          for (final e in s.hiddenAuthors.entries)
            if (e.value) 'author:${e.key}',
          for (final e in s.blocked.entries)
            if (e.value) 'block:${e.key}',
        };
    final atLoad = hidden(ref.read(communityInteractionsProvider));
    if (atLoad.isEmpty) return;
    ref.listen(communityInteractionsProvider, (_, next) {
      if (!hidden(next).containsAll(atLoad)) ref.invalidateSelf();
    });
  }

  /// Kéo để tải lại. Lỗi mà đang có bài thì giữ bài và trả [Failure] cho màn báo.
  Future<Failure?> refresh() async {
    final result = await ref.read(feedRepositoryProvider).fetchFeed(tab);
    if (!ref.mounted) return null;
    switch (result) {
      case Ok(:final value):
        state = AsyncData(FeedState(items: value.items, total: value.total));
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.loadingMore || current.items.length >= current.total) return;
    final loading = FeedState(items: current.items, total: current.total, loadingMore: true);
    state = AsyncData(loading);
    final result = await ref.read(feedRepositoryProvider).fetchFeed(tab, offset: _offset(current.items));
    // Trong lúc chờ đã tải lại cả bảng tin thì bỏ trang cũ.
    if (!ref.mounted || !identical(state.value, loading)) return;
    switch (result) {
      case Ok(:final value):
        final seen = {for (final p in current.items) p.id};
        final added = [for (final p in value.items) if (!seen.contains(p.id)) p];
        final items = [...current.items, ...added];
        // Trang không thêm bài nào thì coi như hết, tránh hỏi mãi.
        state = AsyncData(FeedState(items: items, total: added.isEmpty ? items.length : value.total));
      case Err(:final failure):
        state = AsyncData(FeedState(items: current.items, total: current.total, moreFailure: failure));
    }
  }
}
