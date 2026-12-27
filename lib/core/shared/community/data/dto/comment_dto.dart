import 'package:freezed_annotation/freezed_annotation.dart';

import 'community_dto.dart';

part 'comment_dto.freezed.dart';
part 'comment_dto.g.dart';

/// `Comment` của `community-api.md` v0.1.3 §3.6. `replies` chỉ có ở bình luận gốc, máy chủ có thể trả `null`.
@freezed
abstract class CommentDto with _$CommentDto {
  const factory CommentDto({
    required String id,
    required String postId,
    String? parentCommentId,
    required ProfileSummaryDto author,
    required String content,
    required int likeCount,
    required bool isLiked,
    required bool canDelete,
    List<CommentDto>? replies,
    required DateTime createdAt,
  }) = _CommentDto;
  factory CommentDto.fromJson(Map<String, dynamic> json) => _$CommentDtoFromJson(json);
}
