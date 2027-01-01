// TASK-029 · TC-04, TC-05, TC-06, TC-14: kho chi tiêu dùng chung, bản giả cư xử như contract expense.md v0.1-draft.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import '../../../support/fake_trip_expense_repository.dart';
import 'package:travel_connect/core/shared/trip_expense/data/remote_trip_expense_repository.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';

const _trip = fixtureExpenseTripId;
const _baDuong = '01900000-0000-7000-8000-0000000a1004';
final _day1 = DateTime(2027, 1, 10);

T _ok<T>(Result<T> result) => switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw TestFailure('Mong Ok, nhận $failure'),
    };

Failure _err<T>(Result<T> result) => switch (result) {
      Ok() => throw TestFailure('Mong Err, nhận Ok'),
      Err(:final failure) => failure,
    };

TripExpense _expense(String id, int amount) => TripExpense(
      id: id,
      amountVnd: amount,
      category: ExpenseCategory.food,
      description: 'Khoản $id',
      date: _day1,
      activityId: null,
      version: 1,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var scenario = MockScenario.normal;
  late FakeTripExpenseRepository repo;

  setUp(() {
    scenario = MockScenario.normal;
    repo = FakeTripExpenseRepository(loader: FixtureLoader(rootBundle, Duration.zero), scenario: () => scenario);
  });

  test('TC-04 · cùng Idempotency-Key ghi một lần; không mô tả thì lấy tên nhóm', () async {
    final draft = ExpenseDraft(amountVnd: 120000, category: ExpenseCategory.food, date: _day1, activityId: _baDuong);
    final first = _ok(await repo.add('local-trip', draft, 'key-1'));
    final again = _ok(await repo.add('local-trip', draft, 'key-1'));
    expect(again.expense.id, first.expense.id);
    expect(first.expense.description, 'Ăn uống');
    expect(_ok(await repo.listForActivity('local-trip', _baDuong)), hasLength(1));
    // Chuyến cục bộ không có ngân sách chi tiêu: không báo ngưỡng.
    expect(first.budgetAlert, isNull);
  });

  test('TC-05 · tổng 3.900.000 thêm 150.000 chạm 80%, rồi vượt 5.000.000; cả hai vẫn lưu', () async {
    repo.seedExpenses(_trip, [_expense('a', 2000000), _expense('b', 1900000)]);
    final reached = _ok(await repo.add(
      _trip,
      ExpenseDraft(amountVnd: 150000, category: ExpenseCategory.food, date: _day1),
      'key-80',
    ));
    expect(reached.budgetAlert, BudgetAlert.reached80);
    expect(reached.usedPercent, 81);

    final exceeded = _ok(await repo.add(
      _trip,
      ExpenseDraft(amountVnd: 1000000, category: ExpenseCategory.shopping, date: _day1),
      'key-100',
    ));
    expect(exceeded.budgetAlert, BudgetAlert.exceeded100);
    expect(exceeded.remainingVnd, -50000);

    // Khoản sau đó không vượt thêm ngưỡng mới: không báo lại.
    final after = _ok(await repo.add(
      _trip,
      ExpenseDraft(amountVnd: 10000, category: ExpenseCategory.other, date: _day1),
      'key-more',
    ));
    expect(after.budgetAlert, isNull);
    expect(repo.debugExpenses(_trip), hasLength(5));
  });

  test('TC-06 · listForActivity của …0a1004 có một khoản 450.000; offline, error trả lỗi', () async {
    final rows = _ok(await repo.listForActivity(_trip, _baDuong));
    expect(rows, hasLength(1));
    expect(rows.single.amountVnd, 450000);
    expect(rows.single.description, 'Bữa tối Quán Bà Dưỡng');

    scenario = MockScenario.offline;
    expect(_err(await repo.listForActivity(_trip, _baDuong)), isA<OfflineFailure>());
    scenario = MockScenario.error;
    expect(_err(await repo.listForActivity(_trip, _baDuong)), isA<ServerFailure>());
  });

  test('số tiền ngoài 1 → 10.000.000.000 hoặc mô tả quá 100 ký tự trả EXPENSE_VALIDATION_FAILED', () async {
    final zero = _err(await repo.add(
      'local-trip',
      ExpenseDraft(amountVnd: 0, category: ExpenseCategory.food, date: _day1),
      'k0',
    )) as ApiFailure;
    expect(zero.code, 'EXPENSE_VALIDATION_FAILED');
    expect(zero.fieldErrors.single.field, 'amountVnd');

    final long = _err(await repo.add(
      'local-trip',
      ExpenseDraft(amountVnd: 1000, category: ExpenseCategory.food, date: _day1, description: 'x' * 101),
      'k1',
    )) as ApiFailure;
    expect(long.fieldErrors.single.field, 'description');
  });

  // Backend có chi tiêu từ 31/12: bản dev và bản thật gắn kho nối máy chủ (TASK-226 TC-15, thay ca chờ của 23/12).
  test('TC-15 · bản dev và bản thật gắn kho chi tiêu nối máy chủ', () {
    for (final overrides in [devOverrides, remoteOverrides]) {
      final container = ProviderContainer(overrides: overrides);
      addTearDown(container.dispose);
      expect(container.read(tripExpenseRepositoryProvider), isA<RemoteTripExpenseRepository>());
    }
  });
}
