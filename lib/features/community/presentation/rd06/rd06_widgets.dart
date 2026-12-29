import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/place_image.dart';
import '../../../itinerary/presentation/rd56/rd56_data.dart';
import '../../../itinerary/presentation/rd56/rd56_painter.dart';
import '../../data/rd06_data.dart';

IconData rd06KindIcon(int kind) => switch (kind) {
      0 => Icons.restaurant_outlined,
      1 => Icons.bed_outlined,
      2 => Icons.beach_access_outlined,
      4 => Icons.shopping_bag_outlined,
      5 => Icons.church_outlined,
      6 => Icons.park_outlined,
      7 => Icons.local_activity_outlined,
      _ => Icons.account_balance_outlined,
    };

class Rd06KindChip extends StatelessWidget {
  const Rd06KindChip({super.key, required this.kind});

  final int kind;

  @override
  Widget build(BuildContext context) {
    final safeKind = kind.clamp(0, Rd06Data.kinds.length - 1);
    return Container(
      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(rd06KindIcon(safeKind), size: 18, color: AppColors.onPrimaryContainer),
          const SizedBox(width: AppSpace.s1),
          Text(
            Rd06Data.kinds[safeKind].$2,
            style: AppTypography.label.copyWith(color: AppColors.onPrimaryContainer, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class Rd06ScoreLine extends StatelessWidget {
  const Rd06ScoreLine({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final score = Rd06Data.scoreOf(name);
    if (score == null) {
      return Text(
        L10n.rd06RatingUnknown,
        style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star, size: 16, color: AppColors.warning),
        const SizedBox(width: AppSpace.s1),
        Flexible(
          child: Text(
            '${score.value.toStringAsFixed(1)} (${Rd06Data.dotted(score.count)})',
            style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class Rd06StarRow extends StatelessWidget {
  const Rd06StarRow({super.key, required this.value, this.size = 18});

  final int value;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              i <= value ? Icons.star_rounded : Icons.star_border_rounded,
              size: size,
              color: i <= value ? AppColors.warning : AppColors.textMuted,
            ),
        ],
      );
}

class Rd06StarPicker extends StatelessWidget {
  const Rd06StarPicker({super.key, required this.value, required this.onSelect});

  final int value;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            SizedBox(
              width: AppSize.touchMin,
              height: AppSize.touchMin,
              child: IconButton(
                tooltip: L10n.rd06StarCount(i),
                onPressed: () => onSelect(i),
                padding: EdgeInsets.zero,
                icon: Icon(
                  i <= value ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 32,
                  color: i <= value ? AppColors.warning : AppColors.textMuted,
                ),
              ),
            ),
        ],
      );
}

class Rd06Photos extends StatelessWidget {
  const Rd06Photos({super.key, required this.name, required this.pics});

  final String name;
  final List<String> pics;

  @override
  Widget build(BuildContext context) {
    if (pics.isEmpty) return const SizedBox.shrink();
    final width = pics.length == 1 ? 304.0 : 272.0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: AppSpace.s5, right: AppSpace.s5),
      child: Row(
        children: [
          for (var i = 0; i < pics.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpace.s3),
            Semantics(
              label: L10n.rd06PhotoOf(name),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: SizedBox(
                  width: width,
                  height: 224,
                  child: PlacePhoto(name: pics[i]),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class Rd06FactRow extends StatelessWidget {
  const Rd06FactRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.note,
    this.muted = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final String? note;
  final bool muted;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                  ),
                  if (value == null && note != null) ...[
                    const SizedBox(height: AppSpace.s1),
                    Text(
                      note!,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: AppSpace.s3),
              Flexible(
                child: Text(
                  value!,
                  textAlign: TextAlign.end,
                  style: AppTypography.body.copyWith(
                    color: muted ? AppColors.textMuted : AppColors.textPrimary,
                    fontWeight: muted ? FontWeight.w500 : FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}

class Rd06MiniMap extends StatelessWidget {
  const Rd06MiniMap({super.key, required this.name, required this.city, this.onDirections});

  final String name;
  final String? city;
  final VoidCallback? onDirections;

  @override
  Widget build(BuildContext context) {
    final cleaned = Rd06Data.cleanName(name);
    Rd56MapBase? base;
    Rd56PointSpec? point;
    final byCity = city == null ? null : Rd56MapBase.of(city!);
    if (byCity != null && byCity.positions[cleaned] != null) {
      base = byCity;
      point = byCity.positions[cleaned];
    } else {
      for (final candidate in Rd56MapBase.cities.values) {
        if (candidate.positions[cleaned] != null) {
          base = candidate;
          point = candidate.positions[cleaned];
          break;
        }
      }
    }
    if (base == null || point == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
        child: Text(
          L10n.rd06MapUnknown,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
      );
    }
    final mapBase = base;
    final mapPoint = point;
    return Container(
      height: 232,
      margin: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final focus = mapBase.spinXY(mapPoint.x, mapPoint.y);
          const z = 0.5;
          final camera = Rd56Camera(
            constraints.maxWidth / 2 - z * focus.dx,
            constraints.maxHeight / 2 - z * focus.dy,
            z,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: Rd56Painter(
                  base: mapBase,
                  camera: camera,
                  routes: const [],
                  showSmallRoads: true,
                  isSea: mapBase.sea != null && mapBase.sea!.isNotEmpty,
                ),
                size: Size.infinite,
              ),
              Positioned.fill(child: Rd56MapLabels(base: mapBase, camera: camera)),
              Center(
                child: IgnorePointer(
                  child: Icon(Icons.location_on_rounded, size: 36, color: AppColors.primary),
                ),
              ),
              if (onDirections != null)
                Positioned(
                  right: AppSpace.s3,
                  bottom: AppSpace.s3,
                  child: AppButton(
                    label: L10n.rd06Directions,
                    variant: AppButtonVariant.tonal,
                    icon: Icons.navigation_outlined,
                    onPressed: onDirections,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class Rd06NearbyCard extends StatelessWidget {
  const Rd06NearbyCard({
    super.key,
    required this.item,
    required this.saved,
    required this.onOpen,
    required this.onToggleSave,
  });

  final Rd06Near item;
  final bool saved;
  final VoidCallback onOpen;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final pics = Rd06Data.photosOf(item.name);
    final kind = Rd06Data.kindOf(item.name);
    final score = Rd06Data.scoreOf(item.name);
    final dist = Rd06Data.kmLabel(item.distance);
    return SizedBox(
      width: 168,
      child: Stack(
        children: [
          Material(
            color: AppColors.background,
            child: InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: SizedBox(
                      width: 168,
                      height: 126,
                      child: pics.isEmpty
                          ? Container(
                              color: AppColors.primaryContainer,
                              alignment: Alignment.center,
                              child: Icon(rd06KindIcon(kind), size: 36, color: AppColors.primary),
                            )
                          : PlacePhoto(name: pics.first),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s2),
                  Text(
                    item.name,
                    style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (Rd06Data.isClosed(item.name)) ...[
                    const SizedBox(height: AppSpace.s1),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s1),
                      decoration: BoxDecoration(
                        color: AppColors.warningContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        L10n.rd06TemporarilyClosed,
                        style: AppTypography.captionSm.copyWith(color: AppColors.onWarningContainer, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpace.s1),
                  Row(
                    children: [
                      if (score != null) ...[
                        Icon(Icons.star, size: 13, color: AppColors.warning),
                        const SizedBox(width: AppSpace.s1),
                        Flexible(
                          child: Text(
                            '${score.value.toStringAsFixed(1)} (${Rd06Data.dotted(score.count)}) · $dist',
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ] else
                        Text(
                          dist,
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s1),
                  Text(
                    Rd06Data.addressOf(item.name),
                    style: AppTypography.captionSm.copyWith(color: AppColors.textMuted),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: AppSpace.s1,
            right: AppSpace.s1,
            child: Container(
              decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
              child: IconButton(
                tooltip: saved ? L10n.rd06UnkeepLabel(item.name) : L10n.rd06KeepLabel(item.name),
                onPressed: onToggleSave,
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Rd06NearbyRail extends StatelessWidget {
  const Rd06NearbyRail({
    super.key,
    required this.title,
    required this.items,
    required this.savedOf,
    required this.onOpen,
    required this.onToggleSave,
  });

  final String title;
  final List<Rd06Near> items;
  final bool Function(String name) savedOf;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onToggleSave;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s3),
          child: Text(
            title,
            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: AppSpace.s5, right: AppSpace.s5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpace.s3),
                Rd06NearbyCard(
                  item: items[i],
                  saved: savedOf(items[i].name),
                  onOpen: () => onOpen(items[i].name),
                  onToggleSave: () => onToggleSave(items[i].name),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
