import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../data/itinerary_mock_data.dart';
import '../rd63/rd63_editor.dart';
import '../rd63/rd63_widgets.dart';
import 'rd58_data.dart';

abstract final class Rd58Overlays {
  static Future<T?> open<T>(BuildContext context, Widget child) => showAppSheet<T>(
        context: context,
        isScrollControlled: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s4),
          child: child,
        ),
      );

  static Future<void> leg(
    BuildContext context, {
    required Stop from,
    required Stop to,
    required double km,
    required ValueChanged<LegMode> onSelected,
    required VoidCallback onPlanDeparture,
    required VoidCallback onDirections,
  }) =>
    open<void>(
      context,
      _LegSheet(
        from: from,
        to: to,
        km: km,
        onSelected: onSelected,
        onPlanDeparture: onPlanDeparture,
        onDirections: onDirections,
      ),
    );

  static Future<void> move(
    BuildContext context, {
    required TripMove move,
    required int dayIndex,
    required ValueChanged<String> onPickFrom,
    required ValueChanged<String> onPickTo,
    required ValueChanged<LegMode> onMode,
    required VoidCallback onDeparture,
    required VoidCallback onArrival,
    required ValueChanged<String> onNote,
    required VoidCallback onSave,
    VoidCallback? onDelete,
  }) =>
    open<void>(
      context,
      _MoveSheet(
        move: move,
        dayIndex: dayIndex,
        onPickFrom: onPickFrom,
        onPickTo: onPickTo,
        onMode: onMode,
        onDeparture: onDeparture,
        onArrival: onArrival,
        onNote: onNote,
        onSave: onSave,
        onDelete: onDelete,
      ),
    );

  static Widget moveRow(
    TripMove m, {
    required int dayIndex,
    required List<Stop> stops,
    required VoidCallback onTap,
  }) =>
      _MoveRow(move: m, dayIndex: dayIndex, stops: stops, onTap: onTap);
}

class _LegSheet extends StatelessWidget {
  const _LegSheet({
    required this.from,
    required this.to,
    required this.km,
    required this.onSelected,
    required this.onPlanDeparture,
    required this.onDirections,
  });

