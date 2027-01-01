/// Khoản chi của chuyến (`expense-api.md` v0.1 §3), dùng chung cho RD-57h, RD-22, RD-54 (TASK-029 §11 Q5).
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

/// Tên nhóm máy chủ lưu làm mô tả khi người dùng để trống (§3.3). Khác chữ của design ở ba nhóm.
const _serverNames = {
  ExpenseCategory.food: 'Ăn uống',
  ExpenseCategory.transport: 'Đi lại',
  ExpenseCategory.lodging: 'Chỗ ở',
  ExpenseCategory.tickets: 'Vé',
  ExpenseCategory.shopping: 'Mua sắm',
  ExpenseCategory.other: 'Khác',
};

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

  /// Chữ hiện trên màn: mô tả máy chủ tự điền thì đổi sang tên nhóm của design, để một màn không có hai cách gọi
  /// (TASK-226 §6 luật 2). [description] giữ nguyên chữ máy chủ.
  String get title => hasDefaultDescription ? category.label : description;

  /// Mô tả là tên nhóm máy chủ tự điền, không phải chữ người dùng gõ.
  bool get hasDefaultDescription => description == _serverNames[category];
}

enum BudgetThreshold { none, reached80, exceeded100 }

/// Ngân sách chi tiêu của chuyến so với tổng đã chi (§3.1).
class ExpenseBudget {
  const ExpenseBudget({
    required this.spendingBudgetVnd,
    required this.usedPercent,
    required this.remainingVnd,
    required this.threshold,
  });

  final int spendingBudgetVnd;

  /// Làm tròn xuống, có thể trên 100.
  final int usedPercent;

  /// Âm khi đã vượt.
  final int remainingVnd;
  final BudgetThreshold threshold;
}

class ExpenseSummary {
  const ExpenseSummary({required this.totalSpentVnd, required this.expenseCount, required this.budget});

  final int totalSpentVnd;
  final int expenseCount;

  /// `null` là chưa đặt ngân sách chi tiêu, không phải 0.
  final ExpenseBudget? budget;
}

/// Ngân sách chi tiêu đang đặt trên chuyến, kèm `version` để sửa (`trip-api.md` v0.7 §2.4, §2.5). Khác ngân sách để
/// lên lịch (`budgetVnd`), app không gửi lẫn hai số (CQ-D14).
class SpendingBudget {
  const SpendingBudget({required this.version, required this.budgetVnd});

  final int version;

  /// `null` là chưa đặt.
  final int? budgetVnd;
}

/// Thân §2.3 app gửi.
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

/// Phần đã đổi của một khoản chi (§2.4). Field `null` là giữ nguyên, không gửi. [description], [activityId] bọc trong
/// record để phân biệt "không đổi" với "xoá trắng" (`value` là `null`).
class ExpensePatch {
  const ExpensePatch({
    required this.version,
    this.amountVnd,
    this.category,
    this.description,
    this.date,
    this.activityId,
  });

  final int version;
  final int? amountVnd;
  final ExpenseCategory? category;
  final ({String? value})? description;
  final DateTime? date;
  final ({String? value})? activityId;

  bool get isEmpty =>
      amountVnd == null && category == null && description == null && date == null && activityId == null;
}

/// Kết quả ghi (§2.3) hoặc sửa (§2.4): khoản vừa lưu, tổng hợp mới và ngưỡng vừa chạm.
class ExpenseAdded {
  const ExpenseAdded({required this.expense, required this.summary, this.budgetAlert});

  final TripExpense expense;
  final ExpenseSummary summary;
  final BudgetAlert? budgetAlert;

  int? get usedPercent => summary.budget?.usedPercent;
  int? get remainingVnd => summary.budget?.remainingVnd;
}

/// Mọi hàm trả [Result], không throw qua lớp.
abstract interface class TripExpenseRepository {
  /// Tổng đã chi và ngân sách (§2.1).
  Future<Result<ExpenseSummary>> fetchSummary(String tripId);

  /// Mọi khoản chi của chuyến, ngày mới trước, cùng ngày thì ghi sau trước (§2.2). Một trang lỗi thì cả danh sách lỗi.
  Future<Result<List<TripExpense>>> fetchAll(String tripId);

  /// Khoản chi gắn [activityId] (§2.2).
  Future<Result<List<TripExpense>>> listForActivity(String tripId, String activityId);

  /// Ghi một khoản (§2.3). Cùng [idempotencyKey] trả đúng khoản đã ghi, không ghi lần hai.
  Future<Result<ExpenseAdded>> add(String tripId, ExpenseDraft draft, String idempotencyKey);

  /// Sửa một khoản (§2.4). `version` cũ thì `409 EXPENSE_VERSION_CONFLICT`, không ghi đè.
  Future<Result<ExpenseAdded>> edit(String tripId, String expenseId, ExpensePatch patch);

  /// Xoá hẳn một khoản (§2.5), trả tổng hợp mới. Đã xoá rồi thì `404 EXPENSE_NOT_FOUND`.
  Future<Result<ExpenseSummary>> delete(String tripId, String expenseId);

  /// Ngân sách chi tiêu và `version` của chuyến, đọc ngay trước khi sửa.
  Future<Result<SpendingBudget>> fetchBudget(String tripId);

  /// Đặt ngân sách chi tiêu. Chỉ Trưởng nhóm (`403 TRIP_NOT_OWNER`); chuyến vừa đổi thì `409 TRIP_VERSION_CONFLICT`.
  Future<Result<SpendingBudget>> setBudget(String tripId, {required int version, required int budgetVnd});
}
