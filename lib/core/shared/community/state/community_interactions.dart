import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../network/uuid_v7.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';

/// Thích, lưu, theo dõi, ẩn, chặn trong phiên, đè lên dữ liệu đã tải: thích ở RD-09 thì RD-60 đổi theo mà không tải lại.
class CommunityInteractions {
  const CommunityInteractions({
    this.likes = const {},
    this.saves = const {},
    this.follows = const {},
    this.commentCounts = const {},
    this.hiddenPosts = const {},
    this.hiddenAuthors = const {},
    this.blocked = const {},
  });

  final Map<String, ({bool isLiked, int likeCount})> likes;
  final Map<String, bool> saves;
  final Map<String, bool> follows;
  final Map<String, int> commentCounts;

  /// `false` là vừa bỏ ẩn hoặc bỏ chặn, đè lên cờ máy chủ trả lúc tải.
  final Map<String, bool> hiddenPosts;
  final Map<String, bool> hiddenAuthors;
  final Map<String, bool> blocked;

  bool isLiked(FeedPost p) => likes[p.id]?.isLiked ?? p.isLiked;
  int likeCount(FeedPost p) => likes[p.id]?.likeCount ?? p.likeCount;
  bool isSaved(FeedPost p) => saves[p.id] ?? p.isSaved;
  int commentCount(FeedPost p) => commentCounts[p.id] ?? p.commentCount;
  bool isFollowing(String accountId, {required bool fallback}) => follows[accountId] ?? fallback;
  bool isAuthorHidden(String accountId, {bool fallback = false}) => hiddenAuthors[accountId] ?? fallback;
  bool isBlocked(String accountId, {bool fallback = false}) => blocked[accountId] ?? fallback;

  /// Bài còn được hiện ở bảng tin không.
  bool isVisible(FeedPost p) =>
      !(hiddenPosts[p.id] ?? false) && !isAuthorHidden(p.author.accountId) && !isBlocked(p.author.accountId);

  CommunityInteractions copyWith({
    Map<String, ({bool isLiked, int likeCount})>? likes,
    Map<String, bool>? saves,
    Map<String, bool>? follows,
    Map<String, int>? commentCounts,
    Map<String, bool>? hiddenPosts,
    Map<String, bool>? hiddenAuthors,
    Map<String, bool>? blocked,
  }) =>
      CommunityInteractions(
        likes: likes ?? this.likes,
        saves: saves ?? this.saves,
        follows: follows ?? this.follows,
        commentCounts: commentCounts ?? this.commentCounts,
        hiddenPosts: hiddenPosts ?? this.hiddenPosts,
        hiddenAuthors: hiddenAuthors ?? this.hiddenAuthors,
        blocked: blocked ?? this.blocked,
      );
}

final communityInteractionsProvider =
    NotifierProvider<CommunityInteractionsController, CommunityInteractions>(CommunityInteractionsController.new);

/// Mọi thao tác đổi ngay trên màn, lỗi thì trả lại như cũ và trả [Failure] cho màn báo; `null` là xong.
class CommunityInteractionsController extends Notifier<CommunityInteractions> {
  final _busy = <String>{};

  @override
  CommunityInteractions build() {
    // Đổi tài khoản thì cổng dữ liệu dựng lại, trạng thái của người trước không được giữ.
    ref.watch(feedRepositoryProvider);
    ref.watch(peopleRepositoryProvider);
    _busy.clear();
    return const CommunityInteractions();
  }

  Future<Failure?> toggleLike(FeedPost post) => _once('like:${post.id}', () async {
        final before = state.likes[post.id];
        final liked = !state.isLiked(post);
        final count = state.likeCount(post) + (liked ? 1 : -1);
        _setLike(post.id, (isLiked: liked, likeCount: count < 0 ? 0 : count));
        final result = await ref.read(feedRepositoryProvider).setLiked(post.id, liked);
        if (!ref.mounted) return null;
        switch (result) {
          case Ok(:final value):
            _setLike(post.id, value);
            return null;
          case Err(:final failure):
            _setLike(post.id, before);
            return failure;
        }
      });

  void _setLike(String id, ({bool isLiked, int likeCount})? value) =>
      state = state.copyWith(likes: _with(state.likes, id, value));

  Future<Failure?> toggleSave(FeedPost post) {
    final saved = !state.isSaved(post);
    return _flag('save:${post.id}', () => state.saves, (m) => state.copyWith(saves: m), post.id, saved,
        () => ref.read(feedRepositoryProvider).setSaved(post.id, saved));
  }

  Future<Failure?> setFollowing(String accountId, bool following) => _flag(
      'follow:$accountId',
      () => state.follows,
      (m) => state.copyWith(follows: m),
      accountId,
      following,
      () => ref.read(peopleRepositoryProvider).setFollowing(accountId, following));

  Future<Failure?> setPostHidden(String postId, bool hidden) => _flag(
      'hide:$postId',
      () => state.hiddenPosts,
      (m) => state.copyWith(hiddenPosts: m),
      postId,
      hidden,
      () => ref.read(peopleRepositoryProvider).setPostHidden(postId, hidden));

  Future<Failure?> setAuthorHidden(String accountId, bool hidden) => _flag(
      'mute:$accountId',
      () => state.hiddenAuthors,
      (m) => state.copyWith(hiddenAuthors: m),
      accountId,
      hidden,
      () => ref.read(peopleRepositoryProvider).setAuthorHidden(accountId, hidden));

  /// Chặn thì bỏ theo dõi luôn; bỏ chặn không tự theo dõi lại (AC-KP-69.2).
  Future<Failure?> setBlocked(String accountId, bool blocked) async {
    final failure = await _flag('block:$accountId', () => state.blocked, (m) => state.copyWith(blocked: m), accountId,
        blocked, () => ref.read(peopleRepositoryProvider).setBlocked(accountId, blocked));
    if (failure == null && blocked && ref.mounted) {
      state = state.copyWith(follows: _with(state.follows, accountId, false));
    }
    return failure;
  }

  Future<Failure?> report(ReportTarget target, String targetId, ReportReason reason) async {
    final result = await ref
        .read(peopleRepositoryProvider)
        .report(target: target, targetId: targetId, reason: reason, idempotencyKey: generateUuidV7());
    return switch (result) { Ok() => null, Err(:final failure) => failure };
  }

  /// Màn bình luận báo số mới sau khi viết, xoá.
  void setCommentCount(String postId, int count) =>
      state = state.copyWith(commentCounts: _with(state.commentCounts, postId, count));

  Future<Failure?> _flag(
    String key,
    Map<String, bool> Function() read,
    CommunityInteractions Function(Map<String, bool>) write,
    String id,
    bool value,
    Future<Result<Object?>> Function() send,
  ) =>
      _once(key, () async {
        final before = read()[id];
        state = write(_with(read(), id, value));
        final result = await send();
        if (!ref.mounted) return null;
        if (result case Err(:final failure)) {
          state = write(_with(read(), id, before));
          return failure;
        }
        return null;
      });

  /// Bấm dồn khi lượt trước chưa xong thì bỏ qua, tránh hai lời gọi về ngược thứ tự.
  Future<Failure?> _once(String key, Future<Failure?> Function() run) async {
    if (!_busy.add(key)) return null;
    try {
      return await run();
    } finally {
      _busy.remove(key);
    }
  }
}

Map<String, V> _with<V>(Map<String, V> source, String key, V? value) {
  final next = Map.of(source);
  value == null ? next.remove(key) : next[key] = value;
  return next;
}
