import 'package:flutter/material.dart';

import '../../../../app/app_state.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/time_wheel.dart';
import '../../data/itinerary_mock_data.dart';
import '../rd63/rd63_editor.dart';
import '../rd63/rd63_widgets.dart';
import '../rd58/rd58_data.dart';
import '../rd58/rd58_overlays.dart';

class Rd58Flow {
  Rd58Flow(this.context, this.editor, this.dayIndex, this.nextId);

  final BuildContext context;
  final ItineraryEditor editor;
  final int dayIndex;
  final int nextId;

  Trip get _trip {
    for (final t in AppScope.read(context).trips) {
      if (identical(t.days, editor.days)) return t;
    }
    return AppScope.read(context).trips.first;
  }

  void _commit(VoidCallback change) {
    if (!context.mounted) return;
    change();
    for (final d in editor.days) {
      d.moves.sort((a, b) => a.time.compareTo(b.time));
    }
    AppScope.read(context).syncItinerary(_trip, editor);
  }

  void _toast(String message, [VoidCallback? undo]) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      action: undo == null ? null : SnackBarAction(label: L10n.undo, onPressed: undo),
    ));
  }

  Future<void> showLeg(Stop from, Stop to, {required VoidCallback onDirections}) {
    final km = editor.kmOf(from, to);
    var chosen = from.leg;
    return Rd58Overlays.leg(
      context,
      from: from,
      to: to,
      km: km,
      onSelected: (mode) {
        chosen = mode;
        _commit(() => from.leg = mode);
      },
      onPlanDeparture: () {
        Navigator.pop(context);
        final start = from.time + from.length;
        openMove(
          TripMove(
            id: nextId,
            from: from.name,
            to: to.name,
            mode: chosen ?? LegMode.taxi,
            time: start,
            arrival: start + (Rd58Data.minutesOf(chosen, km) ?? 60),
            distanceKm: km,
          ),
        );
      },
      onDirections: () {
        Navigator.pop(context);
        onDirections();
      },
    );
  }

  Future<void> addMove({required int start}) => openMove(
        TripMove(
          id: nextId,
          from: '',
          to: '',
          mode: LegMode.motorbike,
          time: start,
          arrival: start + 60,
        ),
      );

  Future<void> editMove(TripMove original) => openMove(original.clone(), original: original);

  Future<void> openMove(TripMove draft, {TripMove? original}) async {
    await _presentMove(draft, original: original);
  }

  Future<void> _presentMove(TripMove draft, {TripMove? original}) async {
    await Rd58Overlays.move(
      context,
      move: draft,
      dayIndex: draft.time ~/ 1440,
      onPickFrom: (_) => _pickPlace(draft, original: original, isFrom: true),
      onPickTo: (_) => _pickPlace(draft, original: original, isFrom: false),
      onMode: (mode) {
        Navigator.pop(context);
        draft.mode = mode;
        draft.distanceKm = Rd58Data.distanceOf(draft.from, draft.to);
        _presentMove(draft, original: original);
      },
      onDeparture: () => _pickTime(draft, original: original, isDeparture: true),
      onArrival: () => _pickTime(draft, original: original, isDeparture: false),
      onNote: (v) => draft.note = v,
      onSave: () {
        Navigator.pop(context);
        final target = draft.time ~/ 1440;
        final valid = target >= 0 && target < editor.days.length;
        _commit(() {
          if (original != null) editor.dayAt(original.time ~/ 1440).moves.remove(original);
          if (valid) editor.days[target].moves.add(draft);
        });
        _toast(original == null ? L10n.moveAddedTo(valid ? target : dayIndex) : L10n.moveSaved);
      },
      onDelete: original == null
          ? null
          : () {
              Navigator.pop(context);
              final snapshot = original.clone();
              _commit(() => editor.dayAt(original.time ~/ 1440).moves.remove(original));
              _toast(L10n.moveDeleted, () => _commit(() => editor.dayAt(snapshot.time ~/ 1440).moves.add(snapshot)));
            },
    );
  }

  Future<void> _pickPlace(TripMove draft, {TripMove? original, required bool isFrom}) async {
    final queryController = TextEditingController();
    String query = '';
    final picked = await showAppSheet<String>(
      context: context,
      child: _PickPlaceSheet(
        isFrom: isFrom,
        initial: query,
        controller: queryController,
        groups: (q) => Rd58Data.groups(
          city: editor.city,
          dayIndex: draft.time ~/ 1440,
          days: editor.days,
          other: isFrom ? draft.to : draft.from,
          query: q,
        ),
        onChanged: (v) => query = v,
      ),
    );
    queryController.dispose();
    if (picked == null || !context.mounted) return;
    Navigator.pop(context);
    if (isFrom) {
      draft.from = picked;
    } else {
      draft.to = picked;
    }
    draft.distanceKm = Rd58Data.distanceOf(draft.from, draft.to);
    _presentMove(draft, original: original);
  }

  Future<void> _pickTime(TripMove draft, {TripMove? original, required bool isDeparture}) async {
    final current = isDeparture ? draft.time : draft.arrival;
    final picked = await _timeAndDay(
      initialTime: current,
      initialDay: current ~/ 1440,
      firstSelectableDay: isDeparture ? 0 : dayIndex,
    );
    if (picked == null || !context.mounted) return;
    Navigator.pop(context);
    if (isDeparture) {
      final delta = picked - draft.time;
      draft.time = picked;
      draft.arrival += delta;
    } else {
      draft.arrival = picked;
    }
    _presentMove(draft, original: original);
  }

  Future<int?> _timeAndDay({
    required int initialTime,
    required int initialDay,
    required int firstSelectableDay,
  }) async {
    final chosen = await showTimeWheel(context, initial: initialTime % 1440);
    if (chosen == null || !context.mounted) return null;
    final result = await showAppSheet<(String, int)>(
      context: context,
      child: _DayPickerSheet(
        time: chosen,
        day: initialDay,
        dayCount: editor.days.length,
        firstSelectableDay: firstSelectableDay,
      ),
    );
    if (result == null || !context.mounted) return null;
    return chosen + result.$2 * 1440;
  }
}

