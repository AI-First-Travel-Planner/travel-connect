import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/time_wheel.dart';
import '../../data/itinerary_mock_data.dart';
import '../rd63/rd63_editor.dart';
import '../../../../core/models/models.dart';

class Rd18AddArgs {
  const Rd18AddArgs({
    required this.name,
    this.city = '',
    this.dayIndex = 0,
    this.startMinutes = 540,
    this.open,
    this.length,
    this.placeType,
    this.at,
    this.dayCount = 1,
    this.note = '',
  });

  final String name;
  final String city;
  final int dayIndex;
  final int startMinutes;
  final (int, int)? open;
  final int? length;
  final int? placeType;
  final (int, int)? at;
  final int dayCount;
  final String note;
}

class Rd18AddResult {
  const Rd18AddResult({
    required this.name,
    required this.mode,
    required this.dayIndex,
    required this.time,
    required this.length,
    required this.placeType,
    required this.note,
    required this.at,
  });

  final String name;
  final int mode;
  final int dayIndex;
  final int time;
  final int length;
  final int placeType;
  final String note;
  final (int, int)? at;
}

Future<Rd18AddResult?> showRd18AddSheet(
  BuildContext context, {
  required ItineraryEditor editor,
  required Rd18AddArgs args,
}) {
  return showAppSheet<Rd18AddResult>(
    context: context,
    child: Rd18AddSheet(editor: editor, args: args),
  );
}

class Rd18AddSheet extends StatefulWidget {
  const Rd18AddSheet({
    super.key,
    required this.editor,
    required this.args,
  });

  final ItineraryEditor editor;
  final Rd18AddArgs args;

  @override
  State<Rd18AddSheet> createState() => _Rd18AddSheetState();
}

class _Rd18AddSheetState extends State<Rd18AddSheet> {
  int _mode = 0;
  int _day = 0;
  int _time = 540;
  int? _length;
  int _type = 3;
  late final TextEditingController _note;

  (int, int)? get _open => widget.args.open ?? ItineraryMockData.openHoursOf(widget.args.name);

  List<String> get _warnings {
    if (_mode != 0) return const [];
    final probe = Stop(
      id: -1,
      name: widget.args.name,
      time: _time,
      length: _length ?? 0,
      kind: ItineraryEditor.kindOfType(_type),
      address: '',
      openHours: _open,
    );
    final day = widget.editor.dayAt(_day).stops;
    return [
      for (final x in day)
        if (ItineraryEditor.clashes(probe, x)) L10n.clashWith(x.name),
      if (_open == null)
        L10n.noOpenHoursShort
      else if (_time < _open!.$1 || _time + (_length ?? 0) > _open!.$2)
        L10n.outsideHoursRange(clock(_open!.$1), clock(_open!.$2)),
    ];
  }

  int? get _suggestion {
    if (_mode != 0 || _length == null || _length == 0) return null;
    final probe = Stop(
      id: -1,
      name: widget.args.name,
      time: _time,
      length: _length!,
      kind: ItineraryEditor.kindOfType(_type),
      address: '',
      openHours: _open,
    );
    return widget.editor.freeTime(probe, widget.editor.dayAt(_day).stops);
  }

  bool get _canSubmit {
    if (_mode != 0) return true;
    final len = _length;
    if (len == null || len <= 0) return false;
    return !_warnings.any((w) => !w.startsWith(L10n.noOpenHoursShort));
  }

  Future<void> _pickTime() async {
    final picked = await showTimeWheel(context, initial: _time);
    if (picked == null || !mounted) return;
    setState(() => _time = picked.clamp(0, 1425));
  }

  void _submit() {
    if (!_canSubmit) return;
    Navigator.pop(context, Rd18AddResult(
      name: widget.args.name,
      mode: _mode,
      dayIndex: _day,
      time: _mode == 0 ? _time : 0,
      length: _length ?? 0,
      placeType: _type,
      note: _note.text.trim(),
      at: widget.args.at,
    ));
  }

