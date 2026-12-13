import '../../../core/formatting/money_input_formatter.dart';

class BudgetStatus {
  const BudgetStatus({
    required this.withinBudget,
    required this.label,
    required this.overAmount,
    this.exact = false,
  });

  final bool withinBudget;
  final String label;
  final int overAmount;
  final bool exact;

  String get comparisonLabel => exact ? 'Vừa khít ngân sách' : label;
}

BudgetStatus budgetStatusFor({
  required int estimate,
  required int? budget,
}) {
  if (budget == null) {
    return const BudgetStatus(
      withinBudget: true,
      label: 'Trong ngân sách',
      overAmount: 0,
    );
  }
  final over = estimate - budget;
  if (over == 0) {
    return const BudgetStatus(
      withinBudget: true,
      label: 'Trong ngân sách',
      overAmount: 0,
      exact: true,
    );
  }
  if (over < 0) {
    return const BudgetStatus(
      withinBudget: true,
      label: 'Trong ngân sách',
      overAmount: 0,
    );
  }
  return BudgetStatus(
    withinBudget: false,
    label: 'Vượt ngân sách ${formatThousands(over)} ₫',
    overAmount: over,
  );
}
