import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/models/models.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/time_wheel.dart';
import '../../data/itinerary_mock_data.dart';
import 'rd63_editor.dart';
import 'rd63_widgets.dart';

class Rd63AddArgs {
  const Rd63AddArgs({
    required this.name,
    required this.photo,
    this.kind = StopKind.spot,
    this.ideaIndex,
    this.spareIndex,
    this.placeType = 3,
    this.duration,
  });

  final String name;
  final String? photo;
  final StopKind kind;
  final int? ideaIndex;
  final int? spareIndex;
  final int placeType;
  final int? duration;
}

class Rd63AddResult {
  const Rd63AddResult({
    required this.args,
    required this.mode,
    required this.dayIndex,
    required this.time,
    required this.length,
    required this.placeType,
    required this.note,
  });

  final Rd63AddArgs args;

  /// 0 = xếp vào ngày, 1 = chưa xác định ngày giờ, 2 = dự phòng.
  final int mode;
  final int dayIndex;
  final int time;
  final int length;
  final int placeType;
  final String note;
}

/// RD-63m + RD-63n: tấm thêm một nơi vào chuyến đi, với 3 lựa chọn và bánh xe giờ.
Future<Rd63AddResult?> showRd63AddSheet(
  BuildContext context, {
  required ItineraryEditor editor,
  required Rd63AddArgs args,
  required int dayIndex,
  required int startMinutes,
}) {
  final noteController = TextEditingController();
  return showAppSheet<Rd63AddResult>(
    context: context,
    child: _AddStopSheet(
      editor: editor,
      args: args,
      initialDay: dayIndex,
      initialTime: startMinutes,
      noteController: noteController,
    ),
  );
}

class _AddStopSheet extends StatefulWidget {
  const _AddStopSheet({
    required this.editor,
    required this.args,
    required this.initialDay,
    required this.initialTime,
    required this.noteController,
  });

  final ItineraryEditor editor;
  final Rd63AddArgs args;
  final int initialDay;
  final int initialTime;
  final TextEditingController noteController;

  @override
  State<_AddStopSheet> createState() => _AddStopSheetState();
}

class _AddStopSheetState extends State<_AddStopSheet> {
  late int _mode = 0;
  late int _day = widget.initialDay;
  late int _time = widget.initialTime.clamp(0, 1320);
  late int _length = widget.args.duration ?? ItineraryMockData.suggestedLength(widget.args.name) ?? 60;
  late int _type = widget.args.placeType;
  bool _saving = false;

  List<String> get _warnings {
    final probe = Stop(id: -1, name: widget.args.name, time: _time, length: _length, kind: widget.args.kind, address: '');
    return widget.editor.warnings(probe, widget.editor.dayAt(_day).stops);
  }

  int? get _suggestion {
    final probe = Stop(id: -1, name: widget.args.name, time: _time, length: _length, kind: widget.args.kind, address: '');
    return widget.editor.freeTime(probe, widget.editor.dayAt(_day).stops);
  }

  Future<void> _pickTime() async {
    final picked = await showTimeWheel(context, initial: _time);
    if (picked == null || picked < 0 || !mounted) return;
    setState(() => _time = picked.clamp(0, 1425 - _length));
  }

  void _submit() {
    if (_saving || (_mode == 0 && _length <= 0)) return;
    _saving = true;
    Navigator.pop(context, Rd63AddResult(
      args: widget.args,
      mode: _mode,
      dayIndex: _day,
      time: _mode == 0 ? _time : 0,
      length: _length,
      placeType: _type,
      note: widget.noteController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final warn = _mode == 0 ? _warnings : const <String>[];
    final suggestion = _mode == 0 ? _suggestion : null;
    final end = widget.editor.start.add(Duration(days: widget.editor.days.length - 1));
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Rd63SheetHeader(title: L10n.addPlaceTitle, subtitle: widget.args.name),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                              Text(L10n.tripCard, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                              Text(widget.editor.city, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              Text('${dm(widget.editor.start)} – ${dm(end)}/${end.year}', style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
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
                        itemBuilder: (_, i) => GestureDetector(
                          onTap: () => setState(() => _day = i),
                          child: Container(
                            width: 56,
                            height: 60,
                            decoration: BoxDecoration(
                              color: i == _day ? AppColors.primary : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(L10n.dayN, style: AppTypography.captionSm.copyWith(color: i == _day ? AppColors.onPrimary : AppColors.textSecondary)),
                                Text('${i + 1}', style: AppTypography.titleMd.copyWith(color: i == _day ? AppColors.onPrimary : AppColors.textPrimary)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    _heading(L10n.startAt),
                    InkWell(
                      onTap: _pickTime,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, color: AppColors.primary),
                            const SizedBox(width: AppSpace.s2),
                            Text(clock(_time), style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            const Spacer(),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                    Rd63WarningBox(warnings: warn),
                    if (suggestion != null && warn.any((w) => !w.startsWith(L10n.noOpenHoursShort)))
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.s2),
                        child: AppButton(
                          label: L10n.changeTo(clock(suggestion)),
                          variant: AppButtonVariant.tonal,
                          onPressed: () => setState(() => _time = suggestion),
                        ),
                      ),
                    _heading(L10n.stayLength),
                    if (_length <= 0)
                      Text(L10n.noLengthHint, style: AppTypography.captionSm.copyWith(color: AppColors.textMuted)),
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
                                Icon(k.icon, color: selected ? AppColors.onPrimaryContainer : AppColors.primary),
                                const SizedBox(height: AppSpace.s1),
                                Text(k.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.micro.copyWith(color: selected ? AppColors.onPrimaryContainer : AppColors.textSecondary, fontWeight: selected ? FontWeight.w600 : FontWeight.w500)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  _heading(L10n.whatHere),
                  TextField(
                    controller: widget.noteController,
                    minLines: 2,
                    maxLines: 3,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: L10n.whatHereHint,
                      hintStyle: AppTypography.bodySm.copyWith(color: AppColors.textMuted),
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
            key: const ValueKey('addStopSubmit'),
            label: L10n.addToTrip,
            block: true,
            onPressed: (_mode == 0 && _length <= 0) ? null : _submit,
          ),
        ],
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s3, bottom: AppSpace.s1),
        child: Text(text, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      );

  Widget _chip({required String label, required bool selected, required VoidCallback onTap}) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
              child: Text(label, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: selected ? AppColors.onPrimary : AppColors.textSecondary)),
            ),
          ),
        ),
      ),
    );
  }
}
