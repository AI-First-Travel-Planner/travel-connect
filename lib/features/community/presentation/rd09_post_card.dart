import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/place_image.dart';
import '../data/rd09_data.dart';
import 'rd09_style.dart';
import 'rd50/rd50_widgets.dart';

class Rd09PostCard extends StatelessWidget {
  const Rd09PostCard({
    super.key,
    required this.post,
    required this.commentCount,
    required this.liked,
    required this.saved,
    required this.onOpen,
    required this.onLike,
    required this.onComment,
    required this.onSend,
    required this.onSave,
    required this.onPlace,
    required this.onMore,
    required this.onAuthor,
  });

  final Rd09Post post;
  final int commentCount;
  final bool liked;
  final bool saved;
  final VoidCallback onOpen;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onSend;
  final VoidCallback onSave;
  final VoidCallback onPlace;
  final VoidCallback onMore;
  final VoidCallback onAuthor;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s1, AppSpace.s2),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: post.author.name,
                    onTap: onAuthor,
                    child: GestureDetector(
                      onTap: onAuthor,
                      behavior: HitTestBehavior.opaque,
                      child: Rd09Style.avatar(post.author),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(
                    child: Semantics(
                      button: true,
                      onTap: onAuthor,
                      child: GestureDetector(
                        onTap: onAuthor,
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              post.author.name,
                              style: AppTypography.body.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              post.when,
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onMore,
                    tooltip: '${L10n.rd09Options} ${post.author.name}',
                    icon: Icon(Icons.more_horiz, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: SizedBox(
                  height: 340,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      post.shots.isNotEmpty
                          ? Rd50PhotoView(
                              shot: post.shots.first,
                              placeName: post.place,
                              full: true,
                              constrainFrame: false,
                              showTag: post.shots.first.frame != 0,
                            )
                          : PlacePhoto(name: post.photo),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: AppOverlay.scrim,
                              stops: const [0.0, 0.55, 1.0],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Material(
                          color: AppOverlay.transparent,
                          child: InkWell(
                            onTap: onOpen,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: onPlace,
                                    behavior: HitTestBehavior.opaque,
                                    child: Text(
                                      post.place,
                                      style: AppTypography.titleSm.copyWith(
                                        color: AppColors.onPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(Icons.star, size: 16, color: AppColors.onPrimary),
                                      const SizedBox(width: 4),
                                      Text(
                                        post.rating,
                                        style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          post.reviews,
                                          style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '${post.km} km',
                                        style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: AppSpace.s1, right: AppSpace.s2),
              child: Row(
                children: [
                  Rd09Style.actionButton(
                    icon: liked ? Icons.favorite : Icons.favorite_border,
                    label: L10n.rd09Like,
                    semanticLabel: L10n.rd09Like,
                    onPressed: onLike,
                    selected: liked,
                    count: '${post.likes + (liked ? 1 : 0)}',
                  ),
                  Rd09Style.actionButton(
                    icon: Icons.chat_bubble_outline,
                    label: L10n.rd09Comment,
                    semanticLabel: '${L10n.rd09Comment}, $commentCount',
                    onPressed: onComment,
                    count: '$commentCount',
                  ),
                  Rd09Style.actionButton(
                    icon: Icons.send_outlined,
                    label: L10n.rd09SendFriend,
                    semanticLabel: L10n.rd09SendFriend,
                    onPressed: onSend,
                  ),
                  const Spacer(),
                  Rd09Style.actionButton(
                    icon: saved ? Icons.bookmark : Icons.bookmark_border,
                    label: L10n.rd09Save,
                    semanticLabel: L10n.rd09Save,
                    onPressed: onSave,
                    selected: saved,
                    selectedColorIsError: false,
                  ),
                ],
              ),
            ),
            if (post.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s2),
                child: Text(
                  post.text,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                ),
              ),
          ],
        ),
      );
}
