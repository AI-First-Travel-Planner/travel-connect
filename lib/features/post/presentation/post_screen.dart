import 'package:flutter/material.dart';

import '../../../app/shell/placeholder_screen.dart';
import '../../../core/l10n/l10n_context.dart';

/// Bài đầy đủ (RD-09d). Khung chờ: TASK-091 dựng nội dung.
class PostScreen extends StatelessWidget {
  const PostScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(code: 'RD-09', title: context.l10n.postTitle);
}
