import 'package:flutter/material.dart';

import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/theme/app_spacing.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/presentation/rd63/rd63_widgets.dart';
import 'package:travel_connect/features/itinerary/presentation/rd64/rd64_data.dart';
import 'package:travel_connect/features/itinerary/presentation/rd65/rd65_screen.dart';

class Rd64OpenArgs {
  const Rd64OpenArgs({
    required this.trip,
    this.days,
    this.people,
    this.budget,
    this.city,
    this.stayIndex,
    this.onBudgetChanged,
    this.onPeopleChanged,
  });

  final Trip trip;
  final List<PlanDay>? days;
  final int? people;
  final int? budget;
  final String? city;
  final int? stayIndex;
  final ValueChanged<int>? onBudgetChanged;
  final ValueChanged<int>? onPeopleChanged;
}

class Rd64Screen extends StatefulWidget {
  const Rd64Screen({super.key, required this.args});

  final Rd64OpenArgs args;

  static Future<void> open(BuildContext context, {required Rd64OpenArgs args}) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => Rd64Screen(args: args)),
    );
  }

  @override
  State<Rd64Screen> createState() => _Rd64ScreenState();
}

class _Rd64ScreenState extends State<Rd64Screen> {
  late int _people;
  late int? _budget;
  int _openGroup = -1;
  final TextEditingController _budgetController = TextEditingController();
  final FocusNode _budgetFocus = FocusNode();

  List<PlanDay> get _days => widget.args.days ?? widget.args.trip.days;

  String get _city => widget.args.city ??
      (widget.args.trip.destinations.isEmpty
          ? L10n.tripNewShort
          : widget.args.trip.destinations.first.name);

  int get _stayIndex => widget.args.stayIndex ?? widget.args.trip.stayIndex;

  Color _groupColor(int k) => AppColors.mapDay[k % AppColors.mapDay.length];

  Rd64Estimate get _estimate => Rd64Data.estimate(
        days: _days,
        people: _people,
        city: _city,
        stayIndex: _stayIndex,
      );

  @override
  void initState() {
    super.initState();
    _people = widget.args.people ??
        widget.args.trip.people ??
        (widget.args.trip.days.isEmpty ? 1 : 0);
    _budget = widget.args.budget ?? widget.args.trip.budget;
  }

  @override
  void dispose() {
    _budgetController.dispose();
    _budgetFocus.dispose();
    super.dispose();
  }

  Future<void> _closeSheetsAndOpen(Widget sheet) async {
    if (!mounted) return;
    await showAppSheet<void>(context: context, child: sheet);
  }

