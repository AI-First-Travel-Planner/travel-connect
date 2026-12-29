import '../../../../core/design_system/tokens/app_overlay.dart';
import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd02_data.dart';
import '../../data/rd04_data.dart';
import '../../data/rd25_data.dart';

abstract final class Rd02Widgets {
  static BoxDecoration surface([double radius = AppRadius.card]) => BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: AppShadows.card,
      );

  static Widget chip({
    Key? key,
    required IconData? icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final fg = selected ? AppColors.onPrimary : AppColors.textPrimary;
    final bg = selected ? AppColors.primary : AppColors.surface;
    return Semantics(
      key: key,
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: AppOverlay.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: selected ? null : AppShadows.card,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: AppSpace.s2),
                ],
                Text(
                  label,
                  style: AppTypography.bodySm.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget sectionTitle(String text, {String? trailing, VoidCallback? onTap}) {
    final title = Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyLg.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        if (onTap != null) Icon(Icons.arrow_forward, size: 20, color: AppColors.textPrimary),
      ],
    );
    if (onTap == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, 0),
        child: title,
      );
    }
    return Material(
      color: AppOverlay.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s4, 0),
          child: SizedBox(height: AppSize.touchMin, child: title),
        ),
      ),
    );
  }

  static Widget sheetHeading(String title, {String? trailing}) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s1),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
          ],
        ),
      );

  static Widget filterRow({
    required List<String> labels,
    required int selected,
    required ValueChanged<int> onTap,
  }) =>
      SizedBox(
        height: AppSize.touchMin + AppSpace.s2,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
          itemCount: labels.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
          itemBuilder: (_, i) => chip(
            icon: null,
            label: labels[i],
            selected: selected == i,
            onTap: () => onTap(i),
          ),
        ),
      );

  static Widget emptyState({
    required MascotMood mood,
    required String title,
    required String body,
    String? button,
    IconData? buttonIcon,
    VoidCallback? onButton,
  }) =>
      Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s6, AppSpace.s3, AppSpace.s6, AppSpace.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mood != MascotMood.think || button != null) ...[
                Center(
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: AppMascot(size: 60, mood: mood),
                  ),
                ),
                const SizedBox(height: AppSpace.s2),
              ],
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppSpace.s1),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
              if (button != null) ...[
                const SizedBox(height: AppSpace.s3),
                AppButton(
                  label: button,
                  icon: buttonIcon,
                  onPressed: onButton,
                ),
              ],
            ],
          ),
        ),
      );

  static Widget savedButton({
    required bool saved,
    required String name,
    required VoidCallback onTap,
  }) =>
      Semantics(
        button: true,
        label: '${saved ? L10n.rd02Unsave : L10n.rd02Save} $name',
        child: Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          elevation: AppElevation.card,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: AppSize.touchMin,
              height: AppSize.touchMin,
              child: Icon(
                saved ? Icons.bookmark : Icons.bookmark_border,
                size: 18,
                color: saved ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      );

  static Widget rating(double? rating, String reviews) {
    if (rating == null) {
      return Text(
        L10n.rd04RatingUnknown,
        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 14, color: AppColors.warning),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            Rd02Data.stars(rating, reviews),
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  static Widget spotCard({
    required Rd02Spot spot,
    required double width,
    required bool saved,
    required VoidCallback onTap,
    required VoidCallback onSave,
    bool showAddress = false,
    Widget? extra,
  }) =>
      SizedBox(
        width: width,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: AppOverlay.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 116,
                        width: double.infinity,
                        child: spot.photo != null && spot.photo!.isNotEmpty
                            ? PlaceImage(name: spot.photo!, width: double.infinity, height: 116)
                            : ColoredBox(
                                color: AppColors.primaryContainer,
                                child: Center(
                                  child: Icon(spot.icon, size: 32, color: AppColors.primary),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.s2),
                    Text(
                      spot.name,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    rating(spot.rating, spot.reviews),
                    ?extra,
                    if (showAddress)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          spot.address ?? L10n.rd04AddressUnknown,
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: AppSpace.s1,
              top: AppSpace.s1,
              child: savedButton(saved: saved, name: spot.name, onTap: onSave),
            ),
          ],
        ),
      );

  static Widget tourCard({
    required Rd02Tour tour,
    required bool saved,
    required VoidCallback onTap,
    required VoidCallback onSave,
  }) =>
      spotCard(
        spot: Rd02Spot(
          name: tour.name,
          photo: tour.photo,
          rating: tour.rating,
          reviews: tour.reviews,
          food: false,
        ),
        width: double.infinity,
        saved: saved,
        onTap: onTap,
        onSave: onSave,
        extra: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            money(tour.price),
            style: AppTypography.bodySm.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );

  static Widget tripCard({
    required Rd02TripCard card,
    required bool saved,
    required VoidCallback onTap,
    required VoidCallback onSave,
  }) {
    final trip = card.trip;
    return spotCard(
      spot: Rd02Spot(
        name: card.name,
        photo: card.photo,
        food: false,
      ),
      width: double.infinity,
      saved: saved,
      onTap: onTap,
      onSave: onSave,
      extra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 2),
          Text(
            '${trip.city} · ${card.days} ${L10n.rd60Days} · ${card.people} ${L10n.rd60People}',
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            card.author,
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  static Widget eventRow({
    required Rd04Event event,
    required VoidCallback onTap,
  }) =>
      Material(
        color: AppOverlay.transparent,
        child: InkWell(
          onTap: onTap,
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
                    child: PlaceImage(name: event.photo, width: 76, height: 76),
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              event.name,
                              style: AppTypography.body.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (Rd25Data.isJoined(event)) ...[
                            const SizedBox(width: AppSpace.s2),
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 32),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                ),
                                child: Text(
                                  L10n.rd25Joining,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${Rd02Data.eventFee(event)} · ${Rd02Data.eventKind(event)}',
                        style: AppTypography.caption.copyWith(color: AppColors.primary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        Rd02Data.eventWhen(event),
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${event.place}, ${event.city}',
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class Rd02Avatar extends StatelessWidget {
  const Rd02Avatar({super.key, required this.initials, required this.tone, this.size = 40});

  final String initials;
  final String tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      'a' => (AppAvatarColors.avatarA, AppAvatarColors.onAvatarA),
      'b' => (AppAvatarColors.avatarB, AppAvatarColors.onAvatarB),
      _ => (AppAvatarColors.avatarC, AppAvatarColors.onAvatarC),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(
        initials,
        style: AppTypography.bodySm.copyWith(color: fg, fontWeight: FontWeight.w700),
      ),
    );
  }
}
