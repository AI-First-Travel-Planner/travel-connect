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

/// Tên nhóm máy chủ lưu khi mô tả trống (`expense-api.md` §3.3).
const _defaultNames = {
  ExpenseCategory.food: 'Ăn uống',
  ExpenseCategory.transport: 'Đi lại',
  ExpenseCategory.lodging: 'Chỗ ở',
  ExpenseCategory.tickets: 'Vé',
  ExpenseCategory.shopping: 'Mua sắm',
  ExpenseCategory.other: 'Khác',
};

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
  final _budgets = <String, int?>{};
  var _seq = 0;

  /// Số lần đọc tổng hợp, đọc danh sách.
  var summaryCalls = 0;
  var listCalls = 0;

  /// Có thì chỉ lời đọc danh sách trả lỗi này.
  Failure? listFailure;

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

  int? _budget(String tripId) =>
      _budgets.containsKey(tripId) ? _budgets[tripId] : (tripId == fixtureExpenseTripId ? _fixtureBudgetVnd : null);

  /// §2.1: phần trăm làm tròn xuống, chưa đặt ngân sách thì `budget` là null.
  ExpenseSummary _summary(String tripId, List<TripExpense> rows) {
    final spent = rows.fold<int>(0, (sum, e) => sum + e.amountVnd);
    final budget = _budget(tripId);
    return ExpenseSummary(
      totalSpentVnd: spent,
      expenseCount: rows.length,
      budget: budget == null
          ? null
          : ExpenseBudget(
              spendingBudgetVnd: budget,
              usedPercent: spent * 100 ~/ budget,
              remainingVnd: budget - spent,
              threshold: spent >= budget
                  ? BudgetThreshold.exceeded100
                  : spent * 100 >= budget * 80
                      ? BudgetThreshold.reached80
                      : BudgetThreshold.none,
            ),
    );
  }

  /// Ngày giảm dần, rồi lúc ghi giảm dần (§2.2): khoản ghi sau nằm cuối danh sách trong bộ nhớ.
  List<TripExpense> _ordered(Iterable<TripExpense> rows) {
    final reversed = rows.toList().reversed.toList();
    final order = {for (final (i, e) in reversed.indexed) e.id: i};
    return reversed
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : order[a.id]!.compareTo(order[b.id]!);
      });
  }

  @override
  Future<Result<ExpenseSummary>> fetchSummary(String tripId) {
    summaryCalls++;
    return _run(() async => Ok(_summary(tripId, await _read(tripId))));
  }

  @override
  Future<Result<List<TripExpense>>> fetchAll(String tripId) {
    listCalls++;
    return _run(() async => switch (listFailure) {
          final failure? => Err(failure),
          null => Ok(_ordered(await _read(tripId))),
        });
  }

  @override
  Future<Result<List<TripExpense>>> listForActivity(String tripId, String activityId) => _run(() async {
        final rows = [for (final e in await _read(tripId)) if (e.activityId == activityId) e];
        return Ok(_ordered(rows));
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
          description: text.isEmpty ? _defaultNames[draft.category]! : text,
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
          summary: _summary(tripId, rows),
        );
        _byKey[idempotencyKey] = added;
        return Ok(added);
      });

  @override
  Future<Result<ExpenseAdded>> edit(String tripId, String expenseId, ExpensePatch patch) => _run(() async {
        final rows = await _read(tripId);
        final at = rows.indexWhere((e) => e.id == expenseId);
        if (at < 0) return const Err(_notFound);
        final old = rows[at];
        if (old.version != patch.version) {
          return const Err(
            ApiFailure(code: 'EXPENSE_VERSION_CONFLICT', messageVi: 'Khoản chi vừa được người khác sửa.'),
          );
        }
        final before = rows.fold<int>(0, (sum, e) => sum + e.amountVnd);
        final category = patch.category ?? old.category;
        final description = switch (patch.description) {
          // Đổi nhóm mà không gửi mô tả: mô tả đang là tên nhóm cũ thì đổi theo (§2.4).
          null => old.hasDefaultDescription ? _defaultNames[category]! : old.description,
          (value: final text) => text ?? _defaultNames[category]!,
        };
        final expense = rows[at] = TripExpense(
          id: old.id,
          amountVnd: patch.amountVnd ?? old.amountVnd,
          category: category,
          description: description,
          date: patch.date ?? old.date,
          activityId: patch.activityId == null ? old.activityId : patch.activityId!.value,
          version: old.version + 1,
        );
        final budget = _budget(tripId);
        return Ok(ExpenseAdded(
          expense: expense,
          budgetAlert: budget == null ? null : _crossed(before, before - old.amountVnd + expense.amountVnd, budget),
          summary: _summary(tripId, rows),
        ));
      });

  @override
  Future<Result<ExpenseSummary>> delete(String tripId, String expenseId) => _run(() async {
        final rows = await _read(tripId);
        final at = rows.indexWhere((e) => e.id == expenseId);
        if (at < 0) return const Err(_notFound);
        rows.removeAt(at);
        return Ok(_summary(tripId, rows));
      });

  /// `version` của chuyến; đặt khác số app đang giữ để dựng xung đột.
  var tripVersion = 1;

  @override
  Future<Result<SpendingBudget>> fetchBudget(String tripId) =>
      _run(() async => Ok(SpendingBudget(version: tripVersion, budgetVnd: _budget(tripId))));

  @override
  Future<Result<SpendingBudget>> setBudget(String tripId, {required int version, required int budgetVnd}) =>
      _run(() async {
        if (version != tripVersion) {
          return const Err(
            ApiFailure(
              code: 'TRIP_VERSION_CONFLICT',
              messageVi: 'Chuyến đi vừa được sửa ở thiết bị khác. Vui lòng tải lại.',
            ),
          );
        }
        _budgets[tripId] = budgetVnd;
        return Ok(SpendingBudget(version: ++tripVersion, budgetVnd: budgetVnd));
      });

  static const _notFound = ApiFailure(code: 'EXPENSE_NOT_FOUND', messageVi: 'Không tìm thấy khoản chi này.');

  /// Ngưỡng khoản này vừa vượt qua mà trước đó chưa vượt (§2.3 quy tắc 1); báo đúng một lần.
  static BudgetAlert? _crossed(int before, int after, int budget) {
    if (before * 100 < budget * 100 && after >= budget) return BudgetAlert.exceeded100;
    if (before * 100 < budget * 80 && after * 100 >= budget * 80 && after < budget) return BudgetAlert.reached80;
    return null;
  }

  /// Đặt sẵn các khoản chi của [tripId] để dựng tổng chi bất kỳ (TASK-029 TC-05, §11 Q6).
  @visibleForTesting
  void seedExpenses(String tripId, List<TripExpense> expenses) => _byTrip[tripId] = [...expenses];

  /// Ngân sách chi tiêu của [tripId]; `null` là chưa đặt.
  @visibleForTesting
  void seedBudget(String tripId, int? budgetVnd) => _budgets[tripId] = budgetVnd;

  @visibleForTesting
  List<TripExpense> debugExpenses(String tripId) => List.unmodifiable(_byTrip[tripId] ?? const []);
}
