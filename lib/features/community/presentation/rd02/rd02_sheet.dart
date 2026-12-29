import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart' show dateRange;
import '../../../../core/widgets/app_mascot.dart';
import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd02_data.dart';
import '../../data/rd04_data.dart';
import '../../data/rd25_data.dart';
import 'rd02_widgets.dart';

class Rd02Sheet extends StatelessWidget {
  const Rd02Sheet({
    super.key,
    required this.state,
    required this.ongoingTrip,
    required this.onAiPlan,
    required this.onOngoingTrip,
    required this.onFindFriends,
    required this.onPost,
    required this.onEvent,
    required this.onPlace,
    required this.onTour,
    required this.onTrip,
    required this.onSave,
    required this.onLayer,
    required this.onFilter,
  });

  final Rd02State state;
  final Trip? ongoingTrip;
  final VoidCallback onAiPlan;
  final VoidCallback onOngoingTrip;
  final VoidCallback onFindFriends;
  final ValueChanged<String> onPost;
  final ValueChanged<Rd04Event> onEvent;
  final ValueChanged<Rd02Spot> onPlace;
  final ValueChanged<Rd02Tour> onTour;
  final ValueChanged<Rd02TripCard> onTrip;
  final ValueChanged<String> onSave;
  final ValueChanged<int> onLayer;
  final ValueChanged<int> onFilter;

  bool _saved(String name) => state.saved.contains(name);

  @override
  Widget build(BuildContext context) {
    return switch (state.layer) {
      0 => _suggested(context),
      1 => _friends(context),
      2 => _events(context),
      3 || 4 => _places(context, eat: state.layer == 4),
      5 => _tours(context),
      _ => _trips(context),
    };
  }

