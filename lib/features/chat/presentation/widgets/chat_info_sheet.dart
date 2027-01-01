import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/shared/community/presentation/community_sheets.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/chat_thread.dart';
import '../../state/chat_thread_controller.dart';

/// Tấm "Thông tin" của cuộc trò chuyện (RD-03k). Hiện mới có công tắc "Tắt thông báo" (TASK-239).
Future<void> showChatInfoSheet(BuildContext context, ThreadTarget target) =>
    showAppSheet<void>(context: context, child: _ChatInfoSheet(target));

class _ChatInfoSheet extends ConsumerStatefulWidget {
  const _ChatInfoSheet(this.target);

  final ThreadTarget target;

  @override
  ConsumerState<_ChatInfoSheet> createState() => _ChatInfoSheetState();
}

class _ChatInfoSheetState extends ConsumerState<_ChatInfoSheet> {
  /// Hiện ngay trong tấm: snackbar của màn nằm khuất phía sau.
  Failure? _failure;

  Future<void> _setMuted(bool muted) async {
    setState(() => _failure = null);
    final failure = await ref.read(chatThreadControllerProvider(widget.target).notifier).setMuted(muted);
    if (failure != null && mounted) setState(() => _failure = failure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final thread = ref.watch(chatThreadControllerProvider(widget.target).select((s) => s.thread));
    final username = thread?.other?.username;
    return CommunitySheet(
      title: thread?.title ?? l10n.chatInfo,
      subtitle: username == null ? null : '@$username',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            // Thẳng lề với tiêu đề của tấm.
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5 - AppSpace.s4),
            child: AppSwitchRow(
              title: l10n.chatMute,
              subtitle: l10n.chatMuteHint,
              value: thread?.muted ?? false,
              onChanged: _setMuted,
            ),
          ),
          if (_failure case final failure?)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  communityFailureText(context, failure),
                  style: AppTypography.bodySm.copyWith(color: AppColors.error),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
