import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/result/result.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';
import '../../domain/chat_models.dart';
import '../../state/chat_contacts_controller.dart';
import '../../state/chat_list_controller.dart';
import 'conversation_row.dart';

/// Tấm "Nhắn cho ai?" (RD-03l). Trả về cuộc vừa mở, `null` là đóng tấm mà không chọn.
Future<Conversation?> showNewChatSheet(BuildContext context) => showModalBottomSheet<Conversation>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppOverlay.transparent,
      elevation: 0,
      builder: (_) => const NewChatSheet(),
    );

class NewChatSheet extends ConsumerWidget {
  const NewChatSheet({super.key});

  /// [context] nằm trong tấm nên snackbar hiện trên tấm, và biến mất cùng tấm nếu người dùng đã đóng.
  Future<void> _pick(BuildContext context, WidgetRef ref, AuthorRef person) async {
    final result = await ref.read(chatListControllerProvider.notifier).openDirect(person.accountId);
    if (result == null || !context.mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err(:final failure):
        showCommunitySnack(context, communityFailureText(context, failure));
        ref.read(chatContactsProvider.notifier).reload();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // `ScaffoldMessenger` riêng, nếu không snackbar nằm ở màn dưới, sau lớp mờ.
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: AppOverlay.transparent,
        body: Stack(
          children: [
            // Khung phủ cả màn nên tự đóng khi chạm ra ngoài.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Material(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(chatGutter, AppSpace.s3, AppSpace.s2, AppSpace.s1),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                l10n.chatNewTitle,
                                style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                              ),
                            ),
                          ),
                          AppIconButton(
                            icon: AppIcons.x,
                            label: l10n.communityClose,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                    Flexible(child: _people(context, ref)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _people(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(chatContactsProvider);
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpace.s4;
    // Đổi phiên thì không hiện người của phiên trước trong lúc đọc lại.
    if (contacts.value case final list? when !contacts.isReloading) {
      final people = list.items;
      if (people.isEmpty && !list.hasMore) {
        return Padding(
          padding: EdgeInsets.fromLTRB(chatGutter, AppSpace.s4, chatGutter, bottom + AppSpace.s4),
          child: Text(
            context.l10n.chatNewEmpty,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
        );
      }
      return ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.only(bottom: bottom),
        itemCount: people.length + (list.hasMore ? 1 : 0),
        itemBuilder: (context, i) => i < people.length
            ? _PersonRow(person: people[i], onTap: () => _pick(context, ref, people[i]))
            : ChatMoreFooter(list: list, onLoadMore: ref.read(chatContactsProvider.notifier).loadMore),
      );
    }
    if (contacts.error case final error? when !contacts.isLoading) {
      // `StateView` chiếm hết chỗ được cho nên giới hạn chiều cao; chữ lớn thì cuộn bên trong.
      return Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: SizedBox(
          height: 320,
          child: StateView.failure(error, onRetry: () => ref.invalidate(chatContactsProvider)),
        ),
      );
    }
    return const StateView.loading();
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person, required this.onTap});

  final AuthorRef person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: chatGutter, vertical: AppSpace.s2),
                child: Row(
                  children: [
                    CommunityAvatar(name: person.displayName, photo: person.avatar, size: 48),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            person.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                          ),
                          if (person.username case final username?)
                            Text(
                              '@$username',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                        ],
                      ),
                    ),
                    Icon(AppIcons.caretRight, size: 20, color: AppColors.textPrimary),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
