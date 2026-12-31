import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/strings.dart';
import '../../../utils/format.dart';
import '../domain/trip_expense.dart';

/// Hậu tố tiền lấy từ [money] (MASTER §8) để ô nhập và chữ hiển thị không lệch nhau.
final String moneySuffix = money(0).split(' ').last;

/// Chấm nghìn khi gõ (AC-LT-28.2): chỉ giữ chữ số; gõ quá [maxValue] thì giữ số cũ.
class ThousandsFormatter extends TextInputFormatter {
  const ThousandsFormatter({this.maxValue = 999999999999});

  final int maxValue;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '').replaceFirst(RegExp(r'^0+'), '');
    if (digits.length > maxValue.toString().length || (digits.isNotEmpty && int.parse(digits) > maxValue)) {
      return oldValue;
    }
    final text = digits.isEmpty ? '' : money(int.parse(digits)).split(' ').first;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

/// Số tiền tối đa của một khoản chi (`expense-api.md` §2.3).
const expenseAmountMax = 10000000000;

/// Số trong ô tiền; trống là `null`.
int? parseMoney(String text) {
  final digits = text.replaceAll('.', '');
  return digits.isEmpty ? null : int.tryParse(digits);
}

IconData expenseCategoryIcon(ExpenseCategory category) => switch (category) {
      ExpenseCategory.food => Icons.restaurant,
      ExpenseCategory.transport => Icons.directions_bus,
      ExpenseCategory.lodging => Icons.bed_outlined,
      ExpenseCategory.tickets => Icons.confirmation_number_outlined,
      ExpenseCategory.shopping => Icons.shopping_bag_outlined,
      ExpenseCategory.other => Icons.more_horiz,
    };

/// Câu báo sau khi ghi, theo ngưỡng vừa chạm (AC-CD-54.2). Chạm đúng 100% vẫn là `exceeded_100` nhưng chưa vượt đồng
/// nào (BUG-021).
String expenseSavedText(ExpenseAdded added) => switch (added.budgetAlert) {
      BudgetAlert.reached80 when added.usedPercent != null => L10n.expenseSavedUsed(added.usedPercent!),
      BudgetAlert.exceeded100 when added.remainingVnd == 0 => L10n.expenseSavedUsed(100),
      BudgetAlert.exceeded100 when added.remainingVnd != null => L10n.expenseSavedOver(money(-added.remainingVnd!)),
      _ => L10n.expenseSaved,
    };
