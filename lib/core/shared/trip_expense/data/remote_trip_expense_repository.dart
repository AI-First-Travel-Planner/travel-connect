import '../../../network/api_client.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/trip_expense.dart';
import 'dto/expense_dto.dart';
import 'expense_mapper.dart';

/// Trang lớn nhất contract cho phép (§2.2).
const _pageSize = 100;

abstract final class ExpenseApiPaths {
  static const _trips = '/api/app/v1/expense/trips';
  static String trip(String tripId) => '/api/app/v1/trip/trips/${Uri.encodeComponent(tripId)}';
  static String summary(String tripId) => '$_trips/${Uri.encodeComponent(tripId)}/summary';
  static String expenses(String tripId) => '$_trips/${Uri.encodeComponent(tripId)}/expenses';
  static String expense(String tripId, String expenseId) => '${expenses(tripId)}/${Uri.encodeComponent(expenseId)}';
}

/// Chi tiêu của chuyến qua `/api/app/v1/expense/trips/{tripId}` (`expense-api.md` v0.1 §2); ngân sách chi tiêu nằm trên
/// chuyến (`trip-api.md` v0.7 §2.5).
class RemoteTripExpenseRepository implements TripExpenseRepository {
  const RemoteTripExpenseRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<ExpenseSummary>> fetchSummary(String tripId) => _client.get(
        ExpenseApiPaths.summary(tripId),
        parse: (data) => ExpenseSummaryDto.fromJson(data! as Map<String, dynamic>).toDomain(),
      );

  @override
  Future<Result<List<TripExpense>>> fetchAll(String tripId) => _list(tripId);

  @override
  Future<Result<List<TripExpense>>> listForActivity(String tripId, String activityId) =>
      _list(tripId, activityId: activityId);

  @override
  Future<Result<ExpenseAdded>> add(String tripId, ExpenseDraft draft, String idempotencyKey) => _client.post(
        ExpenseApiPaths.expenses(tripId),
        idempotencyKey: idempotencyKey,
        body: {
          'amountVnd': draft.amountVnd,
          'category': expenseCategoryCode(draft.category),
          'date': expenseDateCode(draft.date),
          'description': ?draft.description,
          'activityId': ?draft.activityId,
        },
        parse: (data) => ExpenseCreatedDto.fromJson(data! as Map<String, dynamic>).toDomain(),
      );

  @override
  Future<Result<ExpenseAdded>> edit(String tripId, String expenseId, ExpensePatch patch) => _client.patch(
        ExpenseApiPaths.expense(tripId, expenseId),
        contentType: 'application/merge-patch+json',
        body: {
          'version': patch.version,
          'amountVnd': ?patch.amountVnd,
          if (patch.category case final category?) 'category': expenseCategoryCode(category),
          if (patch.description case final description?) 'description': description.value,
          if (patch.date case final date?) 'date': expenseDateCode(date),
          if (patch.activityId case final activityId?) 'activityId': activityId.value,
        },
        parse: (data) => ExpenseCreatedDto.fromJson(data! as Map<String, dynamic>).toDomain(),
      );

  @override
  Future<Result<ExpenseSummary>> delete(String tripId, String expenseId) => _client.delete(
        ExpenseApiPaths.expense(tripId, expenseId),
        parse: (data) => ExpenseSummaryDto.fromJson(
          (data! as Map<String, dynamic>)['summary'] as Map<String, dynamic>,
        ).toDomain(),
      );

  @override
  Future<Result<SpendingBudget>> fetchBudget(String tripId) =>
      _client.get(ExpenseApiPaths.trip(tripId), parse: _parseBudget);

  @override
  Future<Result<SpendingBudget>> setBudget(String tripId, {required int version, required int budgetVnd}) =>
      _client.patch(
        ExpenseApiPaths.trip(tripId),
        contentType: 'application/merge-patch+json',
        body: {'version': version, 'spendingBudgetVnd': budgetVnd},
        parse: _parseBudget,
      );

  static SpendingBudget _parseBudget(Object? data) {
    final trip = data! as Map<String, dynamic>;
    return SpendingBudget(version: trip['version'] as int, budgetVnd: trip['spendingBudgetVnd'] as int?);
  }

  Future<Result<List<TripExpense>>> _list(String tripId, {String? activityId}) async {
    final items = <String, TripExpense>{};
    var offset = 0;
    while (true) {
      final result = await _client.getEnvelope(
        ExpenseApiPaths.expenses(tripId),
        query: {'limit': _pageSize, 'offset': offset, 'activityId': ?activityId},
      );
      final (List<TripExpense>, int) page;
      switch (result) {
        case Err(:final failure):
          return Err(failure);
        case Ok(:final value):
          final parsed = _parsePage(value);
          if (parsed == null) return const Err(ServerFailure());
          page = parsed;
      }
      final (rows, total) = page;
      // Có người ghi thêm giữa hai trang thì khoản cuối trang trước lặp lại ở trang sau.
      for (final row in rows) {
        items.putIfAbsent(row.id, () => row);
      }
      offset += rows.length;
      if (rows.isEmpty || offset >= total) return Ok(items.values.toList());
    }
  }

  static (List<TripExpense>, int)? _parsePage(Map<String, dynamic> body) {
    try {
      return (
        [
          for (final row in body['data'] as List<dynamic>) ExpenseDto.fromJson(row as Map<String, dynamic>).toDomain(),
        ],
        (body['pagination'] as Map<String, dynamic>)['total'] as int,
      );
    } catch (_) {
      return null;
    }
  }
}
