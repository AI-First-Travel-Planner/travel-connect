import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../network/uuid_v7.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';
import 'community_interactions.dart';
import 'community_providers.dart';

/// Máy chủ giới hạn độ dài một bình luận.
const commentMaxLength = 300;

/// Bình luận đang được trả lời.
class CommentReplyTarget {
  const CommentReplyTarget({required this.commentId, required this.authorName, required this.isMine});

  final String commentId;
  final String authorName;
  final bool isMine;
}

class CommentsState {
  const CommentsState({
    this.list = const AsyncLoading(),
    this.removed = const {},
    this.replyingTo,
    this.isSending = false,
    this.addedId,
  });

  /// Bình luận gốc kèm câu trả lời, như máy chủ trả.
  final AsyncValue<List<PostComment>> list;

  /// Đã xoá (còn chờ Hoàn tác) hoặc đã báo cáo: không hiện.
  final Set<String> removed;
  final CommentReplyTarget? replyingTo;
  final bool isSending;

  /// Câu vừa gửi, để cuộn tới.
  final String? addedId;

  /// Phần còn hiện. Câu gốc bị ẩn thì cả nhóm ẩn theo.
  List<PostComment> get threads => [
        for (final root in list.value ?? const <PostComment>[])
          if (!removed.contains(root.id))
            _copy(root, replies: [
              for (final reply in root.replies)
                if (!removed.contains(reply.id)) reply,
            ]),
      ];

  int get visibleCount => threads.fold(0, (sum, root) => sum + 1 + root.replies.length);

  CommentsState copyWith({
    AsyncValue<List<PostComment>>? list,
    Set<String>? removed,
    CommentReplyTarget? Function()? replyingTo,
    bool? isSending,
    String? addedId,
  }) =>
      CommentsState(
        list: list ?? this.list,
        removed: removed ?? this.removed,
        replyingTo: replyingTo == null ? this.replyingTo : replyingTo(),
        isSending: isSending ?? this.isSending,
        addedId: addedId ?? this.addedId,
      );
}

PostComment _copy(PostComment c, {List<PostComment>? replies, bool? isLiked, int? likeCount}) => PostComment(
      id: c.id,
      postId: c.postId,
      parentCommentId: c.parentCommentId,
      author: c.author,
      content: c.content,
      createdAt: c.createdAt,
      likeCount: likeCount ?? c.likeCount,
      isLiked: isLiked ?? c.isLiked,
      canDelete: c.canDelete,
      replies: replies ?? c.replies,
    );

/// Bình luận của một bài; danh sách và ô viết cùng `postId` dùng chung.
final commentsProvider =
    NotifierProvider.autoDispose.family<CommentsController, CommentsState, String>(CommentsController.new);

class CommentsController extends Notifier<CommentsState> {
  CommentsController(this.postId);

  final String postId;

  late CommentRepository _repository;

  /// Câu đã ẩn nhưng chưa gọi xoá ở máy chủ, kèm việc phải làm nếu màn đóng trước.
  final _pendingDeletes = <String, void Function(Future<Failure?>)>{};
  final _likeBusy = <String>{};

  /// Lần gửi chưa thành công: gửi lại đúng nội dung thì giữ khoá (rule 04).
  ({String content, String? replyTo, String key})? _attempt;

  /// Còn trang chưa tải thì không tự đếm, giữ số của máy chủ.
  bool _loadedAll = false;

  @override
  CommentsState build() {
    _repository = ref.watch(commentRepositoryProvider);
    _pendingDeletes.clear();
    _likeBusy.clear();
    _attempt = null;
    ref.onDispose(_flush);
    _load();
    return const CommentsState();
  }

  Future<void> _load() async {
    final repository = _repository;
    final result = await repository.fetchComments(postId);
    if (!ref.mounted || !identical(repository, _repository)) return;
    switch (result) {
      case Ok(:final value):
        _loadedAll = value.items.length >= value.total;
        state = state.copyWith(list: AsyncData(value.items));
        _syncCount();
      case Err(:final failure):
        state = state.copyWith(list: AsyncError(failure, StackTrace.current));
    }
  }

  Future<void> reload() {
    state = state.copyWith(list: const AsyncLoading());
    return _load();
  }

  void replyTo(PostComment comment, {required bool isMine}) => state = state.copyWith(
      replyingTo: () => CommentReplyTarget(commentId: comment.id, authorName: comment.author.displayName, isMine: isMine));

  void cancelReply() => state = state.copyWith(replyingTo: () => null);

