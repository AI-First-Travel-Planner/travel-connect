import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/blocked_person.dart';
import '../state/blocked_people_controller.dart';

/// Người đã chặn (RD-47 e/f): đọc và bỏ chặn qua community-api §2.3 (TASK-101).
/// Prototype: `SCREEN.blocked` của `man-47.js`.
class BlockedPeopleScreen extends ConsumerWidget {
  const BlockedPeopleScreen({super.key});

  static String _name(BlockedPerson person) => switch (person.displayName) {
        final name? when name.trim().isNotEmpty => name,
        _ => L10n.meUnnamed,
      };

  static String _message(AppLocalizations l10n, Failure failure) => failure is OfflineFailure
      ? l10n.stateOfflineMessage
      : failure.displayMessage ?? l10n.stateErrorMessage;

  Future<void> _unblock(BuildContext context, WidgetRef ref, BlockedPerson person) async {
    final messenger = ScaffoldMessenger.of(context);
    final rootMessenger = rootMessengerOf(context);
    final l10n = context.l10n;
    final controller = ref.read(blockedPeopleControllerProvider.notifier);
    void show(String text, {SnackBarAction? action}) {
      if (!messenger.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text), action: action, persist: false));
    }

    final result = await controller.unblock(person);
    if (result == null) return;
    if (!context.mounted) {
      // Đã rời màn: hỏng thì vẫn phải báo, xong thì thôi (BUG-039).
      if (result case Err(:final failure)) showCommunityFailure(rootMessenger, failure);
      return;
    }
    switch (result) {
      case Err(:final failure):
        show(_message(l10n, failure));
      case Ok(value: final canUndo):
        show(
          '${L10n.privacyBlockedToast} ${_name(person)}',
          action: !canUndo
              ? null
              : SnackBarAction(
                  label: L10n.undo,
                  onPressed: () async {
                    final failure = await controller.undo(person.accountId);
                    if (failure != null) show(_message(l10n, failure));
                  },
                ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocked = ref.watch(blockedPeopleControllerProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: L10n.privacyBlockedTitle, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: blocked.when(
                loading: () => const StateView.loading(),
                error: (error, _) => StateView.failure(
                  error,
                  onRetry: () => ref.read(blockedPeopleControllerProvider.notifier).retry(),
                ),
                data: (state) => state.people.isEmpty && !state.hasMore ? const _Empty() : _list(context, ref, state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, WidgetRef ref, BlockedPeopleState state) {
    final people = state.people;
    final locked = state.busyId != null || state.loadingMore;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      itemCount: people.length + 1,
      // Dùng context của màn: context của dòng mất khi danh sách chuyển sang trạng thái rỗng.
      itemBuilder: (_, i) {
        if (i < people.length) {
          return _PersonRow(
            key: ValueKey(people[i].accountId),
            name: _name(people[i]),
            username: people[i].username,
            first: i == 0,
            last: i == people.length - 1,
            onUnblock: locked ? null : () => _unblock(context, ref, people[i]),
          );
        }
        if (!state.hasMore) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s3, AppSize.layoutGutter, 0),
            child: Text(
              L10n.privacyBlockedNote,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          );
        }
        void more() => ref.read(blockedPeopleControllerProvider.notifier).loadMore();
        if (state.moreFailure case final failure?) {
          return Padding(
            padding: const EdgeInsets.all(AppSpace.s4),
            child: Column(
              children: [
                Text(
                  _message(context.l10n, failure),
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpace.s2),
                AppButton(
                  label: context.l10n.stateRetry,
                  variant: AppButtonVariant.text,
                  onPressed: locked ? null : more,
                ),
              ],
            ),
          );
        }
        // Đổi khoá khi số người hoặc trạng thái bận đổi, để vòng chờ đang hiện sẵn vẫn gọi trang tiếp.
        return _LoadMore(key: ValueKey((people.length, state.busyId)), onShown: more);
      },
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(child: AppMascot(size: 132)),
            const SizedBox(height: AppSpace.s3),
            Text(
              L10n.privacyBlockedNone,
              textAlign: TextAlign.center,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cuối danh sách khi còn trang sau: dựng tới đâu thì tải tới đó.
class _LoadMore extends StatefulWidget {
  const _LoadMore({super.key, required this.onShown});

  final VoidCallback onShown;

  @override
  State<_LoadMore> createState() => _LoadMoreState();
}

class _LoadMoreState extends State<_LoadMore> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onShown();
    });
  }

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(AppSpace.s4),
        child: Center(child: CircularProgressIndicator()),
      );
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    super.key,
    required this.name,
    required this.username,
    required this.first,
    required this.last,
    required this.onUnblock,
  });

  final String name;
  final String? username;
  final bool first;
  final bool last;
  final VoidCallback? onUnblock;

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(AppRadius.md);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: first ? radius : Radius.zero, bottom: last ? radius : Radius.zero),
      ),
      child: Column(
        children: [
          if (!first) Divider(height: 1, thickness: 1, color: AppColors.border.withValues(alpha: 0.16)),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s1, AppSpace.s3, AppSpace.s1),
            child: Row(
              children: [
                Expanded(
                  child: AppRowLayout(
                    title: Row(
                      children: [
                        ExcludeSemantics(
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.surfaceVariant,
                            child: Text(
                              name.characters.first,
                              style: AppTypography.bodyMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpace.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(name, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                              if (username case final username?)
                                Text(
                                  '@$username',
                                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Semantics(
                  container: true,
                  button: true,
                  enabled: onUnblock != null,
                  label: L10n.privacyUnblockPerson(name),
                  onTap: onUnblock,
                  child: ExcludeSemantics(
                    child: AppButton(
                      label: L10n.privacyUnblock,
                      variant: AppButtonVariant.secondary,
                      onPressed: onUnblock,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
