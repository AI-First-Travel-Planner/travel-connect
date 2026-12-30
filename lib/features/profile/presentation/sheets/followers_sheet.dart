import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/domain/community_repository.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/community/state/community_interactions.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';
import '../../state/follow_list_controller.dart';

const double _gutter = 20;

/// Tấm "Người theo dõi", "Đang theo dõi" (RD-36i). Trả về `accountId` của người vừa chạm, `null` là đóng tấm.
Future<String?> showFollowersSheet(BuildContext context, {required String accountId, required FollowListKind kind}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppOverlay.transparent,
      elevation: 0,
      builder: (_) => FollowersSheet(accountId: accountId, kind: kind),
    );

class FollowersSheet extends ConsumerWidget {
  const FollowersSheet({super.key, required this.accountId, required this.kind});

  final String accountId;
  final FollowListKind kind;

  bool get _following => kind == FollowListKind.following;

  /// Lỗi báo trên tấm; tấm đã đóng thì báo ở màn đang xem.
  Future<void> _toggle(BuildContext context, FollowListController controller, String id, bool following) async {
    final root = rootMessengerOf(context);
    final failure = await controller.setFollowing(id, following);
    if (failure != null) showCommunityFailure(root, failure);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `ScaffoldMessenger` riêng, nếu không câu lỗi nằm ở màn dưới, sau lớp mờ.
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
                      padding: const EdgeInsets.fromLTRB(_gutter, AppSpace.s3, AppSpace.s2, AppSpace.s1),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                _following ? L10n.meFollowingTitle : L10n.meFollowersTitle,
                                style: AppTypography.titleMd,
                              ),
                            ),
                          ),
                          AppIconButton(
                            icon: AppIcons.x,
                            label: context.l10n.communityClose,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                    Flexible(child: _content(context, ref)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref) {
    final provider = followListControllerProvider((accountId: accountId, kind: kind));
    final list = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpace.s4;
    if (list.isLoading) return const StateView.loading();
    if (list.error case final error?) {
      // `StateView` chiếm hết chỗ được cho nên giới hạn chiều cao; chữ lớn thì cuộn bên trong.
      return Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: SizedBox(height: 320, child: StateView.failure(error, onRetry: controller.retry)),
      );
    }
    final state = list.requireValue;
    final people = state.people;
    if (people.isEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(_gutter, AppSpace.s2, _gutter, bottom),
        child: Text(
          _following ? L10n.meNoFollowing : L10n.meNoFollowers,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
      );
    }
    final interactions = ref.watch(communityInteractionsProvider);
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.only(bottom: bottom),
      itemCount: people.length + (state.hasMore ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == people.length) {
          if (state.moreFailure case final failure?) return _MoreFailed(failure: failure, onRetry: controller.loadMore);
          // Đổi khoá khi số người đổi, để vòng chờ đang hiện sẵn vẫn gọi trang tiếp.
          return _LoadMore(key: ValueKey(people.length), onShown: controller.loadMore);
        }
        final person = people[i];
        final on = interactions.isFollowing(person.accountId, fallback: person.isFollowing);
        return _PersonRow(
          key: ValueKey(person.accountId),
          person: person,
          action: on ? L10n.meFollowingLabel : (_following ? L10n.meFollow : L10n.meFollowAgain),
          isFollowing: on,
          onOpen: () => Navigator.of(context).pop(person.accountId),
          onToggle: () => _toggle(context, controller, person.accountId, !on),
        );
      },
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    super.key,
    required this.person,
    required this.action,
    required this.isFollowing,
    required this.onOpen,
    required this.onToggle,
  });

  final AuthorRef person;
  final String action;
  final bool isFollowing;
  final VoidCallback onOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Container(
        // Đủ chỗ cho nút hai dòng, để đổi nhãn không làm hàng cao thấp khác đi.
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.only(right: _gutter),
        child: Row(
          children: [
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  button: true,
                  child: InkWell(
                    onTap: onOpen,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(_gutter, AppSpace.s2, AppSpace.s3, AppSpace.s2),
                      child: Row(
                        children: [
                          CommunityAvatar(name: person.displayName, photo: person.avatar, size: 44),
                          const SizedBox(width: AppSpace.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  person.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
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
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Cỡ chữ lớn thì nhãn nút xuống dòng, không đẩy tên ra ngoài khung.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width / 2),
              child: Semantics(
                button: true,
                label: '$action ${person.displayName}',
                onTap: onToggle,
                excludeSemantics: true,
                child: AppButton(
                  label: action,
                  variant: isFollowing ? AppButtonVariant.tonal : AppButtonVariant.primary,
                  onPressed: onToggle,
                ),
              ),
            ),
          ],
        ),
      );
}

/// Trang sau đọc lỗi: phần đã có vẫn ở trên.
class _MoreFailed extends StatelessWidget {
  const _MoreFailed({required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpace.s4),
        child: Column(
          children: [
            Text(
              failure is OfflineFailure
                  ? context.l10n.stateOfflineMessage
                  : failure.displayMessage ?? context.l10n.stateErrorMessage,
              textAlign: TextAlign.center,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s2),
            AppButton(label: context.l10n.stateRetry, variant: AppButtonVariant.text, onPressed: onRetry),
          ],
        ),
      );
}

/// Vòng chờ cuối danh sách: hiện ra là tải trang sau.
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
