import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/place_image.dart';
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
    // "Mọi người": bỏ chuyến của mình, bài hoặc người vừa ẩn, chặn trong phiên.
    final shown = value.whenData(
      (posts) => [for (final post in posts) if (!post.isMine && interactions!.isVisible(post)) post],
    );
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
    final l10n = context.l10n;
    void open({bool use = false}) =>
        ref.read(communityNavigatorProvider).openSharedTrip(context, trip.id, use: use);
    return SizedBox(
      width: _cardWidth,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PlaceImage(name: PlaceImage.keyFor(trip.destinationNames.firstOrNull ?? ''), height: 112),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.title.isEmpty ? l10n.notDetermined : trip.title,
                      style: AppTypography.titleMd,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${l10n.postCardDays(trip.dayCount)} · ${l10n.postCardStops(trip.activityCount)}',
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpace.s2),
                    Row(
                      children: [
                        CommunityAvatar(name: trip.author.displayName, photo: trip.author.avatar, size: 24),
                        const SizedBox(width: AppSpace.s2),
                        Expanded(
                          child: Text(
                            trip.author.displayName,
                            style: AppTypography.bodySm,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: OutlinedButton(
                  onPressed: () => open(use: true),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  child: Text(l10n.sharedTripUse),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
