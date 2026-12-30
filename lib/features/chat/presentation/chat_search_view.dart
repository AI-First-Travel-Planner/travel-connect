import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/theme/app_spacing.dart' show AppShadows;
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/chat_models.dart';
import '../state/chat_list_controller.dart';
import '../state/chat_search_controller.dart';
import 'widgets/conversation_row.dart';

/// Tìm trong trò chuyện (RD-03m), thay cả thanh trên lẫn danh sách. Prototype: `man-03.js` (`find03`).
class ChatSearchView extends ConsumerStatefulWidget {
  const ChatSearchView({super.key, required this.onClose, required this.onOpen});

  final VoidCallback onClose;
  final ValueChanged<Conversation> onOpen;

  @override
  ConsumerState<ChatSearchView> createState() => _ChatSearchViewState();
}

class _ChatSearchViewState extends ConsumerState<ChatSearchView> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hết phiên thì chữ tìm của người trước cũng bỏ.
    ref.listen(communitySessionProvider, (_, _) => _text.clear());
    final state = ref.watch(chatSearchControllerProvider);
    return Column(
      children: [
        _SearchBar(
          text: _text,
          onChanged: ref.read(chatSearchControllerProvider.notifier).setText,
          onClose: widget.onClose,
        ),
        Expanded(child: state.query == null ? const SizedBox.expand() : _results(state)),
      ],
    );
  }

  Widget _results(ChatSearchState state) {
    final l10n = context.l10n;
    switch (state.result) {
      case AsyncError(:final error):
        return StateView.failure(error, onRetry: ref.read(chatSearchControllerProvider.notifier).retry);
      case AsyncData(:final value) when value.conversations.isEmpty && value.messages.isEmpty:
        return Center(
          child: SingleChildScrollView(
            child: ChatNotice(mood: MascotMood.oops, title: l10n.chatSearchEmpty, body: l10n.chatSearchEmptyBody),
          ),
        );
      case AsyncData(:final value):
        final loaded = ref.watch(chatListControllerProvider.select((s) => s.lists[null]?.value?.items));
        final hits = [for (final hit in value.messages) _known(hit, loaded)];
        return ListView(
          key: ValueKey(state.query),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(top: AppSpace.s1, bottom: MediaQuery.paddingOf(context).bottom + AppSpace.s5),
          children: [
            if (value.conversations.isNotEmpty) ...[
              _GroupTitle(l10n.chatSearchConversations),
              for (final c in value.conversations)
                ConversationRow(conversation: c, onTap: () => widget.onOpen(c)),
            ],
            if (value.messages.isNotEmpty) ...[
              _GroupTitle(l10n.chatSearchMessages),
              for (final hit in hits) ChatHitRow(hit: hit, onTap: () => widget.onOpen(hit.conversation)),
            ],
          ],
        );
      default:
        return const StateView.loading(skeleton: ChatSkeleton());
    }
  }

  /// Máy chủ không trả người kia của tin tìm được: lấy ở danh sách đã tải nếu có (TASK-196 §6 quy tắc 5).
  static ChatSearchHit _known(ChatSearchHit hit, List<Conversation>? loaded) {
    if (hit.conversation.participants.isNotEmpty) return hit;
    final known = loaded?.where((c) => c.id == hit.conversation.id).firstOrNull;
    return known == null ? hit : hit.within(known);
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.text, required this.onChanged, required this.onClose});

  final TextEditingController text;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTypography.body.copyWith(color: AppColors.textPrimary);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s4, AppSpace.s2),
      child: Row(
        children: [
          AppIconButton(icon: AppIcons.arrowLeft, label: l10n.chatSearchClose, onPressed: onClose),
          const SizedBox(width: AppSpace.s1),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.card,
              ),
              child: TextField(
                controller: text,
                autofocus: true,
                onChanged: onChanged,
                inputFormatters: [LengthLimitingTextInputFormatter(chatSearchMax)],
                textInputAction: TextInputAction.search,
                style: style,
                decoration: InputDecoration(
                  hintText: l10n.chatSearchHint,
                  hintStyle: style.copyWith(color: AppColors.textMuted),
                  hintMaxLines: 1,
                  border: InputBorder.none,
                  isDense: true,
                  constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                  contentPadding: const EdgeInsets.fromLTRB(0, AppSpace.s3, AppSpace.s4, AppSpace.s3),
                  prefixIcon: Icon(AppIcons.magnifyingGlass, color: AppColors.textSecondary),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(chatGutter, 14, chatGutter, AppSpace.s1),
          child: Text(text, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
        ),
      );
}

/// Nhân vật, câu chính, câu phụ; dùng cho danh sách rỗng và tìm không thấy.
class ChatNotice extends StatelessWidget {
  const ChatNotice({super.key, required this.mood, required this.title, this.body});

  final MascotMood mood;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: AppMascot(size: 132, mood: mood)),
            const SizedBox(height: AppSpace.s4),
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
              ),
            ),
            if (body case final body?) ...[
              const SizedBox(height: AppSpace.s2),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      );
}

/// Khung xương dạng dòng cuộc trò chuyện.
class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key});

  static Widget _block(double width, double height, [double radius = AppRadius.sm]) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(radius)),
      );

  @override
  Widget build(BuildContext context) => Semantics(
        key: const ValueKey('chatSkeleton'),
        label: context.l10n.stateLoading,
        liveRegion: true,
        child: Column(
          children: [
            for (var i = 0; i < 4; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: chatGutter, vertical: AppSpace.s3),
                child: Row(
                  children: [
                    _block(chatAvatarSize, chatAvatarSize, chatAvatarSize / 2),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [_block(120, 16), const SizedBox(height: AppSpace.s2), _block(184, 12)],
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}