  /// `null` là đã gửi.
  Future<Failure?> send(String text) async {
    final content = text.trim();
    if (content.isEmpty || state.isSending) return null;
    final replyTo = state.replyingTo?.commentId;
    var attempt = _attempt;
    if (attempt == null || attempt.content != content || attempt.replyTo != replyTo) {
      attempt = _attempt = (content: content, replyTo: replyTo, key: generateUuidV7());
    }
    state = state.copyWith(isSending: true);
    final result = await _repository.addComment(
      postId,
      content: content,
      replyToCommentId: replyTo,
      idempotencyKey: attempt.key,
    );
    if (!ref.mounted) return null;
    switch (result) {
      case Ok(:final value):
        _attempt = null;
        state = state.copyWith(
          isSending: false,
          addedId: value.id,
          replyingTo: state.replyingTo?.commentId == replyTo ? () => null : null,
        );
        _insert(value);
        return null;
      case Err(:final failure):
        state = state.copyWith(isSending: false);
        return failure;
    }
  }

  void _insert(PostComment comment) {
    final roots = state.list.value;
    if (roots == null) {
      reload();
      return;
    }
    bool isNew(PostComment c) => c.id != comment.id;
    final parent = comment.parentCommentId;
    state = state.copyWith(
      list: AsyncData([
        if (parent == null) ...[...roots.where(isNew), comment] else
          for (final root in roots)
            root.id == parent ? _copy(root, replies: [...root.replies.where(isNew), comment]) : root,
      ]),
    );
    _syncCount();
  }

  Future<Failure?> toggleLike(PostComment comment) async {
    if (!_likeBusy.add(comment.id)) return null;
    final liked = !comment.isLiked;
    final count = comment.likeCount + (liked ? 1 : -1);
    _setLike(comment.id, liked, count < 0 ? 0 : count);
    final result = await _repository.setCommentLiked(postId, comment.id, liked);
    _likeBusy.remove(comment.id);
    if (!ref.mounted) return null;
    switch (result) {
      case Ok(:final value):
        _setLike(comment.id, value.isLiked, value.likeCount);
        return null;
      case Err(:final failure):
        _setLike(comment.id, comment.isLiked, comment.likeCount);
        return failure;
    }
  }

  void _setLike(String id, bool liked, int count) {
    PostComment apply(PostComment c) => c.id == id ? _copy(c, isLiked: liked, likeCount: count) : c;
    final roots = state.list.value;
    if (roots == null) return;
    state = state.copyWith(
      list: AsyncData([for (final root in roots) apply(_copy(root, replies: root.replies.map(apply).toList()))]),
    );
  }

  /// Ẩn ngay, chưa gọi máy chủ vì không có đường khôi phục: gọi [commitRemove] khi hết hạn Hoàn tác.
  /// Màn đóng trước thì tự gửi và gọi [onClosed] để gỡ nút Hoàn tác.
  void remove(String commentId, {required void Function(Future<Failure?> result) onClosed}) {
    _pendingDeletes[commentId] = onClosed;
    _hideLocally(commentId);
  }

  /// Bỏ khỏi danh sách; đang trả lời câu đó hoặc câu trong nhóm của nó thì thôi trả lời.
  void _hideLocally(String commentId) {
    final replying = state.replyingTo?.commentId;
    final losesReply = replying == commentId ||
        state.threads.any((r) => r.id == commentId && r.replies.any((c) => c.id == replying));
    state = state.copyWith(
      removed: {...state.removed, commentId},
      replyingTo: losesReply ? () => null : null,
    );
    _syncCount();
  }

  void restore(String commentId) {
    if (!ref.mounted || _pendingDeletes.remove(commentId) == null) return;
    _unhide(commentId);
  }

  Future<Failure?> commitRemove(String commentId) async {
    if (!ref.mounted || _pendingDeletes.remove(commentId) == null) return null;
    final failure = await _delete(_repository, commentId);
    if (failure != null && ref.mounted) _unhide(commentId);
    return failure;
  }

  void _unhide(String commentId) {
    state = state.copyWith(removed: state.removed.difference({commentId}));
    _syncCount();
  }

  Future<Failure?> _delete(CommentRepository repository, String commentId) async {
    final result = await repository.deleteComment(postId, commentId);
    return switch (result) {
      Ok() => null,
      // Đã mất ở máy chủ thì coi như xoá xong.
      Err(failure: ApiFailure(code: 'COMMUNITY_COMMENT_NOT_FOUND')) => null,
      Err(:final failure) => failure,
    };
  }

  /// Trong `onDispose` không được đụng `ref` hay `state`.
  void _flush() {
    for (final MapEntry(key: id, value: onClosed) in _pendingDeletes.entries.toList()) {
      onClosed(_delete(_repository, id));
    }
    _pendingDeletes.clear();
  }

  Future<Failure?> report(String commentId, ReportReason reason) async {
    final failure = await ref
        .read(communityInteractionsProvider.notifier)
        .report(ReportTarget.comment, commentId, reason);
    if (failure == null && ref.mounted) {
      _hideLocally(commentId);
    }
    return failure;
  }

  void _syncCount() {
    if (!_loadedAll || !state.list.hasValue) return;
    ref.read(communityInteractionsProvider.notifier).setCommentCount(postId, state.visibleCount);
  }
}