  @override
  void initState() {
    super.initState();
    _day = widget.args.dayIndex.clamp(0, widget.editor.days.length - 1);
    _time = widget.args.startMinutes.clamp(0, 1425);
    _type = widget.args.placeType ?? 3;
    _length = widget.args.length;
    _note = TextEditingController(text: widget.args.note);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final warnings = _warnings;
    final suggestion = _suggestion;
    final city = widget.args.city.isEmpty ? widget.editor.city : widget.args.city;
    final days = widget.editor.days.length;
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.92),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(L10n.addPlaceTitle, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpace.s1),
                    Text(widget.args.name, style: AppTypography.caption.copyWith(color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: L10n.close,
                icon: const Icon(Icons.close),
                color: AppColors.textPrimary,
                constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
              ),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpace.s3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.luggage_outlined, color: AppColors.primary),
                        const SizedBox(width: AppSpace.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(L10n.tripCard, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                              Text(city, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              Text('$days ${L10n.dayN}', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _heading(L10n.addStep),
                  Wrap(
                    spacing: AppSpace.s2,
                    runSpacing: AppSpace.s2,
                    children: [
                      for (var k = 0; k < 3; k++)
                        _chip(
                          label: switch (k) {
                            0 => L10n.addAsDay,
                            1 => L10n.addAsIdea,
                            _ => L10n.addAsSpare,
                          },
                          selected: _mode == k,
                          filled: true,
                          onTap: () => setState(() => _mode = k),
                        ),
                    ],
                  ),
                  if (_mode == 0) ...[
                    _heading(L10n.chooseDay),
                    SizedBox(
                      height: 60,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.editor.days.length,
                        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                        itemBuilder: (_, i) {
                          final selected = i == _day;
                          return Semantics(
                            button: true,
                            selected: selected,
                            label: '${L10n.dayN} ${i + 1}',
                            child: Material(
                              color: selected ? AppColors.primary : AppColors.surfaceVariant,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
                              child: InkWell(
                                onTap: () => setState(() => _day = i),
                                borderRadius: BorderRadius.circular(AppRadius.lg),
                                child: SizedBox(
                                  width: 56,
                                  height: 60,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(L10n.dayN, style: AppTypography.captionSm.copyWith(color: selected ? AppColors.onPrimary : AppColors.textSecondary)),
                                      Text('${i + 1}', style: AppTypography.titleSm.copyWith(color: selected ? AppColors.onPrimary : AppColors.textPrimary)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    _heading(L10n.startAt),
                    Material(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: InkWell(
                        onTap: _pickTime,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: SizedBox(
                          height: 56,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
                            child: Row(
                              children: [
                                Icon(Icons.access_time, color: AppColors.primary),
                                const SizedBox(width: AppSpace.s2),
                                Text(clock(_time), style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                const Spacer(),
                                Icon(Icons.chevron_right, color: AppColors.textMuted),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (warnings.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.s2),
                      Rd18WarningBox(warnings: warnings),
                    ],
                    if (suggestion != null && warnings.any((w) => !w.startsWith(L10n.noOpenHoursShort))) ...[
                      const SizedBox(height: AppSpace.s2),
                      AppButton(
                        label: L10n.changeTo(clock(suggestion)),
                        variant: AppButtonVariant.tonal,
                        onPressed: () => setState(() => _time = suggestion),
                      ),
                    ],
                    _heading(L10n.stayLength),
                    if (_length == null || _length == 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.s2),
                        child: Text(L10n.noLengthHint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      ),
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [
                        for (final m in ItineraryMockData.durations)
                          _chip(
                            label: long(m),
                            selected: _length == m,
                            onTap: () => setState(() {
                              _length = m;
                              _time = _time.clamp(0, 1425 - m);
                            }),
                          ),
                      ],
                    ),
                  ],
                  _heading(L10n.placeType),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisExtent: 72,
                      crossAxisSpacing: AppSpace.s2,
                      mainAxisSpacing: AppSpace.s2,
                    ),
                    itemCount: ItineraryMockData.kinds.length,
                    itemBuilder: (_, i) {
                      final k = ItineraryMockData.kinds[i];
                      final selected = _type == i;
                      return Semantics(
                        selected: selected,
                        child: Material(
                          color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            side: selected ? BorderSide(color: AppColors.primary, width: 2) : BorderSide.none,
                          ),
                          child: InkWell(
                            onTap: () => setState(() => _type = i),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(k.icon, size: 22, color: selected ? AppColors.onPrimaryContainer : AppColors.primary),
                                const SizedBox(height: AppSpace.s1),
                                Text(k.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: AppTypography.micro.copyWith(
                                      color: selected ? AppColors.onPrimaryContainer : AppColors.textSecondary,
                                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                                    )),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  _heading(L10n.whatHere),
                  TextField(
                    controller: _note,
                    minLines: 2,
                    maxLines: 3,
                    style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: L10n.whatHereHint,
                      hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s3),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s3),
                ],
              ),
            ),
          ),
          AppButton(
            key: const ValueKey('rd18AddSubmit'),
            label: L10n.addToTrip,
            block: true,
            onPressed: _canSubmit ? _submit : null,
          ),
        ],
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s3, bottom: AppSpace.s2),
        child: Text(text, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      );

  Widget _chip({
    required String label,
    required bool selected,
    bool filled = false,
    required VoidCallback onTap,
  }) {
    final fg = selected
        ? filled
            ? AppColors.onPrimary
            : AppColors.primary
        : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? filled
                ? AppColors.primary
                : AppColors.primaryContainer
            : AppColors.surfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: selected && !filled ? BorderSide(color: AppColors.primary) : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
              child: Text(label, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: fg)),
            ),
          ),
        ),
      ),
    );
  }
}

class Rd18WarningBox extends StatelessWidget {
  const Rd18WarningBox({super.key, required this.warnings});

  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.s2),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final w in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s1),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, size: 17, color: AppColors.warning),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(
                    child: Text(w, style: AppTypography.captionSm.copyWith(
                      color: AppColors.onWarningContainer,
                      fontWeight: FontWeight.w600,
                    )),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
