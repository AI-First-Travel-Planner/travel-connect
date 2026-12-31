// TASK-227 · TC-14 (gồm phần đọc, ghi của TASK-226), TASK-228 · TC-13: gọi `travel-backend` staging thật cho expense-api, không mock.
// Bỏ qua khi không truyền API_BASE_URL; ca có đăng nhập bỏ qua khi không có STAGING_ID_TOKEN. Chạy:
//   flutter test test/staging/trip_expense_staging_test.dart --dart-define-from-file=config/staging.json \
//     --dart-define=STAGING_ID_TOKEN=<id token>

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_expense/data/remote_trip_expense_repository.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

T _ok<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw TestFailure('Mong Ok, nhận $failure'),
};

String _code<T>(Result<T> result) => ((result as Err<T>).failure as ApiFailure).code;

void main() {
  ApiClient client(String? token) {
    final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
    addTearDown(client.close);
    return client;
  }

  test('không có token thì mọi lời gọi bị từ chối bằng lỗi chưa đăng nhập', () async {
    final repo = RemoteTripExpenseRepository(client(null));
    const trip = '01900000-0000-7000-8000-0000000b0001';
    const expense = '01900000-0000-7000-8000-0000000e1001';
    for (final failure in [
      (await repo.fetchSummary(trip) as Err).failure,
      (await repo.fetchAll(trip) as Err).failure,
      (await repo.edit(trip, expense, const ExpensePatch(version: 1, amountVnd: 1)) as Err).failure,
      (await repo.delete(trip, expense) as Err).failure,
    ]) {
      expect(failure, isA<UnauthenticatedFailure>());
    }
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('ghi, gửi lại cùng khoá, sửa, xung đột, xoá trong chuyến tự tạo', () async {
    final api = client(_idToken);
    final repo = RemoteTripExpenseRepository(api);
    final day = DateTime.now().add(const Duration(days: 30));
    final date = day.toIso8601String().substring(0, 10);
    final trip = _ok(
      await api.post(
        '/api/app/v1/trip/trips',
        idempotencyKey: generateUuidV7(),
        body: {
          'destinationIds': ['01900000-0000-7000-8000-000000000002'],
          'startDate': date,
          'endDate': date,
          'budgetVnd': 1000000,
        },
        parse: (data) => (data! as Map<String, dynamic>)['id'] as String,
      ),
    );
    addTearDown(() => api.delete('/api/app/v1/trip/trips/$trip', parse: (_) => null));

    final before = _ok(await repo.fetchSummary(trip));
    expect((before.totalSpentVnd, before.expenseCount, before.budget), (0, 0, null));

    final unset = _ok(await repo.fetchBudget(trip));
    expect(unset.budgetVnd, isNull);
    _ok(await repo.setBudget(trip, version: unset.version, budgetVnd: 5000));
    expect(_ok(await repo.fetchSummary(trip)).budget?.spendingBudgetVnd, 5000);
    expect(_code(await repo.setBudget(trip, version: unset.version, budgetVnd: 6000)), 'TRIP_VERSION_CONFLICT');

    final key = generateUuidV7();
    final draft = ExpenseDraft(
      amountVnd: 1000,
      category: ExpenseCategory.transport,
      date: DateTime(day.year, day.month, day.day),
    );
    final added = _ok(await repo.add(trip, draft, key));
    expect(added.summary.totalSpentVnd, 1000);
    expect(added.expense.hasDefaultDescription, isTrue, reason: 'mô tả trống: máy chủ lưu tên nhóm "Đi lại"');
    expect(_ok(await repo.add(trip, draft, key)).expense.id, added.expense.id);
    expect(_ok(await repo.fetchAll(trip)), hasLength(1));

    final id = added.expense.id;
    final edited = _ok(await repo.edit(trip, id, ExpensePatch(version: added.expense.version, amountVnd: 2000)));
    expect((edited.expense.amountVnd, edited.summary.totalSpentVnd), (2000, 2000));
    expect(
      _code(await repo.edit(trip, id, ExpensePatch(version: added.expense.version, amountVnd: 3000))),
      'EXPENSE_VERSION_CONFLICT',
    );
    expect(_ok(await repo.delete(trip, id)).expenseCount, 0);
    expect(_code(await repo.delete(trip, id)), 'EXPENSE_NOT_FOUND');
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}
