import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';
import 'request_keys.dart';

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
    this.followRevision = 0,
    this.hideRevision = 0,
    this.blockRevision = 0,
  });

  final Map<String, ({bool isLiked, int likeCount})> likes;
  final Map<String, bool> saves;
  final Map<String, bool> follows;
  final Map<String, int> commentCounts;

  /// `false` là vừa bỏ ẩn hoặc bỏ chặn, đè lên cờ máy chủ trả lúc tải.
  final Map<String, bool> hiddenPosts;
  final Map<String, bool> hiddenAuthors;
  final Map<String, bool> blocked;

  /// Tăng khi máy chủ đã ghi xong; bảng tin nghe hai số này để không tải lại trước lệnh ghi.
  final int followRevision;
  final int hideRevision;

  /// Tăng khi máy chủ đã ghi xong chặn hoặc bỏ chặn. Tìm bạn bè nghe số này: máy chủ không trả người đã chặn nhau.
  final int blockRevision;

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
    int? followRevision,
    int? hideRevision,
    int? blockRevision,
  }) =>
      CommunityInteractions(
        likes: likes ?? this.likes,
        saves: saves ?? this.saves,
        follows: follows ?? this.follows,
        commentCounts: commentCounts ?? this.commentCounts,
        hiddenPosts: hiddenPosts ?? this.hiddenPosts,
        hiddenAuthors: hiddenAuthors ?? this.hiddenAuthors,
        blocked: blocked ?? this.blocked,
        followRevision: followRevision ?? this.followRevision,
        hideRevision: hideRevision ?? this.hideRevision,
        blockRevision: blockRevision ?? this.blockRevision,
      );
}

final communityInteractionsProvider =
    NotifierProvider<CommunityInteractionsController, CommunityInteractions>(CommunityInteractionsController.new);

/// Mọi thao tác đổi ngay trên màn, lỗi thì trả lại như cũ và trả [Failure] cho màn báo; `null` là xong.
class CommunityInteractionsController extends Notifier<CommunityInteractions> {
  final _running = <String, Future<void>>{};
  var _reportKeys = RequestKeys();

  /// Bài có số vừa đổi, kèm thứ tự của lần đổi; dùng để bỏ qua kết quả tải bắt đầu từ trước đó.
  final _changedAt = <String, int>{};
  int _changes = 0;

  /// Số lần [acceptBlocked] ghi theo người, để lệnh cũ về muộn mà hỏng thì không trả lại giá trị trước đó.
  final _accepted = <String, int>{};

  /// Đổi mỗi lần dựng lại, để kết quả của tài khoản trước không ghi vào trạng thái mới.
  Object _session = Object();
  Object? _account;

  @override
  CommunityInteractions build() {
    _account = ref.watch(communitySessionProvider);
    ref.watch(feedRepositoryProvider);
    ref.watch(peopleRepositoryProvider);
    ref.watch(safetyRepositoryProvider);
    _session = Object();
    _running.clear();
    _changedAt.clear();
    _accepted.clear();
    _reportKeys = RequestKeys();
    return const CommunityInteractions();
  }

  Future<Failure?> toggleLike(FeedPost post) => _once('like:${post.id}', () async {
        final session = _session;
        final before = state.likes[post.id];
        final liked = !state.isLiked(post);
        final count = state.likeCount(post) + (liked ? 1 : -1);
        _setLike(post.id, (isLiked: liked, likeCount: count < 0 ? 0 : count));
        final result = await ref.read(feedRepositoryProvider).setLiked(post.id, liked);
        if (!_isCurrent(session)) return null;
        switch (result) {
          case Ok(:final value):
            _setLike(post.id, value);
            _changedAt['like:${post.id}'] = ++_changes;
            return null;
          case Err(:final failure):
            _setLike(post.id, before);
            return failure;
        }
      });

  /// Hết phiên mà chưa ai đọc lại trạng thái này thì nó chưa dựng lại, nên hỏi thẳng [communitySessionProvider].
  bool _isCurrent(Object session) =>
      ref.mounted && identical(session, _session) && identical(_account, ref.read(communitySessionProvider));

  /// Lấy trước khi gửi; gọi lại trả `false` khi đã hết phiên. Thao tác ở đây trả `null` cả khi hết phiên, nên màn báo
  /// "đã xong" ở chỗ còn sống sau khi đăng xuất phải hỏi thêm.
  bool Function() sessionGuard() {
    final session = _session;
    return () => _isCurrent(session);
  }

  void _setLike(String id, ({bool isLiked, int likeCount})? value) =>
      state = state.copyWith(likes: _with(state.likes, id, value));

  Future<Failure?> toggleSave(FeedPost post) {
    final saved = !state.isSaved(post);
    return _flag('save:${post.id}', () => state.saves, (m) => state.copyWith(saves: m), post.id, saved,
        () {
      final repository = ref.read(feedRepositoryProvider);
      return switch (post) {
        SharedTripPost() => repository.setSaved(post.id, saved),
        CheckinPost() => repository.setCheckinSaved(post.id, saved),
      };
    });
  }

  Future<Failure?> setFollowing(String accountId, bool following) => _flag(
      'follow:$accountId',
      () => state.follows,
      (m) => state.copyWith(follows: m),
      accountId,
      following,
      () => ref.read(peopleRepositoryProvider).setFollowing(accountId, following),
      confirmed: (s) => s.copyWith(followRevision: s.followRevision + 1));

