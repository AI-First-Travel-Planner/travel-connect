/// Chi phí ước tính của lịch trình theo `itinerary-api.md` §3.8. Mọi số tiền do máy chủ tính, app không cộng lại.
library;

/// Nhóm chi phí, xếp theo thứ tự hiện ở RD-64.
enum CostCategory { transport, lodging, dining, attractionTickets, parking, contingency }

enum CostStatus { known, partial, unknown, notApplicable }

class CostEstimate {
  const CostEstimate({
    required this.totalVnd,
    required this.budgetVnd,
    required this.isOverBudget,
    required this.overBudgetVnd,
    required this.isIncomplete,
    required this.excludesIntercityTransport,
    required this.travelerCountUsed,
    required this.isTravelerCountAssumed,
    required this.groups,
  });

  final int totalVnd;
  final int budgetVnd;
  final bool isOverBudget;
  final int overBudgetVnd;
  final bool isIncomplete;
  final bool excludesIntercityTransport;
  final int travelerCountUsed;

  /// Chưa có số người nên máy chủ tạm tính một người.
  final bool isTravelerCountAssumed;

  /// Các nhóm theo thứ tự của [CostCategory].
  final List<CostGroup> groups;
}

class CostGroup {
  const CostGroup({
    required this.category,
    required this.amountVnd,
    required this.status,
    this.basedOnTopChoice = false,
    this.sources = const [],
  });

  final CostCategory category;

  /// `null` là chưa biết, khác với 0 (BR-01).
  final int? amountVnd;
  final CostStatus status;

  /// Tính theo lựa chọn đứng đầu của chỗ ở, quán ăn.
  final bool basedOnTopChoice;
  final List<CostSource> sources;
}

class CostSource {
  const CostSource({required this.name, this.updatedAt});

  final String name;
  final DateTime? updatedAt;
}
