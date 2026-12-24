import 'package:flutter/material.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';

/// Tấm bình luận trên bảng tin (RD-09). Khung chờ: TASK-091 dựng nội dung.
Future<void> showCommentsSheet(BuildContext context, FeedPost post) async =>
    showCommunitySnack(context, context.l10n.communityUnsupported);

/// Tấm "Gửi cho ai?" (RD-09f). Khung chờ: TASK-091 dựng nội dung.
Future<void> showSendSheet(BuildContext context, String postId) async =>
    showCommunitySnack(context, context.l10n.communityUnsupported);
