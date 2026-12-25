import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import '../../../../core/widgets/time_wheel.dart';
import '../../data/itinerary_mock_data.dart';
import 'rd63_editor.dart';
import 'rd63_widgets.dart';
abstract final class Rd63EditSheets {
  static void editStop(
    BuildContext context, {
    required ItineraryEditor editor,
    required Stop stop,
    required int dayIndex,
    required List<String> Function(Stop) warningsOf,
    required void Function(VoidCallback) commit,
    required VoidCallback onDeleted,
    int? ideaIndex,
    int? spareIndex,
  }) {
    Rd63Sheets.open<void>(
      context,
      _EditStopSheet(
        editor: editor,
        stop: stop,
        dayIndex: dayIndex,
        warningsOf: warningsOf,
        commit: commit,
        onDeleted: onDeleted,
        ideaIndex: ideaIndex,
        spareIndex: spareIndex,
      ),
    );
  }

  static void swapPlace(
    BuildContext context, {
    required String city,
    required bool isEat,
    required int selected,
    required ValueChanged<int> onSelected,
  }) {
    final options = isEat
        ? ItineraryMockData.eatOptions(city)
        : ItineraryMockData.bedOptions(city);
    Rd63Sheets.open<void>(
      context,
      _SwapPlaceSheet(
        title: isEat ? L10n.whereEatTitle : L10n.whereSleepTitle,
        options: options,
        selected: selected,
        onSelected: onSelected,
        isEat: isEat,
      ),
    );
  }

