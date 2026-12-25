import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../rd63/rd63_widgets.dart';

const _expenseCategoryIcons = <IconData>[
  Icons.restaurant_outlined,
  Icons.directions_car_outlined,
  Icons.bed_outlined,
  Icons.confirmation_number_outlined,
  Icons.shopping_bag_outlined,
  Icons.receipt_long_outlined,
];

const _expenseCategoryColors = <Color>[
  Color(0xFFB3400F),
  Color(0xFF0862D2),
  Color(0xFF7A3FA8),
  Color(0xFF16703F),
  Color(0xFFA3195B),
  Color(0xFF6B5200),
];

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

  static Future<TripExpense?> expense(
    BuildContext context, {
    required int dayIndex,
    String? placeName,
    int? initialCategory,
  }) =>
      open<TripExpense>(
        context,
        _ExpenseFormSheet(
          dayIndex: dayIndex,
          placeName: placeName,
          initialCategory: initialCategory,
        ),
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
  final _amountController = TextEditingController();
  String _amount = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialAmount != null && widget.initialAmount! > 0) {
      _amount = money(widget.initialAmount!);
      _amountController.text = _amount;
    }
    _amountController.addListener(_syncAmount);
  }

  void _syncAmount() {
    final raw = _amountController.text.replaceAll(RegExp(r'\D'), '');
    final digits = raw.length > 10 ? raw.substring(0, 10) : raw;
    final formatted = digits.isEmpty ? '' : money(int.parse(digits));
    if (formatted != _amount) setState(() => _amount = formatted);
    if (_amountController.text != formatted) {
      _amountController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _amountController.dispose();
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
                    controller: _amountController,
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
  const _ExpenseFormSheet({
    required this.dayIndex,
    required this.placeName,
    required this.initialCategory,
  });

  final int dayIndex;
  final String? placeName;
  final int? initialCategory;

  @override
  State<_ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<_ExpenseFormSheet> {
  final _note = TextEditingController();
  final _amountController = TextEditingController();
  String _amount = '';
  int? _category;
  int? _expenseDay;
  String? _expensePlace;
  final _focus = FocusNode();

  String get _digits => _amount.replaceAll(RegExp(r'\D'), '');

  List<String> get _missing => [
        if (int.tryParse(_digits) == null || int.parse(_digits) <= 0) L10n.expenseMissingAmount,
        if (_category == null) L10n.expenseMissingCategory,
      ];

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _expenseDay = widget.dayIndex;
    _expensePlace = widget.placeName;
    _amountController.addListener(_syncAmount);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  void _syncAmount() {
    final raw = _amountController.text.replaceAll(RegExp(r'\D'), '');
    final digits = raw.length > 10 ? raw.substring(0, 10) : raw;
    final formatted = digits.isEmpty ? '' : int.parse(digits).toString();
    if (formatted != _amount) setState(() => _amount = formatted);
    if (_amountController.text != formatted) {
      _amountController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  void _submit() {
    final amount = int.tryParse(_digits);
    if (amount == null || amount <= 0 || _category == null) return;
    final category = L10n.expenseCategories[_category!];
    final note = _note.text.trim();
    Navigator.pop(
      context,
      TripExpense(
        amount: amount,
        note: note.isEmpty ? category : note,
        dayIndex: _expenseDay ?? widget.dayIndex,
        category: _category,
      ),
    );
  }

  @override
  void dispose() {
    _focus.dispose();
    _note.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Widget _section(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s5, AppSpace.s1, AppSpace.s2),
        child: Text(label, style: AppTypography.titleMd),
      );

  Future<void> _pickDay() async {
    await showAppSheet<void>(
      context: context,
      child: _Rows(
        title: L10n.expenseDateLabel,
        items: [
          (
            title: '${L10n.dayN} ${_expenseDay! + 1}',
            subtitle: '',
            selected: true,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final missing = _missing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppIconButton(icon: Icons.close, label: L10n.close, onPressed: () => Navigator.pop(context)),
            const SizedBox(width: AppSpace.s2),
            Expanded(child: Text(L10n.addExpense, style: AppTypography.titleSm)),
          ],
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpace.s5),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, AppSpace.s3),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: AppShadows.card,
                  border: _focus.hasFocus ? Border.all(color: AppColors.primary, width: 2) : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(L10n.expenseAmountLabel, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const ValueKey('rd57ExpenseAmount'),
                            controller: _amountController,
                            focusNode: _focus,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            style: AppTypography.numeral,
                            decoration: const InputDecoration(border: InputBorder.none, hintText: '0', isDense: true),
                          ),
                        ),
                        const SizedBox(width: AppSpace.s2),
                        Text(L10n.currencySuffix, style: AppTypography.headlineXs),
                      ],
                    ),
                  ],
                ),
              ),
              _section(L10n.expenseCategoryLabel),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: AppSpace.s2,
                  crossAxisSpacing: AppSpace.s2,
                  childAspectRatio: 1.15,
                ),
                itemCount: L10n.expenseCategories.length,
                itemBuilder: (_, i) {
                  final label = L10n.expenseCategories[i];
                  final selected = _category == i;
                  return Semantics(
                    button: true,
                    selected: selected,
                    child: Material(
                      color: selected ? AppColors.primaryContainer : AppColors.surface,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
                      elevation: AppElevation.card,
                      child: InkWell(
                        onTap: () => setState(() => _category = i),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: AppSpace.s2, horizontal: AppSpace.s1),
                          alignment: Alignment.center,
                          decoration: selected
                              ? BoxDecoration(
                                  borderRadius: BorderRadius.circular(AppRadius.lg),
                                  border: Border.all(color: AppColors.primary, width: 2),
                                )
                              : null,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: AppMetrics.iconBox,
                                height: AppMetrics.iconBox,
                                decoration: BoxDecoration(
                                  color: _expenseCategoryColors[i],
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                ),
                                child: Icon(_expenseCategoryIcons[i], size: AppMetrics.icon, color: AppColors.onPrimary),
                              ),
                              const SizedBox(height: AppSpace.s2),
                              Flexible(
                                child: Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.label.copyWith(
                                    color: selected ? AppColors.onPrimaryContainer : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              _section(L10n.description),
              TextField(
                key: const ValueKey('rd57ExpenseNote'),
                controller: _note,
                textInputAction: TextInputAction.done,
                style: AppTypography.body,
                decoration: InputDecoration(
                  hintText: L10n.expenseNoteHint,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: InputBorder.none,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: AppSpace.s4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: _pickDay,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSize.touchMin + AppSpace.s4),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today_outlined, color: AppColors.primary),
                              const SizedBox(width: AppSpace.s3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(L10n.expenseDateLabel, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                                    Text(
                                      _expenseDay == null ? L10n.notChosen : '${L10n.dayN} ${_expenseDay! + 1}',
                                      style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right, color: AppColors.textMuted),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: AppColors.border.withValues(alpha: 0.25)),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSize.touchMin + AppSpace.s4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                        child: Row(
                          children: [
                            Icon(Icons.location_on_outlined, color: AppColors.primary),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(L10n.expensePlaceLabel, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                                  Text(
                                    _expensePlace ?? L10n.expenseChoosePlaceHint,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodyMd.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: _expensePlace == null ? AppColors.textMuted : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _section(L10n.expenseReceiptLabel),
              Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
                elevation: AppElevation.card,
                child: InkWell(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(L10n.photoFeaturePending)),
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppMetrics.tileMin),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
                      child: Row(
                        children: [
                          Container(
                            width: AppSize.touchMin,
                            height: AppSize.touchMin,
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Icon(Icons.image_outlined, color: AppColors.primary),
                          ),
                          const SizedBox(width: AppSpace.s3),
                          Expanded(
                            child: Text(L10n.expenseAddImage, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (missing.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s2),
            child: Text(
              '${L10n.expenseMissingPrefix} ${missing.join(', ')}',
              textAlign: TextAlign.center,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: L10n.scanBill,
                variant: AppButtonVariant.tonal,
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(L10n.photoFeaturePending)),
                ),
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            Expanded(
              child: AppButton(
                key: const ValueKey('rd57ExpenseSubmit'),
                label: L10n.addExpense,
                onPressed: missing.isEmpty ? _submit : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
