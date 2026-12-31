import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/explore_layers.dart';
import 'explore_map_sheet.dart';
import 'explore_place_card.dart';

const double _thumb = 88;

Widget _image(CommunityPhoto? photo, IconData icon) => switch (photo) {
  final photo? => ExcludeSemantics(child: CommunityImage(photo: photo)),
  null => ExploreCardFrame(icon: icon),
};

/// Lớp Sự kiện: chip lọc và ba nhóm theo thời gian (RD-25 mục "Danh sách theo thời gian").
class ExploreEventList extends StatelessWidget {
  const ExploreEventList({
    super.key,
    required this.city,
    required this.total,
    required this.events,
    required this.filter,
    required this.now,
    required this.onFilter,
    required this.onEvent,
  });

  final String city;

  /// Số sự kiện của thành phố, không theo chip.
  final int total;

  /// Đã lọc theo [filter], gần nhất trước.
  final List<ExploreEvent> events;
  final ExploreEventFilter filter;
  final DateTime now;
  final ValueChanged<ExploreEventFilter> onFilter;
  final ValueChanged<ExploreEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gutter = EdgeInsets.symmetric(horizontal: AppSize.layoutGutter);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s4),
      children: [
        Padding(
          padding: gutter,
          child: ExploreSheetTitle(
            l10n.exploreMapAt(l10n.exploreMapLayerEvents, city),
            note: l10n.exploreMapEventCount(total),
          ),
        ),
        const SizedBox(height: AppSpace.s2),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: gutter,
          child: Row(
            children: [
              for (final value in ExploreEventFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpace.s2),
                  child: AppChip(
                    label: _filterName(l10n, value),
                    selected: value == filter,
                    onPressed: () => onFilter(value),
                  ),
                ),
            ],
          ),
        ),
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSize.layoutGutter),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.exploreMapEventNone,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ),
        for (final group in ExploreEventGroup.values) ..._group(l10n, group),
      ],
    );
  }

  List<Widget> _group(AppLocalizations l10n, ExploreEventGroup group) {
    final rows = [
      for (final event in events)
        if (eventGroup(event, now) == group) event,
    ];
    if (rows.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, AppSpace.s1),
        child: ExploreSheetTitle(switch (group) {
          ExploreEventGroup.ongoing => l10n.exploreMapEventOngoing,
          ExploreEventGroup.upcoming => l10n.exploreMapEventUpcoming,
          ExploreEventGroup.undated => l10n.exploreMapEventUndated,
        }),
      ),
      for (final event in rows)
        _EventRow(
          key: ValueKey('explore-event-${event.id}'),
          event: event,
          city: city,
          when: _eventWhen(l10n, event, now),
          onTap: () => onEvent(event),
        ),
    ];
  }
}

String _filterName(AppLocalizations l10n, ExploreEventFilter filter) => switch (filter) {
  ExploreEventFilter.all => l10n.exploreMapEventAll,
  ExploreEventFilter.today => l10n.exploreMapToday,
  ExploreEventFilter.weekend => l10n.exploreMapEventWeekend,
  ExploreEventFilter.month => l10n.exploreMapEventMonth,
};

/// "Hôm nay 30/12, 21:00", "25/12 – 9/3/2027"; giờ chưa có thì ghi rõ. Chưa rõ ngày thì tên nhóm đã nói, chỉ còn giờ.
String _eventWhen(AppLocalizations l10n, ExploreEvent event, DateTime now) {
  final time = switch (event.startMinutes) {
    final start? => clock(start),
    null => event.isAllDay ? null : l10n.exploreMapEventTimeUnknown,
  };
  final next = event.nextDay(now);
  if (next == null) return time ?? l10n.exploreMapEventTimeUnknown;
  final String day;
  if (event.run case (:final from, :final to)?) {
    day = dateRange(from, to);
  } else {
    final name = switch (next.difference(dayOf(now)).inDays) {
      0 => l10n.exploreMapToday,
      1 => l10n.exploreMapTomorrow,
      _ => weekdayLong(next),
    };
    day = '$name ${dm(next)}';
  }
  if (time == null) return day;
  return event.startMinutes == null ? '$day · $time' : '$day, $time';
}

class _EventRow extends StatelessWidget {
  const _EventRow({super.key, required this.event, required this.city, required this.when, required this.onTap});

  final ExploreEvent event;
  final String city;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final isFree = event.priceVnd == 0;
    final ticket = switch (event.priceVnd) {
      null => l10n.exploreMapEventTicketUnknown,
      0 => l10n.exploreMapEventFree,
      final price => money(price),
    };
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox.square(dimension: _thumb, child: _image(event.photo, AppIcons.confetti)),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                    ),
                    Text(
                      '$ticket · ${event.kind}',
                      style: isFree ? style.copyWith(color: AppColors.success, fontWeight: FontWeight.w600) : style,
                    ),
                    Text(when, style: style),
                    Text('${event.venue}, $city', style: style),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lớp Tour & vé (RD-02g): chỉ để xem, app không đặt tour.
class ExploreTourGrid extends StatelessWidget {
  const ExploreTourGrid({super.key, required this.title, required this.tours, required this.onTour});

  final String title;
  final List<ExploreTour> tours;
  final ValueChanged<ExploreTour> onTour;

  @override
  Widget build(BuildContext context) =>
      ExploreCardGrid(title: title, count: tours.length, card: (i) => _card(context, tours[i]));

  Widget _card(BuildContext context, ExploreTour tour) {
    final price = tour.priceVnd;
    return ExploreCard(
      key: ValueKey('explore-tour-${tour.id}'),
      image: _image(tour.photo, AppIcons.ticket),
      title: tour.name,
      onTap: () => onTour(tour),
      details: [
        if (price == null)
          Text(
            context.l10n.exploreMapPriceUnknown,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          )
        else
          Text(
            money(price),
            style: AppTypography.bodySm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
          ),
        ExploreRating(rating: tour.rating, count: tour.ratingCount),
      ],
    );
  }
}
