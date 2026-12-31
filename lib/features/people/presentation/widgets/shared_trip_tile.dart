import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/community/presentation/shared_trip_ticket.dart';

/// Chuyến được chia sẻ khi xem khung trên trang một người: người đăng và vé.
class SharedTripTile extends StatelessWidget {
  const SharedTripTile({super.key, required this.trip, required this.onOpen});

  final SharedTripSummary trip;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = trip.publishedAt.toLocal();
    final date = '${'${at.day}'.padLeft(2, '0')}/${'${at.month}'.padLeft(2, '0')}/${at.year}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
            child: Row(
              children: [
                CommunityAvatar(name: trip.author.displayName, photo: trip.author.avatar, size: 44),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.author.displayName, style: AppTypography.titleMd),
                      Text(
                        l10n.personSharedKind(date),
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: SharedTripTicket(trip: trip, onTap: onOpen),
          ),
        ],
      ),
    );
  }
}
