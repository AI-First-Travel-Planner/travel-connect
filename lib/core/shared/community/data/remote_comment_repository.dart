import '../../../result/result.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';
import 'comment_api.dart';
import 'community_mapper.dart';
import 'dto/comment_dto.dart';

/// Đọc, viết, xoá, thích bình luận qua `travel-backend` (community-api v0.1.3, TASK-110).
/// Mở ở mọi bản theo lời Sang chốt 26/12; điều kiện đưa lên Google Play ở BLOCKERS B-21.
class RemoteCommentRepository implements CommentRepository {
  const RemoteCommentRepository(this._api);

  final CommentApi _api;

  @override
  Future<Result<CommunityPage<PostComment>>> fetchComments(String postId, {int limit = 50, int offset = 0}) async =>
      switch (await _api.list(postId, limit: limit, offset: offset)) {
        Ok(:final value) => Ok(CommunityPage(
            items: [for (final comment in value.items) _toComment(comment)],
            total: value.total,
          )),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<PostComment>> addComment(
    String postId, {
    required String content,
    String? replyToCommentId,
    required String idempotencyKey,
  }) async =>
      switch (await _api.add(
        postId,
        content: content,
        replyToCommentId: replyToCommentId,
        idempotencyKey: idempotencyKey,
      )) {
        Ok(:final value) => Ok(_toComment(value)),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<void>> deleteComment(String postId, String commentId) => _api.delete(postId, commentId);

  @override
  Future<Result<({bool isLiked, int likeCount})>> setCommentLiked(String postId, String commentId, bool liked) =>
      liked ? _api.like(postId, commentId) : _api.unlike(postId, commentId);
}

PostComment _toComment(CommentDto dto) => PostComment(
      id: dto.id,
      postId: dto.postId,
      parentCommentId: dto.parentCommentId,
      author: toAuthor(dto.author),
      content: dto.content,
      createdAt: dto.createdAt,
      likeCount: dto.likeCount,
      isLiked: dto.isLiked,
      canDelete: dto.canDelete,
      replies: [for (final reply in dto.replies ?? const <CommentDto>[]) _toComment(reply)],
    );
