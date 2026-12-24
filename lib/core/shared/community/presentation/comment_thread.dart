import 'package:flutter/material.dart';

import '../domain/community_models.dart';

/// Danh sách bình luận của một bài, không tự cuộn: đặt trong tấm RD-09, bài đầy đủ hoặc RD-10.
/// Khung chờ: TASK-091 dựng nội dung.
class CommentThread extends StatelessWidget {
  const CommentThread({super.key, required this.post, required this.composerFocus});

  final FeedPost post;

  /// Bấm "Trả lời" thì đưa con trỏ vào ô viết đang dùng focus này.
  final FocusNode composerFocus;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Ô viết dính đáy, cùng [post] với [CommentThread] thì chung trạng thái đang trả lời.
class CommentComposer extends StatelessWidget {
  const CommentComposer({super.key, required this.post, required this.focusNode});

  final FeedPost post;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
