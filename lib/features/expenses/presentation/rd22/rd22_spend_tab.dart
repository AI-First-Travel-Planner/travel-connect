import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/budget_sheet.dart';
import '../../data/expense_models.dart';
import 'rd22_expense_screen.dart';
import 'rd22_settlement_screen.dart';
import 'rd22_wallet_screen.dart';
import 'rd22_widgets.dart';

class Rd22SpendTab extends StatefulWidget {
  const Rd22SpendTab({super.key, required this.trip});

  final Trip trip;

  static Future<void> openStandalone(BuildContext context, Trip trip) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(trip.title)),
        body: SafeArea(child: Rd22SpendTab(trip: trip)),
      )),
    );
  }

  @override
  State<Rd22SpendTab> createState() => Rd22SpendTabState();
}

class Rd22SpendTabState extends State<Rd22SpendTab> {
  @override
  void initState() {
    super.initState();
    Rd22Repository.syncFromStops(widget.trip);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _openMenu() async {
    final state = Rd22Repository.stateOf(widget.trip.id);
    await Rd22Widgets.popMenu(
      context: context,
      items: [
        (
          state.groupBy == 'd' ? Icons.bar_chart_outlined : Icons.calendar_today_outlined,
          state.groupBy == 'd' ? L10n.rd22ByGroup : L10n.rd22ByDay,
          () => setState(() => state.groupBy = state.groupBy == 'd' ? 'g' : 'd'),
        ),
        (
          Icons.edit_outlined,
          Rd22Repository.budgetOf(widget.trip) == null ? L10n.rd22SetBudget : L10n.rd22EditBudget,
          () async {
            final value = await showBudgetSheet(context, initial: Rd22Repository.budgetOf(widget.trip));
            if (!mounted || value == null) return;
            setState(() => Rd22Repository.setBudget(widget.trip, value));
          },
        ),
        (
          Icons.account_balance_wallet_outlined,
          L10n.rd22WalletTrips,
          () => Rd22WalletScreen.open(context),
        ),
      ],
    );
  }

  Future<void> _openNew() async {
    await Rd22ExpenseScreen.open(
      context,
      Rd22ExpenseArgs(
        trip: widget.trip,
        onSaved: _refresh,
        onDeleted: _refresh,
      ),
    );
    if (mounted) _refresh();
  }

  void _openEdit(int index) {
    final list = Rd22Repository.expensesOf(widget.trip.id);
    if (index < 0 || index >= list.length) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Rd22ExpenseScreen(
          args: Rd22ExpenseArgs(
            trip: widget.trip,
            draft: list[index],
            expenseIndex: index,
            onSaved: _refresh,
            onDeleted: _refresh,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final state = Rd22Repository.stateOf(trip.id);
    final members = Rd22Repository.membersOf(trip.id);
    final list = Rd22Repository.expensesOf(trip.id);
    final spent = list.fold<int>(0, (t, x) => t + x.amount);
    final budget = Rd22Repository.budgetOf(trip);
    final ratio = Rd22Format.progress(spent, budget);
    final now = DateTime.now();
    final ended = DateUtils.dateOnly(now).isAfter(DateUtils.dateOnly(trip.end));
    final status = Rd22Format.status(spent, budget, ended: ended);
    final anyShared = list.any(Rd22Split.sharedWithOthers);
    final due = Rd22Split.due(trip.id);
    final mine = Rd22Split.balances(trip.id).isNotEmpty ? Rd22Split.balances(trip.id).first : 0;
    final unsettled = due.isNotEmpty;
    final shown = list.where((x) => !state.onlyUnsettled || !anyShared || (Rd22Split.sharedWithOthers(x) && !x.settled && unsettled)).toList();
    final headerColor = status == 'over'
        ? AppColors.error
        : status == 'warn'
            ? AppColors.warning
            : AppColors.primary;
    final keys = <int>[];
    for (final x in shown) {
      final key = state.groupBy == 'd' ? x.day : (x.group ?? -1);
      if (!keys.contains(key)) keys.add(key);
    }
    if (state.groupBy == 'd') {
      keys.sort((a, b) => b.compareTo(a));
    } else {
      keys.sort();
    }
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(0, AppSpace.s4, 0, 120),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          L10n.rd22Spent,
                          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                      AppIconButton(
                        icon: Icons.more_horiz,
                        label: L10n.rd22Options,
                        onPressed: _openMenu,
                      ),
                    ],
                  ),
                  Text(
                    money(spent),
                    style: AppTypography.display.copyWith(color: AppColors.textPrimary),
                  ),
                  if (budget != null && budget > 0) ...[
                    const SizedBox(height: AppSpace.s1),
                    Text(
                      '/ ${money(budget)}',
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpace.s2),
                    Rd22Widgets.progressBar(ratio, headerColor),
                    const SizedBox(height: AppSpace.s2),
                    if (status.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s3, AppSpace.s3, AppSpace.s3),
                        decoration: BoxDecoration(
                          color: AppColors.warningContainer,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 20,
                              color: status == 'over' ? AppColors.error : AppColors.warning,
                            ),
                            const SizedBox(width: AppSpace.s2),
                            Expanded(
                              child: Text(
                                status == 'over'
                                    ? L10n.rd22OverAmount(money(spent - budget))
                                    : '${L10n.rd22NearLimit}, ${L10n.rd22Left(money(budget - spent))}',
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.onWarningContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Text(
                        L10n.rd22Left(money(budget - spent)),
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                  ] else ...[
                    const SizedBox(height: AppSpace.s3),
                    AppButton(
                      label: L10n.rd22SetBudget,
                      variant: AppButtonVariant.tonal,
                      block: true,
                      onPressed: () async {
                        final value = await showBudgetSheet(context);
                        if (!mounted || value == null) return;
                        setState(() => Rd22Repository.setBudget(trip, value));
                      },
                    ),
                  ],
                ],
              ),
            ),
            if (anyShared) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  elevation: AppElevation.card,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () async {
                      await Rd22SettlementScreen.open(context, trip: widget.trip, onChanged: _refresh);
                      if (mounted) _refresh();
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                        child: Row(
                          children: [
                            Icon(Icons.groups_outlined, color: AppColors.primary),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Text(
                                mine > 0
                                    ? '${L10n.rd22YouReceive} ${money(mine)}'
                                    : mine < 0
                                        ? '${L10n.rd22YouOwe} ${money(-mine)}'
                                        : due.isNotEmpty
                                            ? L10n.rd22YouDone
                                            : L10n.rd22NobodyOwes,
                                style: AppTypography.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Icon(Icons.chevron_right, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                child: Wrap(
                  spacing: AppSpace.s2,
                  children: [
                    AppChip(
                      label: L10n.rd22All,
                      selected: !state.onlyUnsettled,
                      onPressed: () => setState(() => state.onlyUnsettled = false),
                    ),
                    AppChip(
                      label: L10n.rd22Unsettled,
                      selected: state.onlyUnsettled,
                      onPressed: () => setState(() => state.onlyUnsettled = true),
                    ),
                  ],
                ),
              ),
            ],
            for (final key in keys) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.groupBy == 'd'
                            ? Rd22Format.when(trip, key)
                            : key >= 0 && key < L10n.expenseCategories.length
                                ? L10n.expenseCategories[key]
                                : L10n.expense,
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    Text(
                      money(shown.where((x) => (state.groupBy == 'd' ? x.day : x.group ?? -1) == key)
                          .fold<int>(0, (t, x) => t + x.amount)),
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                child: Container(
                  decoration: Rd22Widgets.card(),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final x in shown.where((e) => (state.groupBy == 'd' ? e.day : e.group ?? -1) == key).toList().reversed)
                        Column(
                          children: [
                            Rd22Widgets.expenseRow(
                              trip: trip,
                              expense: x,
                              members: members,
                              onTap: () => _openEdit(list.indexOf(x)),
                            ),
                            Divider(height: 1, color: AppColors.surfaceVariant),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
            if (shown.isEmpty)
              Rd22Widgets.emptyState(
                mood: spent > 0 ? MascotMood.happy : MascotMood.hi,
                title: spent > 0 ? L10n.rd22NoUnsettled : L10n.rd22NoExpense,
                body: spent > 0 ? null : L10n.rd22AddFirst,
              ),
          ],
        ),
        Positioned(
          right: AppSpace.s4,
          bottom: AppSpace.s5,
          child: FloatingActionButton(
            key: const ValueKey('rd22AddFab'),
            heroTag: 'rd22AddFab',
            tooltip: L10n.rd22AddExpenseFab,
            onPressed: () => _openNew(),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
