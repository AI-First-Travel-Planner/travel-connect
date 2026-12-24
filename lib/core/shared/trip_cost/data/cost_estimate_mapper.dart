import '../domain/cost_estimate.dart';
import 'dto/cost_estimate_dto.dart';

const _categories = {
  'transport': CostCategory.transport,
  'lodging': CostCategory.lodging,
  'dining': CostCategory.dining,
  'attraction_tickets': CostCategory.attractionTickets,
  'parking': CostCategory.parking,
  'contingency': CostCategory.contingency,
};
const _statuses = {
  'known': CostStatus.known,
  'partial': CostStatus.partial,
  'unknown': CostStatus.unknown,
  'not_applicable': CostStatus.notApplicable,
};

extension CostEstimateDtoMapper on CostEstimateDto {
  CostEstimate toDomain() => CostEstimate(
    totalVnd: totalVnd,
    budgetVnd: budgetVnd,
    isOverBudget: isOverBudget,
    overBudgetVnd: overBudgetVnd,
    isIncomplete: isIncomplete,
    excludesIntercityTransport: excludesIntercityTransport,
    travelerCountUsed: travelerCountUsed,
    isTravelerCountAssumed: isTravelerCountAssumed,
    // Nhóm lạ bị bỏ, không hiện mã.
    groups: [for (final c in categories) ?c._toDomain()]
      ..sort((a, b) => a.category.index.compareTo(b.category.index)),
  );
}

extension on CostCategoryDto {
  CostGroup? _toDomain() {
    final known = _categories[category];
    if (known == null) return null;
    return CostGroup(
      category: known,
      amountVnd: amountVnd,
      status: _statuses[status] ?? CostStatus.unknown,
      basedOnTopChoice: basedOnTopChoice,
      sources: [for (final s in sources) CostSource(name: s.name, updatedAt: DateTime.tryParse(s.updatedAt ?? ''))],
    );
  }
}
