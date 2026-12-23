import 'package:flutter/foundation.dart';

import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';
import 'package:travel_connect/core/shared/trip_expense/data/dto/expense_dto.dart';
import 'package:travel_connect/core/shared/trip_expense/data/expense_mapper.dart';

/// Chuyến mẫu của `expense.md` §5 (cùng chuyến mẫu của `itinerary.md` §5).
const fixtureExpenseTripId = '01900000-0000-7000-8000-0000000b0001';
const _fixturePath = 'expense/expenses_trip_b0001';

/// `spendingBudgetVnd` của chuyến mẫu (mock §5). Chuyến khác chưa đặt ngân sách.
const _fixtureBudgetVnd = 5000000;

/// Ràng buộc §2.3 (CQ-D16).
const _minAmount = 1;
const _maxAmount = 10000000000;
const _descriptionMax = 100;

ApiFailure _invalid(String field) => ApiFailure(
      code: 'EXPENSE_VALIDATION_FAILED',
      messageVi: 'Khoản chi chưa hợp lệ.',
      messageEn: 'The expense is invalid.',
      fieldErrors: [FieldError(field: field, code: 'EXPENSE_VALIDATION_FAILED', messageVi: 'Khoản chi chưa hợp lệ.')],
    );

/// Bản giả của chi tiêu chuyến: chuyến mẫu đọc fixture §2.2, chuyến khác bắt đầu rỗng; mọi khoản sống trong bộ nhớ.
/// Tính `budgetAlert` và giữ `Idempotency-Key` như máy chủ (`expense.md` §1.2, §2.3).
class FakeTripExpenseRepository implements TripExpenseRepository {
  FakeTripExpenseRepository({this.loader, MockScenario Function()? scenario})
      : _scenario = scenario ?? (() => MockScenario.normal);

  final FixtureLoader? loader;
  final MockScenario Function() _scenario;

  final _byTrip = <String, List<TripExpense>>{};
  final _byKey = <String, ExpenseAdded>{};
  var _seq = 0;

  Future<Result<T>> _run<T>(Future<Result<T>> Function() body) async {
    final failure = scenarioFailure(_scenario());
    if (failure != null) return Err(failure);
    return body();
  }

  Future<List<TripExpense>> _read(String tripId) async {
    final cached = _byTrip[tripId];
    if (cached != null) return cached;
    final loader = this.loader;
    final rows = <TripExpense>[];
    if (tripId == fixtureExpenseTripId && loader != null) {
      final raw = await loader.load(_fixturePath) as Map<String, dynamic>;
      for (final row in raw['data'] as List<dynamic>) {
        rows.add(ExpenseDto.fromJson(row as Map<String, dynamic>).toDomain());
      }
    }
    return _byTrip[tripId] = rows;
  }

  int? _budget(String tripId) => tripId == fixtureExpenseTripId ? _fixtureBudgetVnd : null;

  @override
  Future<Result<List<TripExpense>>> listForActivity(String tripId, String activityId) => _run(() async {
        final rows = [for (final e in await _read(tripId)) if (e.activityId == activityId) e];
        // Ngày giảm dần, rồi lúc ghi giảm dần (§2.2): khoản ghi sau nằm cuối danh sách trong bộ nhớ.
        final ordered = rows.reversed.toList()..sort((a, b) => b.date.compareTo(a.date));
        return Ok(ordered);
      });

  @override
  Future<Result<ExpenseAdded>> add(String tripId, ExpenseDraft draft, String idempotencyKey) => _run(() async {
        final replay = _byKey[idempotencyKey];
        if (replay != null) return Ok(replay);
        if (draft.amountVnd < _minAmount || draft.amountVnd > _maxAmount) return Err(_invalid('amountVnd'));
        final text = draft.description?.trim() ?? '';
        if (text.length > _descriptionMax) return Err(_invalid('description'));

        final rows = await _read(tripId);
        final before = rows.fold<int>(0, (sum, e) => sum + e.amountVnd);
        final expense = TripExpense(
          id: 'expense-${++_seq}',
          amountVnd: draft.amountVnd,
          category: draft.category,
          description: text.isEmpty ? draft.category.label : text,
          date: draft.date,
          activityId: draft.activityId,
          version: 1,
        );
        rows.add(expense);
        final after = before + draft.amountVnd;
        final budget = _budget(tripId);
        final added = ExpenseAdded(
          expense: expense,
          budgetAlert: budget == null ? null : _crossed(before, after, budget),
          usedPercent: budget == null ? null : after * 100 ~/ budget,
          remainingVnd: budget == null ? null : budget - after,
        );
        _byKey[idempotencyKey] = added;
        return Ok(added);
      });

  /// Ngưỡng khoản này vừa vượt qua mà trước đó chưa vượt (§2.3 quy tắc 1); báo đúng một lần.
  static BudgetAlert? _crossed(int before, int after, int budget) {
    if (before * 100 < budget * 100 && after >= budget) return BudgetAlert.exceeded100;
    if (before * 100 < budget * 80 && after * 100 >= budget * 80 && after < budget) return BudgetAlert.reached80;
    return null;
  }

  /// Đặt sẵn các khoản chi của [tripId] để dựng tổng chi bất kỳ (TASK-029 TC-05, §11 Q6).
  @visibleForTesting
  void seedExpenses(String tripId, List<TripExpense> expenses) => _byTrip[tripId] = [...expenses];

  @visibleForTesting
  List<TripExpense> debugExpenses(String tripId) => List.unmodifiable(_byTrip[tripId] ?? const []);
}
