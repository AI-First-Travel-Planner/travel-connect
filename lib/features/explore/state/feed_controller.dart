import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';

/// Bảng tin của một tab: phần đã tải và tình trạng tải trang tiếp.
class FeedState {
  const FeedState({required this.items, required this.total, this.loadingMore = false, this.moreFailure});

  final List<FeedPost> items;
  final int total;
  final bool loadingMore;

  /// Trang tiếp tải hỏng: giữ bài đã có, chờ người dùng bấm Thử lại.
  final Failure? moreFailure;
}

/// Bảng tin cần đọc; có `destinationId` thì chỉ bài của thành phố đó.
typedef FeedQuery = ({FeedTab tab, String? destinationId});

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final feedControllerProvider = AsyncNotifierProvider.autoDispose.family<FeedController, FeedState, FeedQuery>(
  FeedController.new,
  retry: (_, _) => null,
);

class FeedController extends AsyncNotifier<FeedState> {
  FeedController(this.query);

  final FeedQuery query;

  /// Máy chủ bỏ bài đã ẩn khỏi trang, nên phải trừ chúng khi tính vị trí trang tiếp.
  int _offset(List<FeedPost> items) => items.where(ref.read(communityInteractionsProvider).isVisible).length;

  /// Bài, người đang ẩn lúc gửi lời gọi: máy chủ không trả về, nên bỏ ẩn thì phải tải lại mới thấy.
  Set<String> _missing = {};

  /// Tăng mỗi lần dựng lại, để kết quả của lần kéo trước đó không đè lên.
  int _generation = 0;

  /// Lượt [refresh] gửi sau cùng; lượt trước trả lời muộn thì bỏ.
  int _lastRefresh = 0;

  @override
  Future<FeedState> build() async {
    _generation++;
    final repository = ref.watch(feedRepositoryProvider);
    // Theo dõi thêm hoặc bỏ theo dõi thì tab Bạn bè đổi bài.
    if (query.tab == FeedTab.following) ref.watch(communityInteractionsProvider.select((s) => s.followRevision));
    ref.listen(communityInteractionsProvider.select((s) => s.hideRevision), (_, _) => _reloadIfShownAgain());
    ref.listen(sharedPostRevisionProvider, (_, _) => _reloadChangedPost());
    _missing = _hiddenNow();
    return switch (await repository.fetchFeed(query.tab, destinationId: query.destinationId)) {
      Ok(:final value) => FeedState(items: value.items, total: value.total),
      Err(:final failure) => throw failure,
    };
  }

  Set<String> _hiddenNow() {
    final s = ref.read(communityInteractionsProvider);
    return {
      for (final e in s.hiddenPosts.entries)
        if (e.value) 'post:${e.key}',
      for (final e in s.hiddenAuthors.entries)
        if (e.value) 'author:${e.key}',
      for (final e in s.blocked.entries)
        if (e.value) 'block:${e.key}',
    };
  }

  void _reloadIfShownAgain() {
    if (!_hiddenNow().containsAll(_missing)) ref.invalidateSelf();
  }

  /// Bài của mình vừa đổi: đọc lại, giữ bài đang hiện trong lúc chờ; lỗi thì giữ danh sách cũ, không báo.
  void _reloadChangedPost() {
    // Đang tải từ đầu: kết quả sắp về có thể là bản trước khi đổi.
    if (state.isLoading) {
      ref.invalidateSelf();
    } else {
      refresh();
    }
  }

  /// Kéo để tải lại. Lỗi mà đang có bài thì giữ bài và trả [Failure] cho màn báo.
  Future<Failure?> refresh() async {
    final generation = _generation;
    final turn = ++_lastRefresh;
    final interactions = ref.read(communityInteractionsProvider.notifier);
    final mark = interactions.changeMark;
    final hidden = _hiddenNow();
    final result =
        await ref.read(feedRepositoryProvider).fetchFeed(query.tab, destinationId: query.destinationId);
    if (!ref.mounted || generation != _generation || turn != _lastRefresh) return null;
    switch (result) {
      case Ok(:final value):
        state = AsyncData(FeedState(items: value.items, total: value.total));
        interactions.acceptServerCounts(value.items, since: mark);
        _missing = hidden;
        _reloadIfShownAgain();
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
    final hidden = _hiddenNow().difference({for (final p in current.items) 'post:${p.id}'});
    final result = await ref
        .read(feedRepositoryProvider)
        .fetchFeed(query.tab, destinationId: query.destinationId, offset: _offset(current.items));
    // Trong lúc chờ đã tải lại cả bảng tin thì bỏ trang cũ.
    if (!ref.mounted || !identical(state.value, loading)) return;
    switch (result) {
      case Ok(:final value):
        final seen = {for (final p in current.items) p.id};
        final added = [for (final p in value.items) if (!seen.contains(p.id)) p];
        final items = [...current.items, ...added];
        // Trang không thêm bài nào thì coi như hết, tránh hỏi mãi.
        state = AsyncData(FeedState(items: items, total: added.isEmpty ? items.length : value.total));
        _missing = {..._missing, ...hidden};
        _reloadIfShownAgain();
      case Err(:final failure):
        state = AsyncData(FeedState(items: current.items, total: current.total, moreFailure: failure));
    }
  }
}