  Widget _suggested(BuildContext context) {
    final city = state.city;
    final trip = ongoingTrip;
    final top = <Rd02Spot>[
      ...Rd02Data.spots(city, eat: false),
      ...Rd02Data.spots(city, eat: true),
    ].where((x) => x.photo != null && x.photo!.isNotEmpty).take(6).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (trip != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
            child: Material(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: onOngoingTrip,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.s3),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: SizedBox(
                          width: 52,
                          height: 52,
                          child: trip.destinations.isNotEmpty
                              ? PlaceImage(
                                  name: PlaceImage.keyFor(trip.destinations.first.name),
                                  width: 52,
                                  height: 52,
                                )
                              : ColoredBox(
                                  color: AppColors.surface,
                                  child: Center(
                                    child: Icon(Icons.map, color: AppColors.primary),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              L10n.rd02Ongoing,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              trip.title,
                              style: AppTypography.body.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              dateRange(trip.start, trip.end),
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
            child: Material(
              color: AppColors.warningContainer,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: onAiPlan,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.s3),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Icon(Icons.auto_awesome, color: AppColors.onPrimary),
                      ),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              L10n.rd02AiTrip(city),
                              style: AppTypography.body.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              L10n.rd02AiTripSub,
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Rd02Widgets.sectionTitle(L10n.rd02Morning),
        SizedBox(
          height: AppSize.touchMin + AppSpace.s2,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
            itemCount: Rd02Data.quickChips.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
            itemBuilder: (_, i) {
              final (icon, label, layer) = Rd02Data.quickChips[i];
              return Rd02Widgets.chip(
                icon: icon,
                label: label,
                selected: false,
                onTap: () => onLayer(layer),
              );
            },
          ),
        ),
        if (top.isNotEmpty) ...[
          Rd02Widgets.sectionTitle(
            L10n.rd02Featured(city),
            onTap: () => onLayer(3),
          ),
          SizedBox(
            height: 240,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s4),
              itemCount: top.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
              itemBuilder: (_, i) => Rd02Widgets.spotCard(
                spot: top[i],
                width: 150,
                saved: _saved(top[i].name),
                onTap: () => onPlace(top[i]),
                onSave: () => onSave(top[i].name),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _friends(BuildContext context) {
    final city = state.city;
    final posts = Rd02Data.friendPosts(city, following: true);
    if (!Rd02Data.hasFollowing()) {
      return Rd02Widgets.emptyState(
        mood: MascotMood.hi,
        title: L10n.rd02NoFollowingTitle,
        body: L10n.rd02NoFollowingBody,
        button: L10n.rd02FindFriends,
        buttonIcon: Icons.person_add_alt,
        onButton: onFindFriends,
      );
    }
    if (posts.isEmpty) {
      return Column(
        children: [
          Rd02Widgets.sheetHeading(L10n.rd02FriendsTitle),
          Rd02Widgets.emptyState(
            mood: MascotMood.happy,
            title: L10n.rd02FriendsNoCheckin(city),
            body: L10n.rd02FindMoreFriends,
            button: L10n.rd02FindFriends,
            buttonIcon: Icons.person_add_alt,
            onButton: onFindFriends,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd02Widgets.sheetHeading(
          L10n.rd02FriendsIn(city),
          trailing: L10n.rd02CheckinCount(posts.length),
        ),
        for (final p in posts)
          Material(
            color: AppOverlay.transparent,
            child: InkWell(
              onTap: () => onPost(p.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.s5,
                  vertical: AppSpace.s2,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: SizedBox(
                        width: 76,
                        height: 76,
                        child: PlaceImage(name: p.photo, width: 76, height: 76),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.place,
                            style: AppTypography.body.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${p.author.name} · ${p.when}',
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Rd02Widgets.rating(double.tryParse(p.rating), p.reviews),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _events(BuildContext context) {
    final city = state.city;
    final all = Rd02Data.eventsOf(city);
    if (all.isEmpty) return _noData(context, 'sự kiện');
    final kept = Rd25Data.keep25(
      all.map((e) => e.index).toList(),
      state.filter,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd02Widgets.sheetHeading(
          L10n.rd02EventsIn(city),
          trailing: L10n.rd02EventCount(all.length),
        ),
        Rd02Widgets.filterRow(
          labels: Rd02Data.eventFilterLabels,
          selected: state.filter,
          onTap: onFilter,
        ),
        if (kept.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s6),
            child: Text(
              L10n.rd02EmptyEvents,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
          )
        else
          for (final label in [L10n.rd02OngoingGroup, L10n.rd02UpcomingGroup, L10n.rd02UnknownDateGroup]) ...[
            if (kept.where((i) => Rd02Data.eventStatus(Rd04Data.events[i]) == switch (label) {
              L10n.rd02OngoingGroup => 'on',
              L10n.rd02UpcomingGroup => 'to',
              _ => 'no',
            }).isNotEmpty) ...[
              Rd02Widgets.sectionTitle(label),
              for (final i in kept)
                if (Rd02Data.eventStatus(Rd04Data.events[i]) == switch (label) {
                  L10n.rd02OngoingGroup => 'on',
                  L10n.rd02UpcomingGroup => 'to',
                  _ => 'no',
                })
                  Rd02Widgets.eventRow(event: Rd04Data.events[i], onTap: () => onEvent(Rd04Data.events[i])),
            ],
          ],
      ],
    );
  }

  Widget _places(BuildContext context, {required bool eat}) {
    final city = state.city;
    final all = Rd02Data.spots(city, eat: eat);
    if (all.isEmpty) return _noData(context, eat ? 'quán ăn' : 'nơi tham quan');
    final sorted = List<Rd02Spot>.of(all)..sort((a, b) => state.filter == 0
        ? Rd02Data.numOf(b.reviews).compareTo(Rd02Data.numOf(a.reviews))
        : Rd02Data.kmOf(a.distance).compareTo(Rd02Data.kmOf(b.distance)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd02Widgets.sheetHeading(eat
            ? L10n.rd02FoodAround(city)
            : L10n.rd02SightsAround(city)),
        Rd02Widgets.filterRow(
          labels: Rd02Data.sortLabels,
          selected: state.filter,
          onTap: onFilter,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
          child: LayoutBuilder(
            builder: (_, constraints) {
              final gap = AppSpace.s3;
              final w = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: AppSpace.s5,
                children: [
                  for (final spot in sorted)
                    SizedBox(
                      width: w,
                      child: Rd02Widgets.spotCard(
                        spot: spot,
                        width: double.infinity,
                        saved: _saved(spot.name),
                        onTap: () => onPlace(spot),
                        onSave: () => onSave(spot.name),
                        showAddress: true,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _tours(BuildContext context) {
    final city = state.city;
    final all = Rd02Data.toursOf(city);
    if (all.isEmpty) return _noData(context, 'tour');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd02Widgets.sheetHeading(L10n.rd02ToursIn(city)),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
          child: LayoutBuilder(
            builder: (_, constraints) {
              final gap = AppSpace.s3;
              final w = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: AppSpace.s5,
                children: [
                  for (final tour in all)
                    SizedBox(
                      width: w,
                      child: Rd02Widgets.tourCard(
                        tour: tour,
                        saved: _saved(tour.name),
                        onTap: () => onTour(tour),
                        onSave: () => onSave(tour.name),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _trips(BuildContext context) {
    final city = state.city;
    final all = Rd02Data.tripsOf(city);
    if (all.isEmpty) return _noData(context, 'lịch trình');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd02Widgets.sheetHeading(L10n.rd02TripsIn(city)),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
          child: LayoutBuilder(
            builder: (_, constraints) {
              final gap = AppSpace.s3;
              final w = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: AppSpace.s5,
                children: [
                  for (final card in all)
                    SizedBox(
                      width: w,
                      child: Rd02Widgets.tripCard(
                        card: card,
                        saved: _saved(card.id),
                        onTap: () => onTrip(card),
                        onSave: () => onSave(card.id),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _noData(BuildContext context, String what) => Rd02Widgets.emptyState(
        mood: MascotMood.think,
        title: L10n.rd02NoData(what, state.city),
        body: L10n.rd02NoDataBody,
        button: L10n.rd02AiPlan,
        buttonIcon: Icons.auto_awesome,
        onButton: onAiPlan,
      );
}
