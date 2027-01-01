import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../../core/shared/trip_list/presentation/trip_ticket.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../share/domain/trip_share.dart';

/// Một chuyến của mình khi xem khung ở Trang cá nhân (RD-36): ảnh, tên mình, ai xem được, dưới là vé.
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.author,
    required this.level,
    required this.onOpen,
    required this.onPrivacy,
  });

  final TripSummary trip;
  final AuthorRef author;

  /// `null` khi chưa biết: ẩn mức và nút, không đoán là Riêng tư.
  final ShareLevel? level;
  final VoidCallback onOpen;
  final VoidCallback onPrivacy;

  static (String, IconData) privacyOf(ShareLevel level) => switch (level) {
        ShareLevel.private => (L10n.mePrivate, Icons.lock_outline),
        ShareLevel.link => (L10n.meLinkOnly, Icons.link),
        ShareLevel.public => (L10n.mePublic, Icons.public),
      };

  @override
  Widget build(BuildContext context) {
    final title = trip.title ?? context.l10n.notDetermined;
    final see = level == null ? null : privacyOf(level!);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, AppSpace.s2, 0, AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            // Bằng chiều cao nút mức xem, để thẻ không nhảy khi nút ẩn hiện.
            constraints: const BoxConstraints(minHeight: 48 + AppSpace.s2),
            padding: const EdgeInsets.fromLTRB(16, 0, 4, AppSpace.s2),
            child: Row(
              children: [
                CommunityAvatar(name: author.displayName, photo: author.avatar, size: 44),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        author.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      ),
                      Text(
                        see == null ? L10n.meTripKind : '${L10n.meTripKind} · ${see.$1}',
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (see != null)
                  // Tách khỏi tên và mức xem, để đọc đúng "Ai xem được …".
                  MergeSemantics(
                    child: AppIconButton(
                      icon: see.$2,
                      label: L10n.meWhoSees(title),
                      onPressed: onPrivacy,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: TripTicket(trip: trip, onTap: onOpen),
          ),
        ],
      ),
    );
  }
}

/// Icon ai xem được ở góc ảnh khi xem lưới.
class TripLevelBadge extends StatelessWidget {
  const TripLevelBadge({super.key, required this.level});

  final ShareLevel level;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = TripCard.privacyOf(level);
    return Padding(
      padding: const EdgeInsets.all(AppSpace.s2),
      child: Semantics(
        label: label,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
