import '../../../network/api_client.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import 'dto/comment_dto.dart';

/// Đường dẫn bình luận của community-api, gom một chỗ.
abstract final class CommentPaths {
  static const _base = '/api/app/v1/community/posts';
  static String comments(String postId) => '$_base/${Uri.encodeComponent(postId)}/comments';
  static String comment(String postId, String commentId) => '${comments(postId)}/${Uri.encodeComponent(commentId)}';
  static String like(String postId, String commentId) => '${comment(postId, commentId)}/like';
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.8 (bình luận).
/// Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class CommentApi {
  const CommentApi(this._client);

  final ApiClient _client;

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope; tính trên bình luận gốc.
  Future<Result<({List<CommentDto> items, int total})>> list(
    String postId, {
    required int limit,
    required int offset,
  }) async {
    final result = await _client.getEnvelope(CommentPaths.comments(postId), query: {'limit': limit, 'offset': offset});
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok((
            items: [
              for (final row in (body['data'] as List).cast<Map<String, dynamic>>()) CommentDto.fromJson(row),
            ],
            total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
          ));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  Future<Result<CommentDto>> add(
    String postId, {
    required String content,
    required String? replyToCommentId,
    required String idempotencyKey,
  }) =>
      _client.post(
        CommentPaths.comments(postId),
        body: {'content': content, 'replyToCommentId': replyToCommentId},
        idempotencyKey: idempotencyKey,
        parse: (data) => CommentDto.fromJson(data as Map<String, dynamic>),
      );

  /// Không đọc `data`: staging khai khác contract (TASK-110 §11 A4).
  Future<Result<void>> delete(String postId, String commentId) =>
      _client.delete(CommentPaths.comment(postId, commentId), parse: (_) {});

  // PUT, DELETE tự idempotent nên không gửi `Idempotency-Key`.
  Future<Result<({bool isLiked, int likeCount})>> like(String postId, String commentId) =>
      _client.put(CommentPaths.like(postId, commentId), parse: _likeState);

  Future<Result<({bool isLiked, int likeCount})>> unlike(String postId, String commentId) =>
      _client.delete(CommentPaths.like(postId, commentId), parse: _likeState);

  static ({bool isLiked, int likeCount}) _likeState(Object? data) {
    final json = data as Map<String, dynamic>;
    return (isLiked: json['isLiked'] as bool, likeCount: json['likeCount'] as int);
  }
}
