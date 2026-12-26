import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import 'rd19_data.dart';
import 'rd19_tour_detail.dart';

enum Rd19ResultKind { addToCalendar, viewInCalendar, provider }

class Rd19Result {
  const Rd19Result({
    required this.kind,
    required this.tour,
    this.dayIndex,
  });

  final Rd19ResultKind kind;
  final Rd19Tour tour;
  final int? dayIndex;
}

Future<Rd19Result?> showRd19ToursSheet(
  BuildContext context, {
  required String city,
  required Set<String> inTripNames,
  required int Function(String name) dayOf,
}) {
  return showAppSheet<Rd19Result>(
    context: context,
    child: Rd19ToursScreen(
      city: city,
      inTripNames: inTripNames,
      dayOf: dayOf,
    ),
  );
}

class Rd19ToursScreen extends StatefulWidget {
  const Rd19ToursScreen({
    super.key,
    required this.city,
    required this.inTripNames,
    required this.dayOf,
  });

  final String city;
  final Set<String> inTripNames;
  final int Function(String name) dayOf;

  @override
  State<Rd19ToursScreen> createState() => _Rd19ToursScreenState();
}

class _Rd19ToursScreenState extends State<Rd19ToursScreen> {
  String? _openingTour;

  List<Rd19Tour> get _tours => Rd19Data.tours(widget.city);

  Future<void> _openTour(Rd19Tour tour) async {
    if (_openingTour != null) return;
    setState(() => _openingTour = tour.name);
    final result = await showRd19TourSheet(
      context,
      tour: tour,
      city: widget.city,
      dayIndex: widget.inTripNames.contains(tour.name) ? widget.dayOf(tour.name) : null,
      fromList: true,
    );
    if (!mounted) return;
    setState(() => _openingTour = null);
    if (result != null) {
      Navigator.pop(context, result);
    }
  }

  Future<void> _quickAdd(Rd19Tour tour) async {
    if (_openingTour != null) return;
    setState(() => _openingTour = tour.name);
    Navigator.pop(context, Rd19Result(kind: Rd19ResultKind.addToCalendar, tour: tour));
  }

  @override
  Widget build(BuildContext context) {
    final tours = _tours;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.s2,
              MediaQuery.paddingOf(context).top + AppSpace.s5,
              AppSpace.s4,
              AppSpace.s2,
            ),
            child: Row(
              children: [
                AppIconButton(
                  icon: Icons.arrow_back,
                  label: L10n.back,
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: AppSpace.s1),
                Expanded(
                  child: Text(
                    '${L10n.rd19ToursAround} ${widget.city}',
                    style: AppTypography.titleLg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s1, AppSpace.s4, AppSpace.s6),
              children: [
                for (final tour in tours) _tourCard(tour: tour, onOpen: () => _openTour(tour), onQuickAdd: () => _quickAdd(tour)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tourCard({
    required Rd19Tour tour,
    required VoidCallback onOpen,
    required VoidCallback onQuickAdd,
  }) {
    final day = widget.inTripNames.contains(tour.name) ? widget.dayOf(tour.name) : -1;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s5),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: AppOverlay.transparent,
            child: InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: PlaceImage(name: tour.photo, height: 196, width: double.infinity),
                  ),
                  const SizedBox(height: AppSpace.s3),
                  Text(
                    tour.name,
                    style: AppTypography.subtitle.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpace.s1),
                  Wrap(
                    spacing: AppSpace.s3,
                    runSpacing: AppSpace.s1,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Rating(rating: tour.rating, reviews: tour.reviews),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: AppSpace.s1),
                          Text(tour.lengthText, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s1),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: money(tour.price),
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: L10n.rd19PerGuest,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: AppSpace.s3,
            top: AppSpace.s3,
            child: day < 0
                ? Semantics(
                    button: true,
                    label: L10n.rd19AddToCalendarLabel(tour.name),
                    child: Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      elevation: AppElevation.card,
                      child: InkWell(
                        onTap: onQuickAdd,
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          width: AppSize.touchMin,
                          height: AppSize.touchMin,
                          child: Icon(Icons.add, color: AppColors.primary),
                        ),
                      ),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: AppSpace.s2),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppShadows.card,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, size: 16, color: AppColors.primary),
                        const SizedBox(width: 5),
                        Text(
                          L10n.rd19DayBadge(day + 1),
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating({required this.rating, required this.reviews});

  final double rating;
  final String reviews;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 16, color: AppColors.warning),
          const SizedBox(width: 4),
          Text(
            '$rating ($reviews)',
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        ],
      );
}
