// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense_dto.freezed.dart';
part 'expense_dto.g.dart';

// DTO chỉ đọc các field app dùng của `expense-api.md` v0.1 (TASK-226 §5). Enum giữ dạng chuỗi để mapper đổi giá trị lạ.

/// `Expense` §3.2.
@freezed
abstract class ExpenseDto with _$ExpenseDto {
  const factory ExpenseDto({
    required String id,
    required int amountVnd,
    required String category,
    required String description,
    required String date,
    String? activityId,
    required int version,
  }) = _ExpenseDto;
  factory ExpenseDto.fromJson(Map<String, dynamic> json) => _$ExpenseDtoFromJson(json);
}

/// Thân `201` của §2.3: `{ expense, summary, budgetAlert }`.
@freezed
abstract class ExpenseCreatedDto with _$ExpenseCreatedDto {
  @JsonSerializable(explicitToJson: true)
  const factory ExpenseCreatedDto({
    required ExpenseDto expense,
    required ExpenseSummaryDto summary,
    required BudgetAlertDto budgetAlert,
  }) = _ExpenseCreatedDto;
  factory ExpenseCreatedDto.fromJson(Map<String, dynamic> json) => _$ExpenseCreatedDtoFromJson(json);
}

/// `ExpenseSummary` §3.1.
@freezed
abstract class ExpenseSummaryDto with _$ExpenseSummaryDto {
  @JsonSerializable(explicitToJson: true)
  const factory ExpenseSummaryDto({
    required int totalSpentVnd,
    required int expenseCount,
    ExpenseBudgetDto? budget,
  }) = _ExpenseSummaryDto;
  factory ExpenseSummaryDto.fromJson(Map<String, dynamic> json) => _$ExpenseSummaryDtoFromJson(json);
}

@freezed
abstract class ExpenseBudgetDto with _$ExpenseBudgetDto {
  const factory ExpenseBudgetDto({
    required int spendingBudgetVnd,
    required int usedPercent,
    required int remainingVnd,
    required String threshold,
  }) = _ExpenseBudgetDto;
  factory ExpenseBudgetDto.fromJson(Map<String, dynamic> json) => _$ExpenseBudgetDtoFromJson(json);
}

/// `crossed`: `reached_80` · `exceeded_100` · `null`.
@freezed
abstract class BudgetAlertDto with _$BudgetAlertDto {
  const factory BudgetAlertDto({String? crossed}) = _BudgetAlertDto;
  factory BudgetAlertDto.fromJson(Map<String, dynamic> json) => _$BudgetAlertDtoFromJson(json);
}
