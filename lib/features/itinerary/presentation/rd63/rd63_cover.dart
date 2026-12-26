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
import '../../../../core/widgets/app_mascot.dart';

/// Bìa chuyến đi dùng chung cho lịch đã lưu (no63) và phương án xem trước.
class Rd63Cover extends StatelessWidget {
  const Rd63Cover({
    super.key,
    required this.city,
    required this.planName,
    required this.cover,
    required this.saved,
    required this.range,
    required this.people,
    required this.activities,
    required this.height,
    required this.collapse,
    required this.onBack,
    required this.onMap,
    required this.onMenu,
    required this.onCost,
    this.onTab,
    this.onAssistant,
  });

  final String city;
  final String planName;
  final String cover;
  final bool saved;
  final String range;
  final int people;
  final int activities;
  final double height;
  final double collapse;
  final VoidCallback onBack;
  final VoidCallback onMap;
  final VoidCallback onMenu;
  final VoidCallback onCost;
  final ValueChanged<String>? onTab;
  final VoidCallback? onAssistant;

  static const double tabsHeight = 42;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final past = collapse > 0.5;
    final tabs = saved && onTab != null;
    return SizedBox(
      key: const ValueKey('cover63'),
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PlaceImage(name: cover, width: double.infinity, height: height),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: past ? AppOverlay.photoScrim : AppOverlay.scrim,
              ),
            ),
          ),
          if (past)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: top + AppSize.touchMin + 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: AppShadows.sheet,
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Opacity(
              opacity: (1 - collapse).clamp(0, 1),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text.rich(
                                TextSpan(
                                  text: city,
                                  children: [
                                    if (planName.isNotEmpty)
                                      TextSpan(
                                        text: '  $planName',
                                        style: AppTypography.bodySm.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                  ],
                                ),
                                key: const ValueKey('coverTitle63'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleXl.copyWith(
                                  color: AppColors.onPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 13,
                                    color: AppColors.onPrimary.withValues(alpha: 0.7),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    flex: 2,
                                    fit: FlexFit.tight,
                                    child: Text(
                                      range,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.onPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.group_outlined,
                                    size: 13,
                                    color: AppColors.onPrimary.withValues(alpha: 0.7),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$people',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    flex: 3,
                                    fit: FlexFit.tight,
                                    child: Text(
                                      '· $activities ${L10n.activities}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.onPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (onTab != null) ...[
                          const SizedBox(width: 8),
                          SizedBox(
                            width: AppSize.touchMin,
                            height: AppSize.touchMin,
                            child: Semantics(
                              button: true,
                              label: L10n.meOpenBigMap,
                              child: IconButton(
                                onPressed: onMap,
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.surface,
                                  foregroundColor: AppColors.primary,
                                  minimumSize: const Size(
                                    AppSize.touchMin,
                                    AppSize.touchMin,
                                  ),
                                ),
                                icon: const Icon(Icons.route, size: 22),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (tabs) ...[
                      const SizedBox(height: 6),
                      Container(
                        key: const ValueKey('tabs63'),
                        height: tabsHeight,
                        decoration: BoxDecoration(
                          color: AppOverlay.bar,
                          borderRadius: BorderRadius.circular(tabsHeight / 2),
                          border: Border.all(color: AppOverlay.hairline),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Row(
                          children: [
                            for (final (key, label) in [
                              ('itinerary', L10n.tabsItinerary),
                              ('spend', L10n.tabsSpend),
                              ('memory', L10n.tabsMemory),
                              ('notes', L10n.tabsNotes),
                            ])
                              Expanded(
                                child: InkWell(
                                  onTap: key == 'itinerary'
                                      ? null
                                      : () => onTab!(key),
                                  child: Center(
                                    child: Container(
                                      height: tabsHeight - 4,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: key == 'itinerary'
                                            ? AppColors.primary
                                            : AppOverlay.transparent,
                                        borderRadius: BorderRadius.circular(
                                          tabsHeight / 2 - 2,
                                        ),
                                      ),
                                      child: Text(
                                        label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: AppTypography.bodySm.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.onPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Padding(
              padding: EdgeInsets.fromLTRB(4, top + 4, 4, 0),
              child: Row(
                children: [
                  _round(
                    key: const ValueKey('coverBack'),
                    icon: Icons.arrow_back,
                    label: L10n.askBack,
                    past: past,
                    onTap: onBack,
                  ),
Expanded(
                    child: AnimatedOpacity(
                      opacity: past ? 1 : 0,
                      duration: AppMotion.fast,
                      child: Text(
                        city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  if (onAssistant != null)
                    _round(
                      key: const ValueKey('coverAssistant'),
                      icon: Icons.auto_awesome,
                      label: L10n.askEditPlan,
                      past: past,
                      onTap: onAssistant!,
                    )
                  else
                    _round(
                      key: const ValueKey('coverMenu'),
                      icon: Icons.more_vert,
                      label: L10n.tripOptions,
                      past: past,
                      onTap: onMenu,
                    ),
                  if (tabs) ...[
                    const SizedBox(width: 4),
                    _round(
                      key: const ValueKey('coverCost'),
                      icon: Icons.paid_outlined,
                      label: L10n.estimateCost,
                      past: past,
                      onTap: onCost,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _round({
    required Key key,
    required IconData icon,
    required String label,
    required bool past,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        key: key,
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: AppSize.touchMin,
          height: AppSize.touchMin,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: past ? AppColors.surfaceVariant : AppOverlay.bar,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 19,
                color: past ? AppColors.textPrimary : AppColors.onPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Rd63CoverDelegate extends SliverPersistentHeaderDelegate {
  Rd63CoverDelegate({required this.top, required this.builder});

  final double top;
  final Widget Function(double height, double collapse) builder;

  static const double full = 248;

  @override
  double get minExtent => top + AppSize.touchMin + 4;

  @override
  double get maxExtent => top + full;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final height = (maxExtent - shrinkOffset).clamp(minExtent, maxExtent);
    final collapse = ((maxExtent - height) / (maxExtent - minExtent)).clamp(
      0.0,
      1.0,
    );
    return builder(height, collapse);
  }

  @override
  bool shouldRebuild(covariant Rd63CoverDelegate old) => old.top != top;
}

/// Ngày còn trống (RD-63g): mascot + hướng dẫn, khác nhau giữa lịch đã lưu và xem trước.
class Rd63EmptyDay extends StatelessWidget {
  const Rd63EmptyDay({
    super.key,
    required this.saved,
    required this.dayIndex,
    required this.onMascot,
    required this.onAdd,
    required this.onRemove,
    required this.canRemove,
  });

  final bool saved;
  final int dayIndex;
  final VoidCallback onMascot;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final bool canRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Semantics(
          button: saved,
          label: saved
              ? '${L10n.addActivity} ${dayIndex + 1}'
              : L10n.tapMascotAdd,
          child: InkWell(
            onTap: saved ? onMascot : null,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.s6,
                AppSpace.s5,
                AppSpace.s6,
                AppSpace.s3,
              ),
              child: Column(
                children: [
                  const AppMascot(size: 112, mood: MascotMood.hi),
                  const SizedBox(height: AppSpace.s3),
                  if (saved) ...[
                    Text(
                      '${L10n.addActivity} ${dayIndex + 1}',
                      style: AppTypography.titleMd,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      L10n.tapMascotAdd,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ] else
                    Text(
                      L10n.daysEmpty,
                      style: AppTypography.titleMd,
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (!saved)
          AppButton(
            label: '${L10n.addActivity} ${dayIndex + 1}',
            variant: AppButtonVariant.tonal,
            onPressed: onAdd,
          ),
        if (!saved && canRemove)
          TextButton(onPressed: onRemove, child: const Text(L10n.removeDay)),
      ],
    );
  }
}