  final Stop from;
  final Stop to;
  final double km;
  final ValueChanged<LegMode> onSelected;
  final VoidCallback onPlanDeparture;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final minutes = Rd58Data.minutesOf(from.leg, km);
    final late = minutes == null ? 0 : from.time + from.length + minutes - to.time;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd63SheetHeader(title: L10n.travelTime),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height - AppMetrics.sheetViewport),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _timeline(from, to),
                  if (late > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.s2),
                      child: Rd63WarningBox(warnings: [
                        L10n.lateArrivalWarning(
                          clock(from.time + from.length + minutes!),
                          long(late),
                        ),
                      ]),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s3),
                    child: _facts(minutes, km, Rd58Data.costOf(from.leg, km)),
                  ),
                  if (minutes != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.s2),
                      child: Text(L10n.legEstimate, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s3),
                    child: Text(L10n.inCity, style: AppTypography.titleSm),
                  ),
                  for (final m in LegMode.cityOrder)
                    _vehicle(context, m, from.leg, km),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s3),
                    child: Text(L10n.goFar, style: AppTypography.titleSm),
                  ),
                  for (final m in LegMode.farOrder)
                    _vehicle(context, m, from.leg, km),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s2),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  key: const ValueKey('rd58PlanDeparture'),
                  label: L10n.planDeparture,
                  variant: AppButtonVariant.tonal,
                  onPressed: onPlanDeparture,
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: AppButton(
                  label: L10n.directions,
                  icon: Icons.navigation_outlined,
                  onPressed: onDirections,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timeline(Stop from, Stop to) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: AppMetrics.dotSmall,
                  height: AppMetrics.dotSmall,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.primary, width: AppSpace.s1 - 1)),
                ),
                Container(width: AppSpace.s1 - 1, height: AppMetrics.icon + AppSpace.s1, color: AppColors.primary),
                Container(width: AppMetrics.dotSmall, height: AppMetrics.dotSmall, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.primary)),
              ],
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(from.name, style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  Text('${L10n.doneAt} ${clock(from.time + from.length)}', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: AppSpace.s3),
                  Text(to.name, style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  Text('${L10n.startTime}: ${clock(to.time)}', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _facts(int? minutes, double km, int? cost) => Container(
        padding: const EdgeInsets.all(AppSpace.s4),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        ),
        child: Row(
          children: [
            Expanded(child: _fact(L10n.timeShort, minutes == null ? L10n.notDetermined : long(minutes))),
            Expanded(child: _fact(L10n.kmShort, km <= 0 ? L10n.notDetermined : '$km km')),
            Expanded(child: _fact(L10n.costShort, ItineraryMockData.moveFeeLabel(cost))),
          ],
        ),
      );

  Widget _fact(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s1 - 2),
          Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        ],
      );

  Widget _vehicle(BuildContext context, LegMode mode, LegMode? selected, double km) {
    final isSelected = selected == mode;
    final t = minutesOf(mode, km);
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        key: ValueKey('rd58Vehicle${mode.index}'),
        onTap: () {
          onSelected(mode);
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin + 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
            decoration: isSelected
                ? BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.lg))
                : null,
            child: Row(
              children: [
                Icon(ItineraryMockData.legIcon(mode), size: AppMetrics.icon, color: AppColors.primary),
                const SizedBox(width: AppSpace.s3),
                Expanded(child: Text(ItineraryMockData.legLabel(mode), style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                Text(t == null ? L10n.notDetermined : long(t), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int? minutesOf(LegMode? mode, double km) {
    if (mode == null || km <= 0) return null;
    final m = mode.minutesFor(km);
    return m > 0 ? m : null;
  }
}

class _MoveSheet extends StatefulWidget {
  const _MoveSheet({
    required this.move,
    required this.dayIndex,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onMode,
    required this.onDeparture,
    required this.onArrival,
    required this.onNote,
    required this.onSave,
    this.onDelete,
  });

  final TripMove move;
  final int dayIndex;
  final ValueChanged<String> onPickFrom;
  final ValueChanged<String> onPickTo;
  final ValueChanged<LegMode> onMode;
  final VoidCallback onDeparture;
  final VoidCallback onArrival;
  final ValueChanged<String> onNote;
  final VoidCallback onSave;
  final VoidCallback? onDelete;

  @override
  State<_MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends State<_MoveSheet> {
  late final TextEditingController _noteController = TextEditingController(text: widget.move.note);
  final ScrollController _modesController = ScrollController();
  BuildContext? _selectedModeContext;

  @override
  void initState() {
    super.initState();
    // Phương tiện đang chọn luôn thấy trọn trong hàng (show58 của prototype).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _selectedModeContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(ctx, alignment: 0.05, duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
      }
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    _modesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final move = widget.move;
    final bad = move.arrival <= move.time;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIconButton(onPressed: widget.onDelete, label: L10n.deleteMove, icon: Icons.delete_outline),
              Expanded(
                child: Rd63SheetHeader(title: widget.onDelete == null ? L10n.addMove : L10n.editMove),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height - AppMetrics.sheetViewport),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _endRow(Icons.my_location, L10n.fromPlace, move.from, L10n.chooseOrigin, () => widget.onPickFrom(move.from), 'rd58From'),
                  _endRow(Icons.place_outlined, L10n.toPlace, move.to, L10n.chooseDestination, () => widget.onPickTo(move.to), 'rd58To'),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s3),
                    child: Text(L10n.transport, style: AppTypography.titleSm),
                  ),
                  SizedBox(
                    height: AppMetrics.chipStrip,
                    child: SingleChildScrollView(
                      key: const ValueKey('rd58Modes'),
                      controller: _modesController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                      child: Row(
                        children: [
                          for (final mode in [...LegMode.cityOrder, ...LegMode.farOrder]) ...[
                            Builder(
                              builder: (ctx) {
                                if (move.mode == mode) _selectedModeContext = ctx;
                                return AppChip(
                                  key: ValueKey('rd58Mode${mode.index}'),
                                  icon: ItineraryMockData.legIcon(mode),
                                  label: ItineraryMockData.legLabel(mode),
                                  selected: move.mode == mode,
                                  onPressed: () => widget.onMode(mode),
                                );
                              },
                            ),
                            const SizedBox(width: AppSpace.s2),
                          ],
                        ],
                      ),
                    ),
                  ),
                  _whenRow(L10n.departAt, move.time, widget.dayIndex, widget.onDeparture, 'rd58Departure'),
                  _whenRow(L10n.arriveAt, move.arrival, widget.dayIndex + (move.arrival ~/ 1440), widget.onArrival, 'rd58Arrival'),
                  if (bad)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.s2),
                      child: Rd63WarningBox(warnings: const [L10n.arrivalAfterDeparture]),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s3),
                    child: TextField(
                      key: const ValueKey('rd58Note'),
                      maxLength: AppMetrics.noteMax.toInt(),
                      controller: _noteController,
                      onChanged: widget.onNote,
                      decoration: InputDecoration(
                        hintText: L10n.moveNoteHint,
                        filled: true,
                        fillColor: AppColors.surfaceVariant,
                        border: InputBorder.none,
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppMetrics.cardRadius), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppMetrics.cardRadius), borderSide: BorderSide.none),
                      ),
                      style: AppTypography.body,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s4),
          AppButton(
            key: const ValueKey('rd58SaveMove'),
            label: L10n.saveMove,
            block: true,
            onPressed: move.from.trim().isEmpty || move.to.trim().isEmpty || bad ? null : widget.onSave,
          ),
        ],
      ),
    );
  }

  Widget _endRow(IconData icon, String label, String value, String placeholder, VoidCallback onTap, String key) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s2),
        child: Semantics(
          button: true,
          label: '$label: ${value.isEmpty ? placeholder : value}',
          child: InkWell(
            key: ValueKey(key),
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppMetrics.tileMin),
              child: Container(
                padding: const EdgeInsets.all(AppSpace.s4),
                decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppMetrics.cardRadius)),
                child: Row(
                  children: [
                    Container(
                      width: AppSize.touchMin,
                      height: AppSize.touchMin,
                      decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(AppMetrics.iconRadius)),
                      child: Icon(icon, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(label, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                          Text(value.isEmpty ? placeholder : value, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: value.isEmpty ? AppColors.textMuted : AppColors.textPrimary)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _whenRow(String label, int totalMinutes, int day, VoidCallback onTap, String key) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s2),
        child: Semantics(
          button: true,
          label: '$label: ${clock(totalMinutes % 1440)}',
          child: InkWell(
            key: ValueKey(key),
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppMetrics.tileMin),
              child: Container(
                padding: const EdgeInsets.all(AppSpace.s4),
                decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppMetrics.cardRadius)),
                child: Row(
                  children: [
                    Container(
                      width: AppSize.touchMin,
                      height: AppSize.touchMin,
                      decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(AppMetrics.iconRadius)),
                      child: Icon(Icons.access_time, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(label, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                          Text(clock(totalMinutes % 1440), style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(L10n.dayN, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        Text(' ${day + 1}', style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      ],
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _MoveRow extends StatelessWidget {
  const _MoveRow({
    required this.move,
    required this.dayIndex,
    required this.stops,
    required this.onTap,
  });

  final TripMove move;
  final int dayIndex;
  final List<Stop> stops;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final warnings = ItineraryEditor.moveWarnings(move, stops);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s2, 0, AppSpace.s4, AppSpace.s3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Padding(
              padding: const EdgeInsets.only(top: AppMetrics.cardRadius),
              child: Text(clock(move.time), style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              button: true,
              label: '${move.from} ${move.to}',
              child: InkWell(
                key: ValueKey('rd58Move${move.id}'),
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s3, AppSpace.s4, AppSpace.s3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: AppMetrics.iconBox,
                        height: AppMetrics.iconBox,
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppMetrics.iconRadius)),
                        child: Icon(ItineraryMockData.legIcon(move.mode), color: AppColors.primary),
                      ),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(move.from, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            Row(
                              children: [
                                Icon(Icons.arrow_right_alt, size: AppMetrics.icon - AppSpace.s1, color: AppColors.primary),
                                Flexible(child: Text(move.to, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                              ],
                            ),
                            Text(
                              '${ItineraryMockData.legLabel(move.mode)} · ${L10n.arriveAt} ${ItineraryMockData.travelTimeSummary(move.arrival, move.arrival ~/ 1440)}',
                              style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                            ),
                            if (warnings.isNotEmpty) ...[
                              const SizedBox(height: AppSpace.s1),
                              Rd63WarningBox(warnings: warnings),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