  static void holdStop(
    BuildContext context, {
    required Stop stop,
    required int dayIndex,
    required bool canMove,
    required VoidCallback onDirections,
    required VoidCallback onMoveDay,
    required VoidCallback onPin,
    required VoidCallback onDelete,
  }) {
    Rd63Sheets.open<void>(
      context,
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.s3,
          AppSpace.s2,
          AppSpace.s3,
          AppSpace.s3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.s2,
                0,
                0,
                AppSpace.s1,
              ),
              child: Text(
                stop.name,
                style: AppTypography.titleMd,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Rd63PopAction(
              icon: Icons.navigation_outlined,
              label: L10n.directions,
              onTap: onDirections,
            ),
            Rd63PopAction(
              icon: Icons.calendar_month_outlined,
              label: L10n.moveDay,
              enabled: canMove,
              onTap: onMoveDay,
            ),
            Rd63PopAction(
              icon: stop.pinned ? Icons.push_pin : Icons.push_pin_outlined,
              label: stop.pinned ? L10n.unpin : L10n.pin,
              selected: stop.pinned,
              onTap: onPin,
            ),
            Rd63PopAction(
              icon: Icons.delete_outline,
              label: L10n.delete,
              danger: true,
              onTap: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  static void dayMenu(
    BuildContext context, {
    required int dayIndex,
    required int dayCount,
    required VoidCallback onBefore,
    required VoidCallback onAfter,
    required VoidCallback onMoveTo,
    required VoidCallback onSort,
    required VoidCallback onDelete,
  }) {
    final one = dayCount < 2;
    Rd63Sheets.open<void>(
      context,
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.s2,
          AppSpace.s2,
          AppSpace.s2,
          AppSpace.s3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Rd63PopAction(
              icon: Icons.arrow_upward,
              label: L10n.addDayBefore,
              onTap: onBefore,
            ),
            Rd63PopAction(
              icon: Icons.arrow_downward,
              label: L10n.addDayAfter,
              onTap: onAfter,
            ),
            Rd63PopAction(
              icon: Icons.swap_vert,
              label: L10n.shiftDay,
              enabled: !one,
              onTap: onMoveTo,
            ),
            Rd63PopAction(
              icon: Icons.sort,
              label: L10n.sortDays,
              enabled: !one,
              onTap: onSort,
            ),
            Rd63PopAction(
              icon: Icons.delete_outline,
              label: L10n.deleteDay,
              enabled: !one,
              danger: true,
              onTap: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  static void moveDay(
    BuildContext context, {
    required ItineraryEditor editor,
    required int dayIndex,
    required String Function(int) dayLine,
    required ValueChanged<int> onMoved,
  }) {
    Rd63Sheets.open<void>(
      context,
      _MoveDaySheet(
        editor: editor,
        dayIndex: dayIndex,
        dayLine: dayLine,
        onMoved: onMoved,
      ),
    );
  }

  static void sortDays(
    BuildContext context, {
    required ItineraryEditor editor,
    required int dayIndex,
    required String Function(int) dayLine,
    required void Function(int, int) onMoved,
    required VoidCallback onAddFirst,
    required VoidCallback onAddLast,
  }) {
    Rd63Sheets.open<void>(
      context,
      _SortDaysSheet(
        editor: editor,
        dayIndex: dayIndex,
        dayLine: dayLine,
        onMoved: onMoved,
        onAddFirst: onAddFirst,
        onAddLast: onAddLast,
      ),
    );
  }

  static void moveStopToDay(
    BuildContext context, {
    required ItineraryEditor editor,
    required Stop stop,
    required int fromDay,
    required String Function(int) dayLine,
    required ValueChanged<int> onMoved,
  }) {
    Rd63Sheets.open<void>(
      context,
      _MoveStopSheet(
        editor: editor,
        stop: stop,
        fromDay: fromDay,
        dayLine: dayLine,
        onMoved: onMoved,
      ),
    );
  }

  static void legModes(
    BuildContext context, {
    required Stop from,
    required Stop to,
    required double km,
    required ValueChanged<LegMode> onSelected,
    VoidCallback? onSeeDetails,
  }) {
    Rd63Sheets.open<void>(
      context,
      _LegModesSheet(
        from: from,
        to: to,
        km: km,
        onSelected: onSelected,
        onSeeDetails: onSeeDetails,
      ),
    );
  }
}

class _EditStopSheet extends StatefulWidget {
  const _EditStopSheet({
    required this.editor,
    required this.stop,
    required this.dayIndex,
    required this.warningsOf,
    required this.commit,
    required this.onDeleted,
    this.ideaIndex,
    this.spareIndex,
  });

  final ItineraryEditor editor;
  final Stop stop;
  final int dayIndex;
  final List<String> Function(Stop) warningsOf;
  final void Function(VoidCallback) commit;
  final VoidCallback onDeleted;
  final int? ideaIndex;
  final int? spareIndex;

  @override
  State<_EditStopSheet> createState() => _EditStopSheetState();
}

class _EditStopSheetState extends State<_EditStopSheet> {
  late int _day = widget.dayIndex;
  late final Stop _draft = widget.stop.clone();

  List<Stop> get _dayStops => widget.editor.dayAt(_day).stops;

  void _update(VoidCallback change) => setState(change);

  @override
  Widget build(BuildContext context) {
    final warn = widget.warningsOf(_draft);
    final inPlan = widget.ideaIndex == null && widget.spareIndex == null;
    final dayStops = _dayStops;
    final index = dayStops.indexWhere((x) => x.id == _draft.id);
    final canPlusDay = _day < widget.editor.days.length - 1;
    final canPlusTime = _draft.time + _draft.length < 1425;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s2,
        AppSpace.s4,
        AppSpace.s3,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Rd63SheetHeader(title: _draft.name),
            if (inPlan && widget.editor.days.length > 1)
              _stepper(
                L10n.dayN,
                _dayName(_day),
                canMinus: _day > 0,
                canPlus: canPlusDay,
                onMinus: () => _update(() => _day--),
                onPlus: () => _update(() => _day++),
              ),
            _stepper(
              L10n.startTime,
              clock(_draft.time),
              canMinus: _draft.time >= 15,
              canPlus: canPlusTime,
              onMinus: () {
                final t = (_draft.time - 15).clamp(0, 1425 - _draft.length);
                _update(
                  () => _draft
                    ..time = t
                    ..mine = true,
                );
              },
              onPlus: () {
                final t = (_draft.time + 15).clamp(0, 1425 - _draft.length);
                _update(
                  () => _draft
                    ..time = t
                    ..mine = true,
                );
              },
              onPick: () async {
                final picked = await showTimeWheel(
                  context,
                  initial: _draft.time,
                );
                if (picked == null || picked < 0 || !mounted) return;
                _update(
                  () => _draft
                    ..time = picked.clamp(0, 1425 - _draft.length)
                    ..mine = true,
                );
              },
            ),
            _stepper(
              L10n.stayFor,
              long(_draft.length),
              canMinus: _draft.length > 15,
              canPlus: canPlusTime,
              onMinus: () => _update(
                () => _draft
                  ..length = (_draft.length - 15).clamp(15, 1425 - _draft.time)
                  ..mine = true,
              ),
              onPlus: () => _update(
                () => _draft
                  ..length = (_draft.length + 15).clamp(15, 1425 - _draft.time)
                  ..mine = true,
              ),
            ),
            Rd63WarningBox(warnings: warn),
            if (inPlan) ...[
              const SizedBox(height: AppSpace.s2),
              Row(
                children: [
                  _tool(
                    icon: Icons.push_pin,
                    label: _draft.pinned ? L10n.unpin : L10n.pin,
                    on: _draft.pinned,
                    onTap: () => _update(() => _draft.pinned = !_draft.pinned),
                  ),
                  _tool(
                    icon: Icons.keyboard_arrow_up,
                    label: L10n.up,
                    on: null,
                    enabled: index > 0,
                    onTap: () => _update(() => _draft.mine = true),
                  ),
                  _tool(
                    icon: Icons.keyboard_arrow_down,
                    label: L10n.down,
                    on: null,
                    enabled: index >= 0 && index < dayStops.length - 1,
                    onTap: () => _update(() => _draft.mine = true),
                  ),
                  _tool(
                    icon: Icons.delete_outline,
                    label: L10n.delete,
                    on: null,
                    onTap: widget.onDeleted,
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpace.s3),
            AppButton(
              label: inPlan ? L10n.done : L10n.putInPlan,
              block: true,
              onPressed: () => _save(inPlan),
            ),
          ],
        ),
      ),
    );
  }

  String _dayName(int i) {
    final date = widget.editor.dayAt(i).date;
    return widget.editor.days.length > 1
        ? '${date.day} ${monthName(date)}'
        : '${L10n.dayN} ${i + 1}';
  }

  void _save(bool inPlan) {
    final s = widget.stop;
    final oldDay = widget.dayIndex;
    final selectedDay = inPlan ? _day : oldDay;
    final changed =
        s.time != _draft.time ||
        s.length != _draft.length ||
        s.pinned != _draft.pinned ||
        selectedDay != oldDay;
    widget.commit(() {
      if (widget.ideaIndex != null) {
        widget.editor.removeIdeaAt(widget.ideaIndex!);
      }
      if (widget.spareIndex != null) {
        widget.editor.removeSpareAt(widget.spareIndex!);
      }
      if (selectedDay != oldDay && inPlan) {
        widget.editor.moveStopToDay(s, oldDay, selectedDay);
      }
      if (changed) _draft.mine = true;
      s
        ..time = _draft.time
        ..length = _draft.length
        ..pinned = _draft.pinned
        ..mine = _draft.mine
        ..note = _draft.note
        ..type = _draft.type;
      if (!inPlan ||
          (selectedDay == oldDay &&
              !widget.editor.dayAt(oldDay).stops.any((x) => x.id == s.id))) {
        widget.editor.insertSorted(widget.editor.dayAt(selectedDay), s);
      }
    });
    Navigator.pop(context);
  }

  Widget _stepper(
    String label,
    String value, {
    required bool canMinus,
    required bool canPlus,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
    VoidCallback? onPick,
  }) {
    return SizedBox(
      height: 60,
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.body)),
          IconButton.filledTonal(
            onPressed: canMinus ? onMinus : null,
            tooltip: '${L10n.down} $label',
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 96,
            child: GestureDetector(
              onTap: onPick,
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          IconButton.filledTonal(
            onPressed: canPlus ? onPlus : null,
            tooltip: '${L10n.up} $label',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _tool({
    required IconData icon,
    required String label,
    required bool? on,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    final active = on == true;
    return Expanded(
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: !enabled
                    ? AppColors.textMuted
                    : active
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTypography.captionSm.copyWith(
                  color: !enabled
                      ? AppColors.textMuted
                      : active
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwapPlaceSheet extends StatelessWidget {
  const _SwapPlaceSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.isEat,
  });

  final String title;
  final List<NamedOption> options;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool isEat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s2,
        AppSpace.s4,
        AppSpace.s3,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Rd63SheetHeader(title: title),
          for (var i = 0; i < options.length; i++)
            _optionRow(
              context,
              options[i],
              selected: i == selected,
              onTap: () {
                onSelected(i);
                Navigator.pop(context);
              },
            ),
          const SizedBox(height: AppSpace.s3),
        ],
      ),
    );
  }

  Widget _optionRow(
    BuildContext context,
    NamedOption o, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s2),
      child: Material(
        color: selected ? AppColors.primaryContainer : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.s2,
              AppSpace.s2,
              AppSpace.s3,
              AppSpace.s2,
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: PlaceImage(name: o.photo, width: 44, height: 44),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${o.distance}, ${money(o.priceVnd)}',
                        style: AppTypography.captionSm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle
                      : isEat
                      ? Icons.restaurant
                      : Icons.bed_outlined,
                  color: selected ? AppColors.primary : AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoveDaySheet extends StatelessWidget {
  const _MoveDaySheet({
    required this.editor,
    required this.dayIndex,
    required this.dayLine,
    required this.onMoved,
  });

  final ItineraryEditor editor;
  final int dayIndex;
  final String Function(int) dayLine;
  final ValueChanged<int> onMoved;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s2,
        AppSpace.s4,
        AppSpace.s3,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Rd63SheetHeader(
            title: '${L10n.moveDayTitle} ${dayIndex + 1}',
            subtitle: L10n.moveDaySub,
          ),
          for (var i = 0; i < editor.days.length; i++)
            if (i != dayIndex)
              _row(
                context,
                title: L10n.toDayN(i + 1),
                subtitle: dayLine(i),
                onTap: () {
                  onMoved(i);
                  Navigator.pop(context);
                },
              ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTypography.captionSm.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoveStopSheet extends StatelessWidget {
  const _MoveStopSheet({
    required this.editor,
    required this.stop,
    required this.fromDay,
    required this.dayLine,
    required this.onMoved,
  });

  final ItineraryEditor editor;
  final Stop stop;
  final int fromDay;
  final String Function(int) dayLine;
  final ValueChanged<int> onMoved;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s2,
        AppSpace.s4,
        AppSpace.s3,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Rd63SheetHeader(title: L10n.moveToOtherDay, subtitle: stop.name),
          for (var i = 0; i < editor.days.length; i++)
            _row(
              context,
              title: '${L10n.dayN} ${i + 1}',
              subtitle: dayLine(i),
              current: i == fromDay,
              onTap: () {
                onMoved(i);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool current,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: current ? null : onTap,
      child: Container(
        color: current
            ? AppColors.primaryContainer
            : AppColors.surface.withValues(alpha: 0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s2,
              vertical: AppSpace.s2,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: current
                              ? AppColors.onPrimaryContainer
                              : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTypography.captionSm.copyWith(
                          color: current
                              ? AppColors.onPrimaryContainer
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (current)
                  Icon(Icons.check, color: AppColors.primary)
                else
                  const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SortDaysSheet extends StatefulWidget {
  const _SortDaysSheet({
    required this.editor,
    required this.dayIndex,
    required this.dayLine,
    required this.onMoved,
    required this.onAddFirst,
    required this.onAddLast,
  });

  final ItineraryEditor editor;
  final int dayIndex;
  final String Function(int) dayLine;
  final void Function(int, int) onMoved;
  final VoidCallback onAddFirst;
  final VoidCallback onAddLast;

  @override
  State<_SortDaysSheet> createState() => _SortDaysSheetState();
}

class _SortDaysSheetState extends State<_SortDaysSheet> {
  @override
  Widget build(BuildContext context) {
    final days = widget.editor.days;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s2,
        AppSpace.s4,
        AppSpace.s3,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Rd63SheetHeader(title: L10n.tripDaysTitle),
          for (var i = 0; i < days.length; i++)
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${L10n.dayN} ${i + 1} · ${widget.dayLine(i)} · ${days[i].stops.length} ${L10n.activities}',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: i == 0
                      ? null
                      : () => setState(() => widget.onMoved(i, i - 1)),
                  tooltip: L10n.raiseDay(i + 1),
                  icon: const Icon(Icons.keyboard_arrow_up),
                ),
                IconButton(
                  onPressed: i == days.length - 1
                      ? null
                      : () => setState(() => widget.onMoved(i, i + 1)),
                  tooltip: L10n.lowerDay(i + 1),
                  icon: const Icon(Icons.keyboard_arrow_down),
                ),
              ],
            ),
          const SizedBox(height: AppSpace.s2),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: L10n.addDayFirst,
                  variant: AppButtonVariant.tonal,
                  onPressed: () {
                    widget.onAddFirst();
                    Navigator.pop(context);
                  },
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: AppButton(
                  label: L10n.addDayLast,
                  variant: AppButtonVariant.tonal,
                  onPressed: () {
                    widget.onAddLast();
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegModesSheet extends StatelessWidget {
  const _LegModesSheet({
    required this.from,
    required this.to,
    required this.km,
    required this.onSelected,
    this.onSeeDetails,
  });

  final Stop from;
  final Stop to;
  final double km;
  final ValueChanged<LegMode> onSelected;
  final VoidCallback? onSeeDetails;

  @override
  Widget build(BuildContext context) {
    final current = from.leg;
    final minutes = current == null
        ? (to.time - from.time - from.length).clamp(5, 60)
        : current.minutesFor(km);
    final cost = current?.costFor(km);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s2,
        AppSpace.s4,
        AppSpace.s3,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Rd63SheetHeader(
              title: from.name,
              subtitle:
                  '${clock(from.time + from.length)} → ${clock(to.time)} · ${to.name}',
            ),
            Row(
              children: [
                Expanded(
                  child: _fact(L10n.timeShort, '$minutes ${L10n.minutesShort}'),
                ),
                Expanded(
                  child: _fact(
                    L10n.kmShort,
                    '${km.toString().replaceAll('.', ',')} km',
                  ),
                ),
                Expanded(
                  child: _fact(
                    L10n.costShort,
                    cost == null
                        ? L10n.legUnknown
                        : cost == 0
                        ? L10n.freeShort
                        : money(cost),
                  ),
                ),
              ],
            ),
            _group(context, L10n.inCity, LegMode.cityOrder, current),
            _group(context, L10n.goFar, LegMode.farOrder, current),
            Text(
              L10n.legEstimate,
              style: AppTypography.captionSm.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            if (onSeeDetails != null) ...[
              const SizedBox(height: AppSpace.s2),
              AppButton(
                key: const ValueKey('rd63SeeLeg'),
                label: L10n.seeLeg,
                icon: Icons.route_outlined,
                variant: AppButtonVariant.tonal,
                block: true,
                onPressed: () {
                  final see = onSeeDetails;
                  if (see == null) return;
                  Navigator.pop(context);
                  see();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _fact(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.captionSm.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );

  Widget _group(
    BuildContext context,
    String label,
    List<LegMode> modes,
    LegMode? current,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: AppSpace.s2),
      Text(
        label,
        style: AppTypography.captionSm.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
      Wrap(
        spacing: AppSpace.s2,
        runSpacing: AppSpace.s2,
        children: [
          for (final m in modes) _mode(context, m, selected: current == m),
        ],
      ),
    ],
  );

  Widget _mode(BuildContext context, LegMode m, {required bool selected}) {
    return Semantics(
      button: true,
      selected: selected,
      child: AppChip(
        label: _legName(m),
        selected: selected,
        onPressed: () {
          onSelected(m);
          Navigator.pop(context);
        },
      ),
    );
  }

  String _legName(LegMode m) => switch (m) {
    LegMode.walk => 'Đi bộ',
    LegMode.motorbike => 'Xe máy',
    LegMode.car => 'Ô tô',
    LegMode.coach => 'Xe khách',
    LegMode.train => 'Tàu hoả',
    LegMode.boat => 'Tàu thuỷ',
    LegMode.plane => 'Máy bay',
    LegMode.taxi => 'Taxi, xe công nghệ',
  };
}
