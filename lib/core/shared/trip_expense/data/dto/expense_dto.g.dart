// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExpenseDto _$ExpenseDtoFromJson(Map<String, dynamic> json) => _ExpenseDto(
  id: json['id'] as String,
  amountVnd: (json['amountVnd'] as num).toInt(),
  category: json['category'] as String,
  description: json['description'] as String,
  date: json['date'] as String,
  activityId: json['activityId'] as String?,
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$ExpenseDtoToJson(_ExpenseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'amountVnd': instance.amountVnd,
      'category': instance.category,
      'description': instance.description,
      'date': instance.date,
      'activityId': instance.activityId,
      'version': instance.version,
    };

_ExpenseCreatedDto _$ExpenseCreatedDtoFromJson(Map<String, dynamic> json) =>
    _ExpenseCreatedDto(
      expense: ExpenseDto.fromJson(json['expense'] as Map<String, dynamic>),
      summary: ExpenseSummaryDto.fromJson(
        json['summary'] as Map<String, dynamic>,
      ),
      budgetAlert: BudgetAlertDto.fromJson(
        json['budgetAlert'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$ExpenseCreatedDtoToJson(_ExpenseCreatedDto instance) =>
    <String, dynamic>{
      'expense': instance.expense.toJson(),
      'summary': instance.summary.toJson(),
      'budgetAlert': instance.budgetAlert.toJson(),
    };

_ExpenseSummaryDto _$ExpenseSummaryDtoFromJson(Map<String, dynamic> json) =>
    _ExpenseSummaryDto(
      totalSpentVnd: (json['totalSpentVnd'] as num).toInt(),
      expenseCount: (json['expenseCount'] as num).toInt(),
      budget: json['budget'] == null
          ? null
          : ExpenseBudgetDto.fromJson(json['budget'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ExpenseSummaryDtoToJson(_ExpenseSummaryDto instance) =>
    <String, dynamic>{
      'totalSpentVnd': instance.totalSpentVnd,
      'expenseCount': instance.expenseCount,
      'budget': instance.budget?.toJson(),
    };

_ExpenseBudgetDto _$ExpenseBudgetDtoFromJson(Map<String, dynamic> json) =>
    _ExpenseBudgetDto(
      spendingBudgetVnd: (json['spendingBudgetVnd'] as num).toInt(),
      usedPercent: (json['usedPercent'] as num).toInt(),
      remainingVnd: (json['remainingVnd'] as num).toInt(),
      threshold: json['threshold'] as String,
    );

Map<String, dynamic> _$ExpenseBudgetDtoToJson(_ExpenseBudgetDto instance) =>
    <String, dynamic>{
      'spendingBudgetVnd': instance.spendingBudgetVnd,
      'usedPercent': instance.usedPercent,
      'remainingVnd': instance.remainingVnd,
      'threshold': instance.threshold,
    };

_BudgetAlertDto _$BudgetAlertDtoFromJson(Map<String, dynamic> json) =>
    _BudgetAlertDto(crossed: json['crossed'] as String?);

Map<String, dynamic> _$BudgetAlertDtoToJson(_BudgetAlertDto instance) =>
    <String, dynamic>{'crossed': instance.crossed};
