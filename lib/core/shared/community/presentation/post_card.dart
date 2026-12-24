import 'package:flutter/material.dart';

import '../domain/community_models.dart';

/// Thẻ bài của bảng tin, dùng ở RD-60 và RD-08. Khung chờ: TASK-090 dựng nội dung.
class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post});

  final FeedPost post;

  @override
  Widget build(BuildContext context) => Text(post.author.displayName);
}
