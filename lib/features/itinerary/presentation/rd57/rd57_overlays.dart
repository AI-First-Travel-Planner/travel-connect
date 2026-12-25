import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../rd63/rd63_widgets.dart';

/// RD-57: các tấm, menu nổi và dialog của màn Chi tiết hoạt động.
/// Bám theo OVER của `spikes/design/man-57.js`.
abstract final class Rd57Overlays {
  static Future<T?> open<T>(BuildContext context, Widget child) => showAppSheet<T>(
        context: context,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s3, AppSpace.s4),
          child: child,
        ),
      );

  static Future<void> menu(
    BuildContext context, {
    required bool canMoveUp,
    required bool canMoveDown,
    required VoidCallback onMoveUp,
    required VoidCallback onMoveDown,
    required VoidCallback onSpare,
    required VoidCallback onDelete,
  }) =>
    open<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd63PopAction(icon: Icons.keyboard_arrow_up, label: L10n.moveUp, enabled: canMoveUp, onTap: onMoveUp),
          Rd63PopAction(icon: Icons.keyboard_arrow_down, label: L10n.moveDown, enabled: canMoveDown, onTap: onMoveDown),
          Rd63PopAction(icon: Icons.schedule_outlined, label: L10n.moveToSpare, onTap: onSpare),
          Rd63PopAction(icon: Icons.delete_outline, label: L10n.delete, danger: true, onTap: onDelete),
        ],
      ),
    );

  static Future<void> days(
    BuildContext context, {
    required List<PlanDay> days,
    required int current,
    required String Function(int) dayLine,
    required ValueChanged<int> onSelected,
  }) {
    return open<void>(
      context,
      _Rows(
        title: L10n.moveToOtherDay,
        items: [
          for (var i = 0; i < days.length; i++)
            (title: '${L10n.dayN} ${i + 1}', subtitle: dayLine(i), selected: i == current, onTap: () => onSelected(i)),
        ],
      ),
    );
  }

  static Future<void> lengths(
    BuildContext context, {
    required int current,
    required ValueChanged<int> onSelected,
  }) =>
    open<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Rd63SheetHeader(title: L10n.stayLength),
          Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (final m in L10n.durations)
                AppChip(
                  key: ValueKey('rd57Length$m'),
                  label: long(m),
                  selected: m == current,
                  onPressed: () {
                    Navigator.pop(context);
                    onSelected(m);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s2),
        ],
      ),
    );

  static Future<void> directions(
    BuildContext context, {
    required String placeName,
    required VoidCallback onExternalMaps,
    required VoidCallback onTripMap,
  }) =>
    open<void>(
      context,
      _Rows(
        title: L10n.directions,
        subtitle: placeName,
        items: [
          (
            title: 'Google Maps',
            subtitle: L10n.leaveAppForDirections,
            selected: false,
            onTap: onExternalMaps,
          ),
          (
            title: L10n.tripMap,
            subtitle: L10n.seePlaceWithOthers,
            selected: false,
            onTap: onTripMap,
          ),
        ],
      ),
    );

  static Future<String?> memo(BuildContext context) => open<String>(
        context,
        _FormSheet(
          title: L10n.addMemo,
          primaryLabel: L10n.saveMemo,
          hint: L10n.memoHint,
        ),
      );

  static Future<int?> budget(BuildContext context, {required int? current}) => open<int>(
        context,
        _FormSheet(
          title: L10n.placeBudget,
          primaryLabel: L10n.saveBudget,
          initialAmount: current,
        ),
      );

  static Future<void> backups(
    BuildContext context, {
    required List<(String, String)> options,
    required ValueChanged<String> onSelected,
  }) =>
    open<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Rd63SheetHeader(title: L10n.addBackup, subtitle: L10n.addBackupSub),
          if (options.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, AppSpace.s4, AppSpace.s3, AppSpace.s3),
              child: Text(L10n.noBackupNearby, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
            )
          else
            _Rows(items: [
              for (final o in options.take(4))
                (title: o.$1, subtitle: o.$2, selected: false, onTap: () => onSelected(o.$1)),
            ]),
        ],
      ),
    );

  static Future<TripExpense?> expense(BuildContext context, {required int dayIndex}) => open<TripExpense>(
        context,
        _ExpenseFormSheet(dayIndex: dayIndex),
      );
}

class _Rows extends StatelessWidget {
  const _Rows({this.title, this.subtitle, required this.items});