class _PickPlaceSheet extends StatefulWidget {
  const _PickPlaceSheet({
    required this.isFrom,
    required this.initial,
    required this.controller,
    required this.groups,
    required this.onChanged,
  });

  final bool isFrom;
  final String initial;
  final TextEditingController controller;
  final List<(String title, List<String> places)> Function(String) groups;
  final ValueChanged<String> onChanged;

  @override
  State<_PickPlaceSheet> createState() => _PickPlaceSheetState();
}

class _PickPlaceSheetState extends State<_PickPlaceSheet> {
  late String _query = widget.initial;

  @override
  Widget build(BuildContext context) {
    final groups = widget.groups(_query);
    final all = groups.expand((g) => g.$2);
    final exact = all.any((n) => Rd58Data.bare(n) == Rd58Data.bare(_query));
    final custom = _query.trim().isNotEmpty && !exact;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd63SheetHeader(title: L10n.choosePlaceTitle(widget.isFrom)),
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.s3),
          child: TextField(
            key: const ValueKey('rd58PlaceQuery'),
            controller: widget.controller,
            onChanged: (v) => setState(() {
              _query = v;
              widget.onChanged(v);
            }),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: L10n.searchOrTypeName,
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: InputBorder.none,
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
            style: AppTypography.body,
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: AppMetrics.pickerMax),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (custom)
                  _placeRow(Icons.add, '${L10n.useCustomPlace} “${_query.trim()}”', null, () => Navigator.pop(context, _query.trim()), 'rd58CustomPlace'),
                for (final group in groups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, AppSpace.s3, 0, AppSpace.s1),
                    child: Text(group.$1, style: AppTypography.titleSm),
                  ),
                  for (final name in group.$2)
                    _placeRow(
                      ItineraryMockData.placeIcon(name),
                      name,
                      ItineraryMockData.addresses[name],
                      () => Navigator.pop(context, name),
                      'rd58Place-$name',
                    ),
                ],
                const SizedBox(height: AppSpace.s2),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _placeRow(IconData icon, String title, String? subtitle, VoidCallback onTap, String key) => Semantics(
        button: true,
        label: title,
        child: InkWell(
          key: ValueKey(key),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppMetrics.tileMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s2),
              child: Row(
                children: [
                  Container(
                    width: AppMetrics.iconBox,
                    height: AppMetrics.iconBox,
                    decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppMetrics.iconRadius)),
                    child: Icon(icon, color: AppColors.primary),
                  ),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        if (subtitle != null && subtitle.isNotEmpty)
                          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _DayPickerSheet extends StatelessWidget {
  const _DayPickerSheet({
    required this.time,
    required this.day,
    required this.dayCount,
    required this.firstSelectableDay,
  });

  final int time;
  final int day;
  final int dayCount;
  final int firstSelectableDay;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dayCount > 1)
          SizedBox(
            height: AppMetrics.tileMin,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dayCount - firstSelectableDay,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
              itemBuilder: (_, i) {
                final d = firstSelectableDay + i;
                return AppChip(
                  key: ValueKey('rd58Day$d'),
                  label: ItineraryMockData.dayOf(d),
                  selected: d == day,
                  onPressed: () => Navigator.pop(context, ('day', d)),
                );
              },
            ),
          ),
        const SizedBox(height: AppSpace.s2),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: L10n.back,
                variant: AppButtonVariant.tonal,
                onPressed: () => Navigator.pop(context, ('back', day)),
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            Expanded(
              child: AppButton(
                key: const ValueKey('rd58TimeConfirm'),
                label: '${L10n.done}: ${clock(time)}',
                onPressed: () => Navigator.pop(context, ('ok', day)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
