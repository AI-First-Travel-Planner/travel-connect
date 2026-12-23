/// Khoản chi của chuyến (`expense.md` v0.1-draft §3.2), dùng chung cho RD-57h, RD-22, RD-54 (TASK-029 §11 Q5).
/// Feature không import chéo nên domain chi tiêu nằm ở `core/shared` (rule 03 luật 3).
library;

import '../../../l10n/strings.dart';
import '../../../result/result.dart';

/// `category` (CQ-D15). Giá trị lạ từ máy chủ hiện như [other] (§3.2 Enum).
enum ExpenseCategory { food, transport, lodging, tickets, shopping, other }

extension ExpenseCategoryLabel on ExpenseCategory {
  /// Tên nhóm theo design RD-22; cũng là mô tả khi người dùng để trống (AC-CD-54.1).
  String get label => switch (this) {
        ExpenseCategory.food => L10n.expenseFood,
        ExpenseCategory.transport => L10n.expenseTransport,
        ExpenseCategory.lodging => L10n.expenseLodging,
        ExpenseCategory.tickets => L10n.expenseTickets,
        ExpenseCategory.shopping => L10n.expenseShopping,
        ExpenseCategory.other => L10n.expenseOther,
      };
}

/// Ngưỡng ngân sách chi tiêu khoản vừa ghi làm tổng chi vượt qua (`budgetAlert.crossed`, R-09.5).
enum BudgetAlert { reached80, exceeded100 }

class TripExpense {
  const TripExpense({
    required this.id,
    required this.amountVnd,
    required this.category,
    required this.description,
    required this.date,
    required this.activityId,
    required this.version,
  });

  final String id;
  final int amountVnd;
  final ExpenseCategory category;

  /// PII, không log. Máy chủ không bao giờ trả rỗng (thay bằng tên nhóm).
  final String description;
  final DateTime date;

  /// `null` là không gắn hoạt động (hoặc hoạt động đã bị xoá khỏi lịch).
  final String? activityId;
  final int version;
}

/// Thân §2.3 app gửi. Không có người trả, cách chia, ảnh: máy chủ dùng mặc định (TASK-029 §11 A3).
class ExpenseDraft {
  const ExpenseDraft({
    required this.amountVnd,
    required this.category,
    required this.date,
    this.description,
    this.activityId,
  });

  final int amountVnd;
  final ExpenseCategory category;
  final DateTime date;

  /// Trống thì không gửi; máy chủ lấy tên nhóm.
  final String? description;
  final String? activityId;
}

/// Kết quả `201` của §2.3: khoản vừa ghi và ngưỡng vừa chạm (đọc thêm `summary.budget` để viết câu báo).
class ExpenseAdded {
  const ExpenseAdded({required this.expense, this.budgetAlert, this.usedPercent, this.remainingVnd});

  final TripExpense expense;
  final BudgetAlert? budgetAlert;

  /// `summary.budget.usedPercent`, làm tròn xuống, có thể trên 100. `null` khi chuyến chưa đặt ngân sách.
  final int? usedPercent;

  /// `summary.budget.remainingVnd`, âm khi đã vượt.
  final int? remainingVnd;
}

/// Mọi hàm trả [Result], không throw qua lớp.
abstract interface class TripExpenseRepository {
  /// Khoản chi gắn [activityId] (§2.2 `activityId`, trang đầu `limit = 100`, TASK-029 §11 Q2).
  Future<Result<List<TripExpense>>> listForActivity(String tripId, String activityId);

  /// Ghi một khoản (§2.3). Cùng [idempotencyKey] trả đúng khoản đã ghi, không ghi lần hai.
  Future<Result<ExpenseAdded>> add(String tripId, ExpenseDraft draft, String idempotencyKey);
}
