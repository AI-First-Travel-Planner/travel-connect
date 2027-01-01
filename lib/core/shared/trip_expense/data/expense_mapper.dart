import '../domain/trip_expense.dart';
import 'dto/expense_dto.dart';

const _categories = {
  'food': ExpenseCategory.food,
  'transport': ExpenseCategory.transport,
  'lodging': ExpenseCategory.lodging,
  'tickets': ExpenseCategory.tickets,
  'shopping': ExpenseCategory.shopping,
  'other': ExpenseCategory.other,
};

const _thresholds = {'reached_80': BudgetThreshold.reached80, 'exceeded_100': BudgetThreshold.exceeded100};

const _alerts = {'reached_80': BudgetAlert.reached80, 'exceeded_100': BudgetAlert.exceeded100};

/// Chuỗi enum gửi lên máy chủ.
String expenseCategoryCode(ExpenseCategory category) =>
    _categories.entries.firstWhere((e) => e.value == category).key;

/// `YYYY-MM-DD`, không qua múi giờ.
String expenseDateCode(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

DateTime _date(String value) {
  final parts = value.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

extension ExpenseDtoMapper on ExpenseDto {
  TripExpense toDomain() => TripExpense(
        id: id,
        amountVnd: amountVnd,
        category: _categories[category] ?? ExpenseCategory.other,
        description: description,
        date: _date(date),
        activityId: activityId,
        version: version,
      );
}

extension ExpenseSummaryDtoMapper on ExpenseSummaryDto {
  ExpenseSummary toDomain() => ExpenseSummary(
        totalSpentVnd: totalSpentVnd,
        expenseCount: expenseCount,
        budget: switch (budget) {
          null => null,
          final b => ExpenseBudget(
              spendingBudgetVnd: b.spendingBudgetVnd,
              usedPercent: b.usedPercent,
              remainingVnd: b.remainingVnd,
              threshold: _thresholds[b.threshold] ?? BudgetThreshold.none,
            ),
        },
      );
}

extension ExpenseCreatedDtoMapper on ExpenseCreatedDto {
  ExpenseAdded toDomain() => ExpenseAdded(
        expense: expense.toDomain(),
        summary: summary.toDomain(),
        budgetAlert: _alerts[budgetAlert.crossed],
      );
}
