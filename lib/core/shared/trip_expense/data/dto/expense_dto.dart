// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense_dto.freezed.dart';
part 'expense_dto.g.dart';

// DTO đọc đúng các field TASK-029 §5 dùng từ `expense.md` v0.1-draft; `paidBy`, `split`, `receiptUrl`,
// `createdBy`, `createdAt` thuộc RD-22 nên chưa đọc. Enum giữ dạng chuỗi để mapper đổi giá trị lạ thành `other`.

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

/// `ExpenseSummary` §3.1: app chỉ đọc `budget` để viết câu báo ngưỡng.
@freezed
abstract class ExpenseSummaryDto with _$ExpenseSummaryDto {
  @JsonSerializable(explicitToJson: true)
  const factory ExpenseSummaryDto({ExpenseBudgetDto? budget}) = _ExpenseSummaryDto;
  factory ExpenseSummaryDto.fromJson(Map<String, dynamic> json) => _$ExpenseSummaryDtoFromJson(json);
}

@freezed
abstract class ExpenseBudgetDto with _$ExpenseBudgetDto {
  const factory ExpenseBudgetDto({required int usedPercent, required int remainingVnd}) = _ExpenseBudgetDto;
  factory ExpenseBudgetDto.fromJson(Map<String, dynamic> json) => _$ExpenseBudgetDtoFromJson(json);
}

/// `crossed`: `reached_80` · `exceeded_100` · `null`.
@freezed
abstract class BudgetAlertDto with _$BudgetAlertDto {
  const factory BudgetAlertDto({String? crossed}) = _BudgetAlertDto;
  factory BudgetAlertDto.fromJson(Map<String, dynamic> json) => _$BudgetAlertDtoFromJson(json);
}
