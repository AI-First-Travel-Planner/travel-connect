import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_repository.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';

@immutable
class FollowListState {
  const FollowListState({required this.people, required this.hasMore, this.loadingMore = false, this.moreFailure});

  /// Người đã tải, theo thứ tự máy chủ. Bỏ theo dõi thì vẫn ở đây để bấm lại được (AC-KP-69.1).
  final List<AuthorRef> people;
  final bool hasMore;
  final bool loadingMore;

  /// Trang sau đọc lỗi: phần đã có vẫn hiện, cuối danh sách có Thử lại.
  final Failure? moreFailure;
}

/// Người theo dõi, đang theo dõi ở RD-36. `autoDispose`: đóng tấm là bỏ, mở lại đọc từ máy chủ (TASK-183 §5b).
final followListControllerProvider = AsyncNotifierProvider.autoDispose
    .family<FollowListController, FollowListState, ({String accountId, FollowListKind kind})>(FollowListController.new);

class FollowListController extends AsyncNotifier<FollowListState> {
  FollowListController(this._list);

  final ({String accountId, FollowListKind kind}) _list;

  /// Lệnh theo dõi gửi từ tấm này: đang chờ, và tổng số đã gửi.
  final _writing = <Future<Failure?>>{};
  int _writes = 0;

  /// Lệnh gửi hỏng: không chắc máy chủ còn giữ người này trong danh sách, vì có thể đã ghi rồi mới mất phản hồi.
  final _unsure = <String>{};

  @override
  Future<FollowListState> build() async => switch (await _fetch(ref.watch(peopleRepositoryProvider), 0)) {
        Ok(:final value) => FollowListState(people: _unique(value.items), hasMore: _hasMore(value, 0)),
        Err(:final failure) => throw failure,
      };

  Future<Result<CommunityPage<AuthorRef>>> _fetch(PeopleRepository repo, int offset) =>
      repo.fetchFollowList(_list.accountId, _list.kind, offset: offset);

  /// Nút Thử lại của cả tấm; `asReload` để tấm hiện lại đang tải.
  void retry() => ref.invalidateSelf(asReload: true);

  /// Theo dõi, bỏ theo dõi một người trong danh sách. Trả lỗi để màn báo; `null` là xong hoặc đang bận.
  Future<Failure?> setFollowing(String accountId, bool following) async {
    final work = ref.read(communityInteractionsProvider.notifier).setFollowing(accountId, following);
    _writes++;
    _writing.add(work);
    try {
      final failure = await work;
      failure == null ? _unsure.remove(accountId) : _unsure.add(accountId);
      return failure;
    } finally {
      _writing.remove(work);
    }
  }

  /// Tải trang sau. Ở "Đang theo dõi", mỗi lệnh gửi từ tấm làm danh sách trên máy chủ dài ngắn khác đi, nên chờ lệnh
  /// đang gửi, và có lệnh mới trong lúc tải thì tải lại từ vị trí mới (TASK-183 §6 mục 3).
  Future<void> loadMore() async {
    final now = state.value;
    if (now == null || !now.hasMore || now.loadingMore) return;
    // `ref` của lần dựng này: danh sách đã đọc lại thì bỏ kết quả cũ.
    final ref = this.ref;
    final shifts = _list.kind == FollowListKind.following;
    state = AsyncData(FollowListState(people: now.people, hasMore: true, loadingMore: true));
    // Số người của các trang vừa nhận mà không có ai mới.
    var skipped = 0;
    while (true) {
      while (shifts && _writing.isNotEmpty) {
        await Future.wait(_writing.toList());
      }
      if (!ref.mounted) return;
      final writes = _writes;
      final offset = _onServer(now.people) + skipped;
      final result = await _fetch(ref.read(peopleRepositoryProvider), offset);
      if (!ref.mounted) return;
      if (shifts && writes != _writes) continue;
      switch (result) {
        case Err(:final failure):
          state = AsyncData(FollowListState(people: now.people, hasMore: true, moreFailure: failure));
          return;
        case Ok(:final value):
          final people = _unique([...now.people, ...value.items]);
          final hasMore = _hasMore(value, offset);
          if (hasMore && people.length == now.people.length) {
            skipped += value.items.length;
            continue;
          }
          state = AsyncData(FollowListState(people: people, hasMore: hasMore));
          return;
      }
    }
  }

  /// Số người đã tải mà chắc máy chủ còn giữ trong danh sách này. Tính thiếu chỉ làm trùng dòng, tính thừa thì sót người.
  int _onServer(List<AuthorRef> people) {
    if (_list.kind == FollowListKind.followers) return people.length;
    final interactions = ref.read(communityInteractionsProvider);
    return people
        .where((p) =>
            !_unsure.contains(p.accountId) && interactions.isFollowing(p.accountId, fallback: p.isFollowing))
        .length;
  }

  static bool _hasMore(CommunityPage<AuthorRef> page, int offset) =>
      page.items.isNotEmpty && offset + page.items.length < page.total;

  /// Mỗi người chỉ hiện một lần (TASK-183 §6 mục 5).
  static List<AuthorRef> _unique(List<AuthorRef> people) {
    final seen = <String>{};
    return [for (final p in people) if (seen.add(p.accountId)) p];
  }
}
