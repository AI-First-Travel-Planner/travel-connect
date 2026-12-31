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
  static String summary(String tripId) => '$_trips/${Uri.encodeComponent(tripId)}/summary';
  static String expenses(String tripId) => '$_trips/${Uri.encodeComponent(tripId)}/expenses';
}

/// Chi tiêu của chuyến qua `/api/app/v1/expense/trips/{tripId}` (`expense-api.md` v0.1 §2.1 đến §2.3).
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
