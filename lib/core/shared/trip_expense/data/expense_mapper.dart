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

const _alerts = {'reached_80': BudgetAlert.reached80, 'exceeded_100': BudgetAlert.exceeded100};

/// Chuỗi enum gửi lên máy chủ.
String expenseCategoryCode(ExpenseCategory category) =>
    _categories.entries.firstWhere((e) => e.value == category).key;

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

extension ExpenseCreatedDtoMapper on ExpenseCreatedDto {
  ExpenseAdded toDomain() => ExpenseAdded(
        expense: expense.toDomain(),
        budgetAlert: _alerts[budgetAlert.crossed],
        usedPercent: summary.budget?.usedPercent,
        remainingVnd: summary.budget?.remainingVnd,
      );
}
