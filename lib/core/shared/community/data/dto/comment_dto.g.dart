// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CommentDto _$CommentDtoFromJson(Map<String, dynamic> json) => _CommentDto(
  id: json['id'] as String,
  postId: json['postId'] as String,
  parentCommentId: json['parentCommentId'] as String?,
  author: ProfileSummaryDto.fromJson(json['author'] as Map<String, dynamic>),
  content: json['content'] as String,
  likeCount: (json['likeCount'] as num).toInt(),
  isLiked: json['isLiked'] as bool,
  canDelete: json['canDelete'] as bool,
  replies: (json['replies'] as List<dynamic>?)
      ?.map((e) => CommentDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$CommentDtoToJson(_CommentDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'postId': instance.postId,
      'parentCommentId': instance.parentCommentId,
      'author': instance.author,
      'content': instance.content,
      'likeCount': instance.likeCount,
      'isLiked': instance.isLiked,
      'canDelete': instance.canDelete,
      'replies': instance.replies,
      'createdAt': instance.createdAt.toIso8601String(),
    };
