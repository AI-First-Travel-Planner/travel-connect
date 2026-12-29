import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../data/expense_models.dart';
import 'rd22_widgets.dart';

class Rd22SettlementScreen extends StatefulWidget {
  const Rd22SettlementScreen({super.key, required this.trip, this.onChanged});

  final Trip trip;
  final VoidCallback? onChanged;

  static Future<void> open(
    BuildContext context, {
    required Trip trip,
    VoidCallback? onChanged,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => Rd22SettlementScreen(trip: trip, onChanged: onChanged)),
    );
  }

  @override
  State<Rd22SettlementScreen> createState() => _Rd22SettlementScreenState();
}

class _Rd22SettlementScreenState extends State<Rd22SettlementScreen> {
  void _refresh() => setState(() => widget.onChanged?.call());

  void _markPaid(Rd22Settlement pair) {
    final trip = widget.trip;
    final state = Rd22Repository.stateOf(trip.id);
    final previous = Rd22Repository.expensesOf(trip.id).map((x) => x.settled).toList();
    final record = Rd22PaidRecord(from: pair.from, to: pair.to, amount: pair.amount);
    state.paid.add(record);
    if (Rd22Split.due(trip.id).isEmpty) {
      for (final x in Rd22Repository.expensesOf(trip.id)) {
        x.settled = true;
      }
    }
    final members = Rd22Repository.membersOf(trip.id);
    final from = members[pair.from].name;
    final to = members[pair.to].name;
    _refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(L10n.rd22PaidToast(from, to, money(pair.amount))),
        action: SnackBarAction(
          label: L10n.cancel,
          onPressed: () {
            if (!mounted) return;
            state.paid.remove(record);
            final list = Rd22Repository.expensesOf(trip.id);
            for (var i = 0; i < list.length && i < previous.length; i++) {
              list[i].settled = previous[i];
            }
            _refresh();
          },
        ),
      ),
    );
  }

  void _unmark(int index) {
    final state = Rd22Repository.stateOf(widget.trip.id);
    if (index < 0 || index >= state.paid.length) return;
    setState(() {
      state.paid.removeAt(index);
      for (final x in Rd22Repository.expensesOf(widget.trip.id)) {
        x.settled = false;
      }
      widget.onChanged?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final state = Rd22Repository.stateOf(trip.id);
    final members = Rd22Repository.membersOf(trip.id);
    final due = Rd22Split.due(trip.id);
    final spent = Rd22Repository.spent(trip.id);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s2, AppSpace.s1),
              child: Row(
                children: [
                  AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
                  Expanded(
                    child: Text(
                      L10n.rd22SettlementTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: AppSize.touchMin),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
                children: [
                  if (due.isNotEmpty) ...[
                    for (final pair in due) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: AppSpace.s3),
                        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s3, AppSpace.s4),
                        decoration: Rd22Widgets.card(),
                        child: Row(
                          children: [
                            Row(
                              children: [
                                Rd22Widgets.avatar(members[pair.from]),
                                const SizedBox(width: AppSpace.s1),
                                Icon(Icons.arrow_forward, size: 16, color: AppColors.textSecondary),
                                const SizedBox(width: AppSpace.s1),
                                Rd22Widgets.avatar(members[pair.to]),
                              ],
                            ),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    money(pair.amount),
                                    style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                                  ),
                                  Text(
                                    L10n.rd22Transfer(members[pair.from].name, members[pair.to].name),
                                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            AppButton(
                              label: L10n.rd22MarkPaid,
                              variant: AppButtonVariant.tonal,
                              onPressed: () => _markPaid(pair),
                            ),
                          ],
                        ),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.s2),
                      child: Text(
                        L10n.rd22SettlementNote,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ] else
                    Rd22Widgets.emptyState(mood: MascotMood.happy, title: L10n.rd22NobodyOwes),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s3, AppSpace.s1, AppSpace.s2),
                    child: Row(
                      children: [
                        Expanded(child: Text(L10n.rd22PerPerson, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary))),
                        Text(money(spent), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    decoration: Rd22Widgets.card(),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < members.length; i++) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                            child: Row(
                              children: [
                                Rd22Widgets.avatar(members[i], size: 40),
                                const SizedBox(width: AppSpace.s3),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(members[i].name, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                                      Text(
                                        '${L10n.rd22HasPaid(money(Rd22Split.paidBy(trip.id, i)))}\n'
                                        '${L10n.rd22SharePart(money(Rd22Split.partOf(trip.id, i)))}',
                                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i + 1 < members.length) Divider(height: 1, color: AppColors.surfaceVariant),
                        ],
                      ],
                    ),
                  ),
                  if (state.paid.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s5, AppSpace.s1, AppSpace.s2),
                      child: Text(L10n.rd22PaidList, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                    ),
                    for (var i = 0; i < state.paid.length; i++)
                      Container(
                        margin: const EdgeInsets.only(bottom: AppSpace.s2),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Row(
                              children: [
                                Rd22Widgets.avatar(members[state.paid[i].from], size: 32),
                                Icon(Icons.arrow_forward, size: 14, color: AppColors.textSecondary),
                                Rd22Widgets.avatar(members[state.paid[i].to], size: 32),
                              ],
                            ),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(money(state.paid[i].amount), style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                                  Text(
                                    L10n.rd22Transfer(members[state.paid[i].from].name, members[state.paid[i].to].name),
                                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            AppIconButton(
                              icon: Icons.close,
                              label: L10n.rd22UnmarkPaid,
                              onPressed: () => _unmark(i),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