  Future<Failure?> setPostHidden(String postId, bool hidden) => _flag(
      'hide:$postId',
      () => state.hiddenPosts,
      (m) => state.copyWith(hiddenPosts: m),
      postId,
      hidden,
      () => ref.read(safetyRepositoryProvider).setPostHidden(postId, hidden),
      confirmed: _hideConfirmed,
      queue: true);

  Future<Failure?> setAuthorHidden(String accountId, bool hidden) => _flag(
      'mute:$accountId',
      () => state.hiddenAuthors,
      (m) => state.copyWith(hiddenAuthors: m),
      accountId,
      hidden,
      () => ref.read(safetyRepositoryProvider).setAuthorHidden(accountId, hidden),
      confirmed: _hideConfirmed,
      queue: true);

  /// Chặn thì bỏ theo dõi luôn; bỏ chặn không tự theo dõi lại (AC-KP-69.2).
  Future<Failure?> setBlocked(String accountId, bool blocked) => _flag(
      'block:$accountId',
      () => state.blocked,
      (m) => state.copyWith(blocked: m),
      accountId,
      blocked,
      () => ref.read(safetyRepositoryProvider).setBlocked(accountId, blocked),
      confirmed: (s) => _blockConfirmed(s, accountId, blocked),
      queue: true);

  /// Người đã chặn (RD-47) vừa ghi xong lên máy chủ: phiên theo cùng, không gửi lại.
  void acceptBlocked(String accountId, bool blocked) {
    _accepted.update('block:$accountId', (n) => n + 1, ifAbsent: () => 1);
    state = _blockConfirmed(state.copyWith(blocked: _with(state.blocked, accountId, blocked)), accountId, blocked);
  }

  static CommunityInteractions _blockConfirmed(CommunityInteractions s, String accountId, bool blocked) =>
      _hideConfirmed(blocked
              ? s.copyWith(follows: _with(s.follows, accountId, false), followRevision: s.followRevision + 1)
              : s)
          .copyWith(blockRevision: s.blockRevision + 1);

  static CommunityInteractions _hideConfirmed(CommunityInteractions s) => s.copyWith(hideRevision: s.hideRevision + 1);

  Future<Failure?> report(ReportTarget target, String targetId, ReportReason reason) async {
    final session = _session;
    final payload = (target, targetId, reason);
    final result = await ref
        .read(safetyRepositoryProvider)
        .report(target: target, targetId: targetId, reason: reason, idempotencyKey: _reportKeys.of(payload));
    if (!_isCurrent(session)) return null;
    switch (result) {
      case Ok():
        _reportKeys.done(payload);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<Result<String>> translate(String postId) => ref.read(feedRepositoryProvider).translate(postId);

  /// Lấy trước khi tải lại rồi đưa vào [acceptServerCounts].
  int get changeMark => _changes;

  /// Vừa tải lại từ máy chủ thì số thích, số bình luận trong phiên theo số mới. Bài đang gửi lượt thích, hoặc đổi sau
  /// khi bắt đầu tải ([since]), thì để nguyên.
  void acceptServerCounts(Iterable<FeedPost> posts, {required int since}) {
    bool unchanged(String key) => (_changedAt[key] ?? 0) <= since;
    final likes = Map.of(state.likes);
    final comments = Map.of(state.commentCounts);
    for (final p in posts) {
      if (likes.containsKey(p.id) && !_running.containsKey('like:${p.id}') && unchanged('like:${p.id}')) {
        likes[p.id] = (isLiked: p.isLiked, likeCount: p.likeCount);
      }
      if (comments.containsKey(p.id) && unchanged('comment:${p.id}')) comments[p.id] = p.commentCount;
    }
    state = state.copyWith(likes: likes, commentCounts: comments);
  }

  /// Màn bình luận báo số mới sau khi viết, xoá.
  void setCommentCount(String postId, int count) {
    _changedAt['comment:$postId'] = ++_changes;
    state = state.copyWith(commentCounts: _with(state.commentCounts, postId, count));
  }

  Future<Failure?> _flag(
    String key,
    Map<String, bool> Function() read,
    CommunityInteractions Function(Map<String, bool>) write,
    String id,
    bool value,
    Future<Result<Object?>> Function() send, {
    CommunityInteractions Function(CommunityInteractions)? confirmed,
    bool queue = false,
  }) =>
      _once(key, queue: queue, () async {
        final session = _session;
        final before = read()[id];
        final accepted = _accepted[key];
        state = write(_with(read(), id, value));
        final result = await send();
        if (!_isCurrent(session)) return null;
        if (result case Err(:final failure)) {
          if (_accepted[key] == accepted) state = write(_with(read(), id, before));
          return failure;
        }
        if (confirmed != null) state = confirmed(state);
        return null;
      });

  /// Không để hai lời gọi cùng loại về ngược thứ tự. Bấm dồn khi lượt trước chưa xong thì bỏ qua; [queue] thì chờ rồi
  /// gửi tiếp, dùng cho ẩn và chặn vì màn báo "đã xong" ngay sau đó.
  Future<Failure?> _once(String key, Future<Failure?> Function() run, {bool queue = false}) async {
    final session = _session;
    while (_running[key] != null) {
      if (!queue) return null;
      await _running[key];
      if (!_isCurrent(session)) return null;
    }
    final done = Completer<void>();
    _running[key] = done.future;
    try {
      return await run();
    } finally {
      if (identical(_running[key], done.future)) _running.remove(key);
      done.complete();
    }
  }
}

Map<String, V> _with<V>(Map<String, V> source, String key, V? value) {
  final next = Map.of(source);
  value == null ? next.remove(key) : next[key] = value;
  return next;
}
