import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/trip_photo.dart';
import '../../../../core/shared/community/state/feed_controller.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'explore_map_sheet.dart';
import 'explore_place_card.dart';

const double _thumb = 72;

/// Lớp Lịch trình (RD-02h): lưới chuyến công khai có đi qua thành phố đang xem.
class ExploreTripGrid extends StatelessWidget {
  const ExploreTripGrid({super.key, required this.title, required this.trips, required this.onTrip, required this.footer});

  final String title;
  final List<SharedTripSummary> trips;
  final ValueChanged<SharedTripSummary> onTrip;
  final Widget footer;

  @override
  Widget build(BuildContext context) =>
      ExploreCardGrid(title: title, count: trips.length, card: (i) => _card(context, trips[i]), footer: footer);

  Widget _card(BuildContext context, SharedTripSummary trip) {
    final l10n = context.l10n;
    final style = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    return LayoutBuilder(
      builder: (context, box) => TripCover(
        trip: trip,
        size: Size(box.maxWidth, ExploreCard.imageHeight),
        radius: AppRadius.md,
        builder: (context, cover) => ExploreCard(
          key: ValueKey('explore-trip-${trip.id}'),
          image: cover ?? const ExploreCardFrame(icon: AppIcons.mapTrifold),
          title: _title(context, trip),
          onTap: () => onTrip(trip),
          details: [
            Text(
              [
                l10n.postCardDays(trip.dayCount),
                if (trip.travelerCount case final people?) l10n.postCardPeople(people),
              ].join(' · '),
              style: style,
            ),
            Text(trip.author.displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
          ],
        ),
      ),
    );
  }
}

/// Lớp Bạn bè: chuyến của người mình theo dõi ở thành phố đang xem, mỗi chuyến một dòng.
class ExploreFriendList extends StatelessWidget {
  const ExploreFriendList({
    super.key,
    required this.city,
    required this.trips,
    required this.isComplete,
    required this.onTrip,
    required this.footer,
  });

  final String city;
  final List<SharedTripSummary> trips;

  /// Đã tải hết. Chưa hết thì không ghi số: tổng của máy chủ đếm cả bài check-in, không phải số lịch trình.
  final bool isComplete;
  final ValueChanged<SharedTripSummary> onTrip;
  final Widget footer;

  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: const EdgeInsets.only(bottom: AppSpace.s4),
    itemCount: trips.length + 2,
    itemBuilder: (context, i) {
      if (i == 0) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s2),
          child: ExploreSheetTitle(
            context.l10n.exploreMapFriends(city),
            note: isComplete ? context.l10n.exploreMapFriendsCount(trips.length) : null,
          ),
        );
      }
      return i > trips.length ? footer : _row(context, trips[i - 1]);
    },
  );

  Widget _row(BuildContext context, SharedTripSummary trip) {
    final at = trip.publishedAt.toLocal();
    final date = at.year == DateTime.now().year ? dayMonth(at) : '${dayMonth(at)}, ${at.year}';
    final when = context.l10n.postCardWhenAt(clock(at.hour * 60 + at.minute), date);
    return Semantics(
      key: ValueKey('explore-trip-${trip.id}'),
      button: true,
      child: InkWell(
        onTap: () => onTrip(trip),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s2),
          child: Row(
            children: [
              TripCover(
                trip: trip,
                size: const Size.square(_thumb),
                radius: AppRadius.md,
                builder: (_, cover) =>
                    cover ??
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: const SizedBox.square(
                        dimension: _thumb,
                        child: ExploreCardFrame(icon: AppIcons.mapTrifold),
                      ),
                    ),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _title(context, trip),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                    ),
                    Text(
                      '${trip.author.displayName} · $when',
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Icon(AppIcons.caretRight, size: 18, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

String _title(BuildContext context, SharedTripSummary trip) =>
    trip.title.isEmpty ? context.l10n.notDetermined : trip.title;

/// Cuối danh sách: cuộn tới là tải trang tiếp; tải hỏng thì giữ phần đã có, chờ bấm Thử lại. Trang chỉ có bài check-in
/// không thêm dòng nào nên phần cuối vẫn trong tầm nhìn và tự tải tiếp.
class ExploreTripsFooter extends StatelessWidget {
  const ExploreTripsFooter({super.key, required this.feed, required this.onLoadMore});

  final FeedState feed;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (feed.moreFailure != null) {
      return Column(
        children: [
          Text(
            context.l10n.exploreMoreFailed,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
          AppButton(label: context.l10n.stateRetry, variant: AppButtonVariant.text, onPressed: onLoadMore),
        ],
      );
    }
    if (feed.items.length >= feed.total) return const SizedBox.shrink();
    if (!feed.loadingMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onLoadMore();
      });
    }
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpace.s3),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