  Future<void> _openBudgetSheet() async {
    _budgetController.text = _budget != null && _budget! > 0
        ? money(_budget!).substring(0, money(_budget!).length - 2).trim()
        : '';
    await _closeSheetsAndOpen(
      _BudgetSheet(
        controller: _budgetController,
        focus: _budgetFocus,
        onSave: (value) {
          setState(() => _budget = value);
          widget.args.onBudgetChanged?.call(value);
          Navigator.of(context, rootNavigator: true).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(L10n.rd64SaveHint)),
          );
        },
      ),
    );
  }

  Future<void> _openPeopleSheet() async {
    var count = _people < 2 ? 2 : _people;
    await _closeSheetsAndOpen(
      _PeopleSheet(
        initial: count,
        onChanged: (value) => count = value,
        onDone: () {
          setState(() => _people = count);
          widget.args.onPeopleChanged?.call(count);
          Navigator.of(context, rootNavigator: true).pop();
        },
      ),
    );
  }

  void _askAiSave() {
    Rd65Screen.openGoal(
      context,
      args: Rd65OpenArgs(
        days: _days,
        city: _city,
        people: _people,
        stayIndex: _stayIndex,
        budget: _budget,
        onApplied: (result) {
          setState(() {
            for (var i = 0; i < _days.length && i < result.days.length; i++) {
              _days[i].stops
                ..clear()
                ..addAll(result.days[i].stops);
              _days[i].moves
                ..clear()
                ..addAll(result.days[i].moves);
            }
          });
        },
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final estimate = _estimate;
    final budget = _budget;
    final over = budget != null && estimate.total > budget;
    final max = estimate.total > (budget ?? 0) ? estimate.total : (budget ?? 0);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(L10n.rd64Title),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _summaryCard(estimate, budget, over, max),
            if (_people < 1) _peopleNotice(),
            const SizedBox(height: 20),
            for (final group in estimate.groups) _groupTile(group),
            _groupTile(
              Rd64CostGroup(
                index: 5,
                icon: Rd64Data.reserveIcon,
                label: L10n.rd64Reserve,
                items: const [],
                sum: estimate.spare,
                missing: 0,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              L10n.rd64Footnote,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(
    Rd64Estimate estimate,
    int? budget,
    bool over,
    int max,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                L10n.rd64Summary(estimate.people, _days.length),
                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
              if (estimate.incomplete)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.warningContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    L10n.rd64EstimatedNotEnough,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onWarningContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          Container(
            margin: const EdgeInsets.only(top: 2, bottom: 16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                money(estimate.total),
                style: AppTypography.display.copyWith(
                  color: AppColors.textPrimary,
                  letterSpacing: -0.68,
                ),
              ),
            ),
          ),
          _bar64(estimate, budget, over, max),
          if (budget == null) ...[
            const SizedBox(height: 16),
            AppButton(
              label: L10n.setBudget,
              variant: AppButtonVariant.tonal,
              block: true,
              onPressed: _openBudgetSheet,
            ),
          ] else ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  over ? Icons.warning_amber_rounded : Icons.check_circle,
                  size: 22,
                  color: over ? AppColors.warning : AppColors.success,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        over
                            ? L10n.rd64OverBudget(money(estimate.total - budget))
                            : L10n.rd64WithinBudget,
                        maxLines: 2,
                        style: AppTypography.titleMd.copyWith(
                          color: over ? AppColors.warning : AppColors.success,
                          fontWeight: FontWeight.w400,
                          height: 22 / 16,
                        ),
                      ),
                      Text(
                        over
                            ? L10n.rd64BudgetAmount(money(budget))
                            : L10n.rd64Remain(money(budget - estimate.total)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: L10n.editBudget,
                  child: AppIconButton(
                    icon: Icons.edit_outlined,
                    label: L10n.editBudget,
                    onPressed: _openBudgetSheet,
                  ),
                ),
              ],
            ),
            if (over) ...[
              const SizedBox(height: 12),
              AppButton(
                label: L10n.rd64AskAiSave,
                variant: AppButtonVariant.tonal,
                block: true,
                icon: Icons.auto_awesome,
                onPressed: _askAiSave,
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _bar64(Rd64Estimate estimate, int? budget, bool over, int max) {
    return SizedBox(
      key: const ValueKey('rd64Bar'),
      height: 14,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final segs = <(int, Color)>[
            for (final g in estimate.groups) (g.sum, _groupColor(g.index)),
            (estimate.spare, _groupColor(5)),
          ];
          final known = segs.fold<int>(0, (a, s) => a + s.$1);
          final scale = known > 0
              ? (max > 0 ? (width - 2 * (segs.length - 1)) / max : 0.0)
              : 0.0;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: width,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Row(
                  mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: (segs.first.$1 * scale).clamp(0.0, width).toDouble(),
                      child: ColoredBox(color: segs.first.$2),
                    ),
                    for (var i = 1; i < segs.length; i++) ...[
                      const SizedBox(width: 2),
                      SizedBox(
                        width: (segs[i].$1 * scale).clamp(0.0, width).toDouble(),
                        child: ColoredBox(color: segs[i].$2),
                      ),
                    ],
                  ],
                ),
              ),
              if (over && budget != null && max > 0)
                Positioned(
                  left: (budget / max * width - 1.5).clamp(0.0, width - 3),
                  top: -5,
                  child: Container(
                    width: 3,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.textPrimary,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.surface,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _peopleNotice() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: InkWell(
        onTap: _openPeopleSheet,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.warningContainer,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Icon(Icons.group_outlined,
                  size: 24, color: AppColors.onWarningContainer),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      L10n.rd64TempOnePerson,
                      style: AppTypography.titleMd.copyWith(
                        color: AppColors.onWarningContainer,
                        fontWeight: FontWeight.w400,
                        height: 22 / 16,
                      ),
                    ),
                    Text(
                      L10n.rd64EnterPeople,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onWarningContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  size: 24, color: AppColors.onWarningContainer),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupTile(Rd64CostGroup group) {
    final open = _openGroup == group.index;
    final color = _groupColor(group.index);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          expanded: open,
          child: InkWell(
            onTap: () => setState(() => _openGroup = open ? -1 : group.index),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin + 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        group.icon,
                        size: 24,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            group.label,
                            style: AppTypography.titleMd.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              height: 22 / 16,
                            ),
                          ),
                          if (group.missingLabel != null)
                            Text(
                              group.missingLabel!,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.warning,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      group.displayAmount,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: AppTypography.titleMd.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w400,
                        height: 22 / 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (open) ...[
          if (group.index == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(62, 6, 32, 6),
              child: Text(
                L10n.rd64TransportTip,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ),
          if (group.index == 5)
            Padding(
              padding: const EdgeInsets.fromLTRB(62, 6, 32, 6),
              child: Text(
                L10n.rd64ReserveTip,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ),
          for (final item in group.items)
            Padding(
              padding: const EdgeInsets.fromLTRB(62, 6, 32, 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.name,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary),
                        ),
                        if (item.note.isNotEmpty)
                          Text(
                            item.note,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    item.amount == null ? L10n.notIncluded : money(item.amount!),
                    textAlign: TextAlign.right,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}


class _BudgetSheet extends StatefulWidget {
  const _BudgetSheet({
    required this.controller,
    required this.focus,
    required this.onSave,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<int> onSave;

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  String _display = '';

  @override
  void initState() {
    super.initState();
    final digits = widget.controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = int.tryParse(digits) ?? 0;
    _display = digits.isEmpty
        ? ''
        : money(amount).substring(0, money(amount).length - 2).trim();
    widget.controller.text = _display;
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.focus.requestFocus());
  }

  int? get _value => int.tryParse(_display.replaceAll(RegExp(r'[^0-9]'), ''));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s3, AppSpace.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd63SheetHeader(title: L10n.budgetWholeTrip),
          const SizedBox(height: AppSpace.s3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: TextField(
                  controller: widget.controller,
                  focusNode: widget.focus,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.right,
                  style: AppTypography.display.copyWith(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: '0',
                    border: InputBorder.none,
                  ),
                  onChanged: (v) {
                    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
                    final amount = int.tryParse(digits) ?? 0;
                    final formatted = digits.isEmpty
                        ? ''
                        : money(amount).substring(0, money(amount).length - 2).trim();
                    setState(() {
                      _display = formatted;
                      widget.controller.text = formatted;
                      widget.controller.selection = TextSelection.collapsed(offset: formatted.length);
                    });
                  },
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Text(L10n.currencySuffix, style: AppTypography.display),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          AppButton(
            label: L10n.saveBudget,
            onPressed: (_value ?? 0) > 0 ? () => widget.onSave(_value!) : null,
          ),
        ],
      ),
    );
  }
}

class _PeopleSheet extends StatefulWidget {
  const _PeopleSheet({
    required this.initial,
    required this.onChanged,
    required this.onDone,
  });

  final int initial;
  final ValueChanged<int> onChanged;
  final VoidCallback onDone;

  @override
  State<_PeopleSheet> createState() => _PeopleSheetState();
}

class _PeopleSheetState extends State<_PeopleSheet> {
  late int _count;

  @override
  void initState() {
    super.initState();
    _count = widget.initial;
    widget.onChanged(_count);
  }

  void _step(int by) {
    setState(() {
      _count = (_count + by).clamp(1, 19);
      widget.onChanged(_count);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s3, AppSpace.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd63SheetHeader(title: L10n.rd64PeopleSheetTitle),
          const SizedBox(height: AppSpace.s3),
          Row(
            children: [
              Expanded(
                child: Text(L10n.people, style: AppTypography.bodyLg),
              ),
              AppIconButton(
                icon: Icons.remove,
                label: L10n.rd64LessOnePerson,
                filled: true,
                onPressed: _count > 1 ? () => _step(-1) : null,
              ),
              const SizedBox(width: AppSpace.s2),
              SizedBox(
                width: 48,
                child: Text(
                  '$_count',
                  textAlign: TextAlign.center,
                  style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              AppIconButton(
                icon: Icons.add,
                label: L10n.rd64AddOnePerson,
                filled: true,
                onPressed: _count < 19 ? () => _step(1) : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          AppButton(label: L10n.done, onPressed: widget.onDone),
        ],
      ),
    );
  }
}
