import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/shared_trip_ticket.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/widgets/async_state_view.dart';
import '../state/home_shared_trips_controller.dart';

const double _cardWidth = 224;

/// Mục "Lịch trình mọi người đã đi" (RD-01). Không có chuyến của người khác thì ẩn cả mục.
class HomeSharedTrips extends ConsumerWidget {
  const HomeSharedTrips({super.key, required this.value});

  final AsyncValue<List<SharedTripPost>> value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Chỉ cần trạng thái ẩn, chặn khi đã có bài để lọc.
    final interactions = (value.value?.isNotEmpty ?? false) ? ref.watch(communityInteractionsProvider) : null;
    final shown = value.whenData((posts) => [for (final post in posts) if (interactions!.isVisible(post)) post]);
    if (shown.hasValue && !shown.hasError && shown.requireValue.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(context.l10n.homeSharedTrips, style: AppTypography.titleSm),
        ),
        AsyncStateView<List<SharedTripPost>>(
          value: shown,
          isEmpty: (_) => false,
          onRetry: () => ref.invalidate(homeSharedTripsProvider),
          // Không đặt chiều cao cứng: chữ 130% thì thẻ cao theo nội dung.
          data: (posts) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.s3,
                children: [for (final post in posts) _SharedTripCard(trip: post.trip)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SharedTripCard extends ConsumerWidget {
  const _SharedTripCard({required this.trip});

  final SharedTripSummary trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open({bool use = false}) =>
        ref.read(communityNavigatorProvider).openSharedTrip(context, trip.id, use: use);
    return SizedBox(
      width: _cardWidth,
      child: SharedTripTicketTile(
        trip: trip,
        onTap: open,
        footerHasButton: true,
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.s3,
          children: [
            TicketAuthor(author: trip.author),
            OutlinedButton(
              onPressed: () => open(use: true),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSize.touchMin),
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
              ),
              child: Text(context.l10n.sharedTripUse),
            ),
          ],
        ),
      ),
    );
  }
}
