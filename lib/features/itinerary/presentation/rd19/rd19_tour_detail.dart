import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import 'rd19_data.dart';
import 'rd19_flow.dart';

Future<Rd19Result?> showRd19TourSheet(
  BuildContext context, {
  required Rd19Tour tour,
  required String city,
  int? dayIndex,
  bool fromList = false,
}) {
  return showAppSheet<Rd19Result>(
    context: context,
    child: Rd19TourScreen(
      tour: tour,
      city: city,
      dayIndex: dayIndex,
      fromList: fromList,
    ),
  );
}

class Rd19TourScreen extends StatefulWidget {
  const Rd19TourScreen({
    super.key,
    required this.tour,
    required this.city,
    required this.dayIndex,
    this.fromList = false,
  });

  final Rd19Tour tour;
  final String city;
  final int? dayIndex;
  final bool fromList;

  @override
  State<Rd19TourScreen> createState() => _Rd19TourScreenState();
}

class _Rd19TourScreenState extends State<Rd19TourScreen> {
  final _scroll = ScrollController();
  final _pics = PageController();
  bool _past = false;
  int _pic = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _pics.addListener(_onPics);
  }

  void _onScroll() {
    final past = _scroll.position.pixels > 250;
    if (past != _past && mounted) setState(() => _past = past);
  }

  void _onPics() {
    if (!_pics.hasClients) return;
    final index = (_pics.page ?? 0).round().clamp(0, widget.tour.pics.length - 1);
    if (index != _pic && mounted) setState(() => _pic = index);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _pics.removeListener(_onPics);
    _scroll.dispose();
    _pics.dispose();
    super.dispose();
  }

  void _back() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final tour = widget.tour;
    final day = widget.dayIndex;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height,
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (n) => n.depth == 0,
            child: ListView(
              key: const ValueKey('rd19DetailScroll'),
              controller: _scroll,
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: 340,
                  child: Stack(
                    children: [
                      PageView(
                        controller: _pics,
                        children: [
                          for (var i = 0; i < tour.pics.length; i++)
                            Semantics(
                              label: L10n.rd19PhotoLabel(i + 1, tour.pics.length),
                              child: PlaceImage(name: tour.pics[i]),
                            ),
                        ],
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 90,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppOverlay.scrim[0].withValues(alpha: 0.45),
                                AppOverlay.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 44,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < tour.pics.length; i++)
                              AnimatedContainer(
                                duration: AppMotion.fast,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i == _pic ? AppColors.surface : AppColors.surface.withValues(alpha: 0.5),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _Body(tour: tour, city: widget.city, day: day),
              ],
            ),
          ),
          AnimatedPositioned(
            duration: AppMotion.fast,
            left: AppSpace.s3,
            top: _past ? MediaQuery.paddingOf(context).top + AppSpace.s2 : AppSpace.s5,
            child: Material(
              color: AppColors.surface,
              shape: const CircleBorder(),
              elevation: AppElevation.card,
              child: InkWell(
                onTap: _back,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: AppSize.touchMin,
                  height: AppSize.touchMin,
                  child: Icon(Icons.arrow_back, color: AppColors.textPrimary),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: AppShadows.sheet,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          money(tour.price),
                          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                        ),
                        Text(
                          L10n.rd19EstimatedPerGuest,
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s3),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: AppButton(
                      key: const ValueKey('rd19DetailAction'),
                      label: day == null ? L10n.rd19AddToCalendar : L10n.rd19ViewInCalendar,
                      variant: day == null ? AppButtonVariant.primary : AppButtonVariant.tonal,
                      onPressed: () {
                        if (day == null) {
                          Navigator.pop(context, Rd19Result(kind: Rd19ResultKind.addToCalendar, tour: tour));
                        } else {
                          Navigator.pop(context, Rd19Result(kind: Rd19ResultKind.viewInCalendar, tour: tour, dayIndex: day));
                        }
                      },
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

class _Body extends StatelessWidget {
  const _Body({required this.tour, required this.city, required this.day});

  final Rd19Tour tour;
  final String city;
  final int? day;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: -28),
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, 120),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (day != null) ...[
              Row(
                children: [
                  Icon(Icons.check_circle, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    L10n.rd19AlreadyInDay((day ?? 0) + 1),
                    style: AppTypography.bodyMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Text(
              tour.name,
              style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, size: 18, color: AppColors.warning),
                const SizedBox(width: 4),
                Text(
                  '${tour.rating} (${tour.reviews} ${L10n.rd19Reviews})',
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s3),
            Wrap(
              spacing: AppSpace.s2,
              runSpacing: AppSpace.s2,
              children: [
                _Chip(icon: Icons.schedule, label: tour.lengthText),
                _Chip(icon: Icons.location_on_outlined, label: city),
              ],
            ),
            _Heading(L10n.rd19Highlights),
            ...[
              for (final item in tour.highlights)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.s3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_outline, size: 22, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item,
                          style: AppTypography.bodyLg.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            _Heading(L10n.description),
            Text(tour.description, style: AppTypography.bodyLg.copyWith(color: AppColors.textSecondary)),
            _Heading(L10n.rd19PriceIncludes),
            _PriceLine(label: L10n.rd19Included, value: tour.included),
            _PriceLine(label: L10n.rd19Excluded, value: tour.excluded),
            if (tour.hasProviderPage) ...[
              const SizedBox(height: AppSpace.s5),
              Material(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  key: const ValueKey('rd19ProviderLink'),
                  onTap: () => Navigator.pop(
                    context,
                    Rd19Result(kind: Rd19ResultKind.provider, tour: tour),
                  ),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.s4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                L10n.viewProvider,
                                style: AppTypography.bodyMd.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                L10n.rd19ProviderNote,
                                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpace.s3),
                        Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s6, bottom: AppSpace.s2),
        child: Text(
          label,
          style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 7),
            Text(
              label,
              style: AppTypography.bodyMd.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            Text(value, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
          ],
        ),
      );
}