  final String? title;
  final String? subtitle;
  final List<({String title, String subtitle, bool selected, VoidCallback onTap})> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) Rd63SheetHeader(title: title!, subtitle: subtitle),
        ...items.map((item) => InkWell(
              onTap: item.selected ? null : () {
                Navigator.pop(context);
                item.onTap();
              },
              child: Container(
                color: item.selected ? AppColors.primaryContainer : AppColors.surface.withValues(alpha: 0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 68),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.title,
                                style: AppTypography.bodyMd.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: item.selected ? AppColors.onPrimaryContainer : AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                item.subtitle,
                                style: AppTypography.captionSm.copyWith(
                                  color: item.selected ? AppColors.onPrimaryContainer : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          item.selected ? Icons.check : Icons.chevron_right,
                          color: item.selected ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )),
        const SizedBox(height: AppSpace.s2),
      ],
    );
  }
}

class _FormSheet extends StatefulWidget {
  const _FormSheet({
    required this.title,
    required this.primaryLabel,
    this.hint,
    this.initialAmount,
  });

  final String title;
  final String primaryLabel;
  final String? hint;
  final int? initialAmount;

  @override
  State<_FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<_FormSheet> {
  final _text = TextEditingController();
  String _amount = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialAmount != null && widget.initialAmount! > 0) {
      _amount = money(widget.initialAmount!);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _valid => widget.initialAmount == null ? _text.text.trim().isNotEmpty : _digits.isNotEmpty;

  String get _digits => _amount.replaceAll(RegExp(r'\D'), '');

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd63SheetHeader(title: widget.title),
        if (widget.initialAmount == null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s3),
            child: TextField(
              key: const ValueKey('rd57FormText'),
              controller: _text,
              minLines: 3,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: widget.hint,
                filled: true,
                fillColor: AppColors.surfaceVariant,
                border: InputBorder.none,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
              style: AppTypography.body,
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(0, AppSpace.s3, AppSpace.s3, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: TextField(
                    key: const ValueKey('rd57Amount'),
                    controller: TextEditingController(text: _amount),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.right,
                    onChanged: (v) {
                      final digits = v.replaceAll(RegExp(r'\D'), '').substring(0, v.replaceAll(RegExp(r'\D'), '').length > 10 ? 10 : v.replaceAll(RegExp(r'\D'), '').length);
                      setState(() => _amount = digits.isEmpty ? '' : money(int.parse(digits)));
                    },
                    style: AppTypography.numeral,
                    decoration: const InputDecoration(border: InputBorder.none, hintText: '0', isDense: true),
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Text(L10n.currencySuffix, style: AppTypography.numeral),
              ],
            ),
          ),
        const SizedBox(height: AppSpace.s4),
        AppButton(
          key: const ValueKey('rd57FormSubmit'),
          label: widget.primaryLabel,
          block: true,
          onPressed: _valid
              ? () => Navigator.pop(
                    context,
                    widget.initialAmount == null ? _text.text.trim() : int.parse(_digits),
                  )
              : null,
        ),
      ],
    );
  }
}

class _ExpenseFormSheet extends StatefulWidget {
  const _ExpenseFormSheet({required this.dayIndex});

  final int dayIndex;

  @override
  State<_ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<_ExpenseFormSheet> {
  final _note = TextEditingController();
  String _amount = '';

  String get _digits => _amount.replaceAll(RegExp(r'\D'), '');

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rd63SheetHeader(title: L10n.addExpense),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, AppSpace.s3, AppSpace.s3, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: TextField(
                  key: const ValueKey('rd57ExpenseAmount'),
                  controller: TextEditingController(text: _amount),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.right,
                  onChanged: (v) {
                    final raw = v.replaceAll(RegExp(r'\D'), '');
                    final digits = raw.length > 10 ? raw.substring(0, 10) : raw;
                    setState(() => _amount = digits.isEmpty ? '' : money(int.parse(digits)));
                  },
                  style: AppTypography.numeral,
                  decoration: const InputDecoration(border: InputBorder.none, hintText: '0', isDense: true),
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Text(L10n.currencySuffix, style: AppTypography.numeral),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.s3),
          child: TextField(
            key: const ValueKey('rd57ExpenseNote'),
            controller: _note,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: L10n.expenseNoteHint,
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: InputBorder.none,
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
            style: AppTypography.body,
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        AppButton(
          key: const ValueKey('rd57ExpenseSubmit'),
          label: L10n.addExpense,
          block: true,
          onPressed: _digits.isEmpty
              ? null
              : () => Navigator.pop(
                    context,
                    TripExpense(amount: int.parse(_digits), note: _note.text.trim(), dayIndex: widget.dayIndex),
                  ),
        ),
      ],
    );
  }
}
