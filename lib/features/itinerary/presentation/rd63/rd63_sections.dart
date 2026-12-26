import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/format.dart';
import '../../data/itinerary_mock_data.dart';
import 'rd63_editor.dart';

/// Các dải gợi ý phía dưới lịch: Chưa xếp giờ, Dự phòng, Mọi người hay đến,
/// Điểm đến quanh, Quán ăn quanh, Tour, Lịch trình mọi người đã đi.
class Rd63Sections extends StatelessWidget {
  const Rd63Sections({
    super.key,
    required this.editor,
    required this.dayIndex,
    required this.onPutIdea,
    required this.onUseSpare,
    required this.onAddSuggestion,
    required this.onSeeAll,
    this.onOpenTour,
  });

  final ItineraryEditor editor;
  final int dayIndex;
  final ValueChanged<int> onPutIdea;
  final ValueChanged<int> onUseSpare;
  final ValueChanged<Rd63Suggestion> onAddSuggestion;
  final ValueChanged<String> onSeeAll;
  final ValueChanged<String>? onOpenTour;

  @override
  Widget build(BuildContext context) {
    final city = editor.city;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (editor.ideas.isNotEmpty) ...[
          _looseTitle(L10n.unplaced),
          for (var i = 0; i < editor.ideas.length; i++)
            _looseRow(name: editor.ideas[i], onTap: () => onPutIdea(i)),
        ],
        if (editor.spare.isNotEmpty) ...[
          _looseTitle(L10n.spare),
          for (var i = 0; i < editor.spare.length; i++)
            _looseRow(name: editor.spare[i], onTap: () => onUseSpare(i)),
        ],
        _rail(
          title: L10n.popular,
          sub: L10n.popularSub,
          seeAll: L10n.popular,
          cards: [
            for (final p in ItineraryMockData.hotPlaces(city))
              Rd63Suggestion(name: p.name, photo: p.photo, rating: p.rating, reviews: p.reviews, distance: p.distance, address: p.address, group: 'hot'),
          ],
        ),
        _rail(
          title: '${L10n.nearby} $city',
          sub: L10n.nearbySub,
          seeAll: L10n.nearby,
          cards: [
            for (final p in ItineraryMockData.nearPlaces(city))
              Rd63Suggestion(name: p.name, photo: p.photo, rating: p.rating, reviews: p.reviews, distance: p.distance, address: p.address, group: 'near'),
          ],
        ),
        _rail(
          title: '${L10n.eatNearby} $city',
          sub: L10n.eatNearbySub,
          seeAll: L10n.eatNearby,
          cards: [
            for (final p in ItineraryMockData.eatPlaces(city))
              Rd63Suggestion(name: p.name, photo: p.photo, rating: p.rating, reviews: p.reviews, distance: p.distance, address: p.address, group: 'eats'),
          ],
        ),
        if (ItineraryMockData.tourCards(city).isNotEmpty) ...[
          _headingWithAction(title: '${L10n.toursAround} $city', sub: '', seeAll: L10n.toursSeeAll),
          SizedBox(
            height: 184,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s2),
              itemCount: ItineraryMockData.tourCards(city).length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
              itemBuilder: (_, i) {
                final t = ItineraryMockData.tourCards(city)[i];
                return _placeCard(
                  Rd63Suggestion(
                    name: t.name,
                    photo: t.photo,
                    rating: t.rating,
                    reviews: t.reviews,
                    distance: money(t.price),
                    address: '',
                    group: 'tour',
                  ),
                  onOpen: onOpenTour == null ? null : () => onOpenTour!(t.name),
                );
              },
            ),
          ),
        ],
        if (ItineraryMockData.trips(city).isNotEmpty) ...[
          _headingWithAction(title: '${L10n.sharedTripsTitle} $city', sub: L10n.sharedTripsSub, seeAll: L10n.sharedTripsSeeAll),
          SizedBox(
            height: 244,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s2),
              itemCount: ItineraryMockData.trips(city).length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
              itemBuilder: (_, i) => _sharedTripCard(ItineraryMockData.trips(city)[i]),
            ),
          ),
        ],
        const SizedBox(height: AppSpace.s6),
      ],
    );
  }

  Widget _looseTitle(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s1),
        child: Text(title, style: AppTypography.titleSm),
      );

  Widget _looseRow({required String name, required VoidCallback onTap}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s1),
        child: Row(
          children: [
            Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.body)),
            AppButton(label: L10n.putInPlan, variant: AppButtonVariant.tonal, onPressed: onTap),
          ],
        ),
      );

  Widget _rail({
    required String title,
    required String sub,
    required String seeAll,
    required List<Rd63Suggestion> cards,
  }) {
    if (cards.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _headingWithAction(title: title, sub: sub, seeAll: seeAll),
        SizedBox(
          height: 184,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s2),
            itemCount: cards.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
            itemBuilder: (_, i) => _placeCard(cards[i]),
          ),
        ),
      ],
    );
  }

  Widget _headingWithAction({required String title, required String sub, required String seeAll}) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s2, AppSpace.s1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleSm),
                  if (sub.isNotEmpty)
                    Text(sub, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            AppButton(label: L10n.seeAll, variant: AppButtonVariant.text, onPressed: () => onSeeAll(seeAll)),
          ],
        ),
      );

  Widget _placeCard(Rd63Suggestion card, {VoidCallback? onOpen}) => SizedBox(
        width: 150,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: onOpen,
                  behavior: onOpen == null ? HitTestBehavior.deferToChild : HitTestBehavior.opaque,
                  child: PlaceImage(name: card.photo, width: 150, height: 96, borderRadius: AppRadius.lg),
                ),
                const SizedBox(height: AppSpace.s2),
                Text(card.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Text('${card.rating.toStringAsFixed(1)} ★ · ${card.distance}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                Text(card.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.micro.copyWith(color: AppColors.textMuted)),
              ],
            ),
            Positioned(
              right: -4,
              top: -4,
              child: Semantics(
                button: true,
                label: '${L10n.addPlaceToDay} ${card.name}',
                child: InkWell(
                  onTap: () => onAddSuggestion(card),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: AppSize.touchMin,
                    height: AppSize.touchMin,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.card,
                    ),
                    child: Icon(Icons.add, size: 18, color: AppColors.primary),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _sharedTripCard(SharedTripCard trip) => SizedBox(
        width: 300,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: SizedBox(
                height: 152,
                child: Row(
                  children: [
                    Expanded(flex: 3, child: PlaceImage(name: trip.photos.first, height: 152)),
                    const SizedBox(width: 4),
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          if (trip.photos.length > 1)
                            Expanded(child: PlaceImage(name: trip.photos[1], height: 74))
                          else
                            const Expanded(child: SizedBox()),
                          const SizedBox(height: 4),
                          if (trip.photos.length > 2)
                            Expanded(
                              child: Stack(
                                children: [
                                  PlaceImage(name: trip.photos[2], height: 74),
                                  if (trip.photos.length > 3)
                                    Positioned.fill(
                                      child: Container(
                                        color: AppOverlay.bar,
                                        alignment: Alignment.center,
                                        child: Text('+${trip.photos.length - 3}', style: AppTypography.titleMd.copyWith(color: AppColors.onPrimary)),
                                      ),
                                    ),
                                ],
                              ),
                            )
                          else
                            const Expanded(child: SizedBox()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s2),
            Text(trip.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            Text('${trip.days} ${L10n.dayN} · ${trip.people} ${L10n.peopleShort}', style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
            Text('${trip.initials} ${trip.who} ${L10n.sharedBy} · ${trip.when}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.captionSm.copyWith(color: AppColors.textMuted)),
          ],
        ),
      );
}

class Rd63Suggestion {
  const Rd63Suggestion({
    required this.name,
    required this.photo,
    required this.rating,
    required this.reviews,
    required this.distance,
    required this.address,
    required this.group,
  });

  final String name;
  final String photo;
  final double rating;
  final String reviews;
  final String distance;
  final String address;
  final String group;

  String get caption => '$rating ★ · $distance';
}
