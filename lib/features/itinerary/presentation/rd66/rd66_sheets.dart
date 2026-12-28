import 'package:flutter/material.dart';

import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/data/rd66_data.dart';

enum Rd66LateAction { shift, skip, keep }

class Rd66Choice<T> {
  const Rd66Choice({
    required this.value,
    required this.title,
    this.subtitle,
    this.icon,
    this.selected = false,
  });

  final T value;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
}

class Rd66ChoiceSheet<T> extends StatelessWidget {
  const Rd66ChoiceSheet({super.key, required this.title, required this.options, this.subtitle});

  final String title;
  final String? subtitle;
  final List<Rd66Choice<T>> options;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd66SheetHeader(title: title, subtitle: subtitle),
          const SizedBox(height: AppSpace.s2),
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s2),
              child: InkWell(
                onTap: () => Navigator.pop(context, option.value),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
                  decoration: BoxDecoration(
                    color: option.selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    children: [
                      if (option.icon != null) ...[
                        Icon(option.icon, color: AppColors.primary),
                        const SizedBox(width: AppSpace.s3),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(option.title, style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                            if (option.subtitle != null)
                              Text(option.subtitle!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      Icon(
                        option.selected ? Icons.check : Icons.chevron_right,
                        color: option.selected ? AppColors.primary : AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class Rd66LateSheet extends StatelessWidget {
  const Rd66LateSheet({super.key, required this.info, required this.nowMinutes});

  final Rd66NextInfo info;
  final int nowMinutes;

  @override
  Widget build(BuildContext context) {
    final stop = info.stop!;
    final changes = Rd66Logic.shiftPlan(info, nowMinutes);
    final nextStop = info.index + 1 < info.dayStops.length ? info.dayStops[info.index + 1] : null;
    final others = changes.skip(1).map((c) => '${c.stop.name} lùi sang ${clock(c.time)}').toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd66SheetHeader(
            title: L10n.rd66AdjustSchedule,
            subtitle: L10n.rd66AdjustSub(stop.name, clock(info.arrival), long(info.late)),
          ),
          const SizedBox(height: AppSpace.s3),
          if (changes.isNotEmpty)
            _OptionRow(
              icon: Icons.schedule,
              title: L10n.rd66ShiftTo(clock(changes.first.time)),
              subtitle: L10n.rd66ShiftOthers(others),
              onTap: () => Navigator.pop(context, Rd66LateAction.shift),
            ),
          if (nextStop != null && !stop.pinned)
            _OptionRow(
              icon: Icons.fast_forward,
              title: L10n.rd66SkipTo(nextStop.name),
              subtitle: L10n.rd66MoveToSpare(stop.name),
              onTap: () => Navigator.pop(context, Rd66LateAction.skip),
            ),
          _OptionRow(
            icon: Icons.check_circle_outline,
            title: L10n.rd66KeepSchedule,
            subtitle: L10n.rd66KeepScheduleBody,
            onTap: () => Navigator.pop(context, Rd66LateAction.keep),
          ),
        ],
      ),
    );
  }
}

enum Rd66RainAction { swap, replace, keep }

class Rd66RainResult {
  const Rd66RainResult({required this.action, this.target, this.indoor});

  final Rd66RainAction action;
  final Stop? target;
  final Rd66IndoorPlace? indoor;
}

class Rd66RainSheet extends StatelessWidget {
  const Rd66RainSheet({
    super.key,
    required this.risk,
    required this.trip,
    required this.dayIndex,
  });

  final Rd66RainRisk risk;
  final Trip trip;
  final int dayIndex;

  @override
  Widget build(BuildContext context) {
    final dayStops = trip.days[risk.dayIndex].stops;
    final rainStop = risk.stop;
    final allNames = trip.days.expand((d) => d.stops.map((s) => s.name)).toSet();
    final swaps = <Stop>[];
    for (final candidate in dayStops) {
      if (candidate.id == rainStop.id || candidate.pinned || candidate.kind == StopKind.eat) continue;
      final a = rainStop.openHours;
      final b = candidate.openHours;
      if (a != null && (candidate.time < a.$1 || candidate.time + rainStop.length > a.$2)) continue;
      if (b != null && (rainStop.time < b.$1 || rainStop.time + candidate.length > b.$2)) continue;
      if (candidate.time < rainStop.time
          ? candidate.time + rainStop.length > rainStop.time
          : rainStop.time + candidate.length > candidate.time) {
        continue;
      }
      if (dayStops.any((other) =>
          other.id != rainStop.id && other.id != candidate.id &&
          ((other.time < candidate.time + rainStop.length && other.time + other.length > candidate.time) ||
           (other.time < rainStop.time + candidate.length && other.time + other.length > rainStop.time)))) {
        continue;
      }
      if (Rd66Data.outdoorPattern.hasMatch(candidate.name)) continue;
      final wetAtRainTime = Rd66Data.wetPercent(trip, risk.dayIndex - dayIndex, candidate.time, rainStop.length) ?? 0;
      if (wetAtRainTime >= Rd66Data.rainPercent) continue;
      swaps.add(candidate);
    }
    final indoors = (Rd66Data.indoor[Rd66Data.cityOf(trip)] ?? [])
        .where((p) =>
            !allNames.contains(p.name) &&
            rainStop.time >= p.open &&
            rainStop.time + p.length <= p.close)
        .toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd66SheetHeader(
            title: L10n.rd66RainOptionTitle(risk.when, risk.percent),
            subtitle: L10n.rd66RainOptionSub(rainStop.name, '${clock(rainStop.time)}–${clock(rainStop.time + rainStop.length)}'),
          ),
          const SizedBox(height: AppSpace.s3),
          for (final candidate in swaps)
            _OptionRow(
              icon: Icons.swap_horiz,
              title: L10n.rd66SwapWith(rainStop.name, candidate.name),
              subtitle: L10n.rd66SwapDetail(
                rainPlace: rainStop.name,
                swapPlace: candidate.name,
                newTime: clock(candidate.time),
                rainPercent: Rd66Data.wetPercent(trip, risk.dayIndex - dayIndex, candidate.time, rainStop.length) ?? 0,
                swapTime: clock(rainStop.time),
              ),
              onTap: () => Navigator.pop(
                context,
                Rd66RainResult(action: Rd66RainAction.swap, target: candidate),
              ),
            ),
          for (final place in indoors)
            _OptionRow(
              icon: Icons.museum_outlined,
              title: L10n.rd66ReplaceIndoorTitle(place.name),
              subtitle: L10n.rd66ReplaceIndoor(place.name, '${clock(place.open)}–${clock(place.close)}', rainStop.name),
              onTap: () => Navigator.pop(
                context,
                Rd66RainResult(action: Rd66RainAction.replace, indoor: place),
              ),
            ),
          if (swaps.isEmpty && indoors.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
              child: Text(L10n.rd66NoIndoor, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
            ),
          _OptionRow(
            icon: Icons.check_circle_outline,
            title: L10n.rd66KeepSchedule,
            subtitle: L10n.rd66DontRemind,
            onTap: () => Navigator.pop(context, const Rd66RainResult(action: Rd66RainAction.keep)),
          ),
        ],
      ),
    );
  }
}

class Rd66SheetHeader extends StatelessWidget {
  const Rd66SheetHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary)),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.s1),
                  child: Text(subtitle!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ),
            ],
          ),
        ),
        AppIconButton(
          icon: Icons.close,
          label: L10n.close,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.all(AppSpace.s3 + 2),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Container(
                width: AppSize.touchMin,
                height: AppSize.touchMin,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: AppColors.onPrimary),
              ),
              const SizedBox(width: AppSpace.s3 + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(height: AppSpace.s1),
                    Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
