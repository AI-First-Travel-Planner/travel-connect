import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/community/state/community_interactions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/search_models.dart';
import '../../state/search_controller.dart';

/// Cạnh ô ảnh của một dòng; ảnh đại diện nhỏ hơn.
const double searchThumbSize = 76;
const double _avatarSize = 52;

const _rowPadding = EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1, vertical: AppSpace.s3);

/// Một dòng kết quả RD-04. Người dùng có thêm nút Theo dõi ngay trên dòng.
class SearchHitRow extends StatelessWidget {
  const SearchHitRow({super.key, required this.hit, required this.onOpen});

  final SearchHit hit;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    if (hit.type == SearchType.person) return _PersonRow(hit: hit, onOpen: onOpen);
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: _rowPadding,
        child: Row(
          children: [
            ExcludeSemantics(child: _Thumb(type: hit.type, image: hit.image)),
            const SizedBox(width: AppSpace.s3),
            Expanded(child: _Lines(hit: hit)),
            const SizedBox(width: AppSpace.s2),
            Icon(AppIcons.caretRight, size: 20, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines({required this.hit});

  final SearchHit hit;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hit.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
          ),
          if (hit.subtitle case final subtitle?)
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
        ],
      );
}

/// Ảnh của kết quả; chưa có ảnh thì hiện icon theo loại.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.type, required this.image});

  final SearchType type;
  final CommunityPhoto? image;

  @override
  Widget build(BuildContext context) {
    final photo = image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox.square(
        dimension: searchThumbSize,
        child: photo != null
            ? CommunityImage(photo: photo)
            : ColoredBox(
                color: AppColors.surfaceVariant,
                child: Icon(
                  switch (type) {
                    SearchType.person => AppIcons.navMe,
                    SearchType.post => AppIcons.camera,
                    SearchType.tripPost => AppIcons.mapTrifold,
                    SearchType.place => AppIcons.mapPin,
                    SearchType.lodging => AppIcons.bed,
                    SearchType.tour => AppIcons.ticket,
                    SearchType.event => AppIcons.calendar,
                  },
                  color: AppColors.primary,
                ),
              ),
      ),
    );
  }
}

class _PersonRow extends ConsumerWidget {
  const _PersonRow({required this.hit, required this.onOpen});

  final SearchHit hit;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMe = hit.id == ref.watch(searchMyAccountIdProvider);
    final following = ref.watch(
      communityInteractionsProvider
          .select((s) => s.isFollowing(hit.id, fallback: hit.author?.isFollowing ?? false)),
    );
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: _rowPadding.copyWith(right: AppSpace.s2),
              child: Row(
                children: [
                  CommunityAvatar(name: hit.title, photo: hit.image ?? hit.author?.avatar, size: _avatarSize),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(child: _Lines(hit: hit)),
                ],
              ),
            ),
          ),
        ),
        if (!isMe)
          Padding(
            padding: const EdgeInsets.only(right: AppSpace.s4),
            child: Semantics(
              container: true,
              button: true,
              label: following
                  ? context.l10n.searchFollowingPerson(hit.title)
                  : context.l10n.searchFollowPerson(hit.title),
              onTap: () => _follow(context, ref, !following),
              excludeSemantics: true,
              // Chữ hệ thống lớn thì nhãn xuống dòng trong nút, không lấn hết chỗ của ảnh và tên.
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.45),
                child: AppButton(
                  label: following ? context.l10n.communityFollowing : context.l10n.communityFollow,
                  variant: following ? AppButtonVariant.tonal : AppButtonVariant.primary,
                  onPressed: () => _follow(context, ref, !following),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _follow(BuildContext context, WidgetRef ref, bool value) async {
    final failure = await ref.read(communityInteractionsProvider.notifier).setFollowing(hit.id, value);
    if (failure != null && context.mounted) showCommunitySnack(context, communityFailureText(context, failure));
  }
}
