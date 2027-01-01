// TASK-226 · TC-01 đến TC-04: đọc tổng hợp, danh sách và ghi khoản chi qua expense-api v0.1.
// TASK-227 · TC-01, TC-02: sửa, xoá.
// TASK-228 · TC-01, TC-02: ngân sách chi tiêu trên chuyến.

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_expense/data/remote_trip_expense_repository.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';

const _trip = '01900000-0000-7000-8000-0000000b0001';
const _base = '/api/app/v1/expense/trips/$_trip';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

ResponseBody _error(int status, String code, String messageVi) => _json({
      'success': false,
      'error': {'code': code, 'messageVi': messageVi},
    }, status: status);

(RemoteTripExpenseRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteTripExpenseRepository(client), adapter);
}

/// Ví dụ của `expense-api.md` §2.1.
Map<String, Object?> _summary({Object? budget = _budget}) => {
      'tripId': _trip,
      'totalSpentVnd': 2150000,
      'expenseCount': 6,
      'budget': budget,
      'byDay': [
        {'date': '2027-01-10', 'spentVnd': 1200000},
        {'date': '2027-01-11', 'spentVnd': 950000},
      ],
      'byCategory': [
        {'category': 'food', 'spentVnd': 1500000},
        {'category': 'transport', 'spentVnd': 650000},
      ],
    };

const _budget = {'spendingBudgetVnd': 5000000, 'usedPercent': 43, 'remainingVnd': 2850000, 'threshold': 'none'};

Map<String, Object?> _expense(String id, {String category = 'food', String? activityId}) => {
      'id': id,
      'amountVnd': 450000,
      'category': category,
      'description': 'Bữa tối',
      'date': '2027-01-10',
      'activityId': activityId,
      'createdBy': null,
      'createdAt': '2027-01-10T13:00:00Z',
      'version': 1,
    };

ResponseBody _page(Iterable<Map<String, Object?>> rows, {required int offset, required int total}) => _json({
      'success': true,
      'data': rows.toList(),
      'pagination': {'limit': 100, 'offset': offset, 'total': total},
    });

T _ok<T>(Result<T> result) => switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw TestFailure('Mong Ok, nhận $failure'),
    };

Failure _err<T>(Result<T> result) => switch (result) {
      Ok() => throw TestFailure('Mong Err, nhận Ok'),
      Err(:final failure) => failure,
    };

void main() {
  group('TC-01 · tổng hợp', () {
    test('đọc đúng ví dụ của contract', () async {
      final (repo, adapter) = _repo((_) => _json({'success': true, 'data': _summary()}));

      final summary = _ok(await repo.fetchSummary(_trip));

      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '$_base/summary');
      expect(summary.totalSpentVnd, 2150000);
      expect(summary.expenseCount, 6);
      expect(summary.budget!.spendingBudgetVnd, 5000000);
      expect(summary.budget!.usedPercent, 43);
      expect(summary.budget!.remainingVnd, 2850000);
      expect(summary.budget!.threshold, BudgetThreshold.none);
    });

    test('ngưỡng của contract đọc đúng, ngưỡng lạ coi như chưa chạm', () async {
      for (final (code, expected) in [
        ('reached_80', BudgetThreshold.reached80),
        ('exceeded_100', BudgetThreshold.exceeded100),
        ('reached_50', BudgetThreshold.none),
      ]) {
        final (repo, _) = _repo((_) => _json({
              'success': true,
              'data': _summary(budget: {..._budget, 'threshold': code}),
            }));
        expect(_ok(await repo.fetchSummary(_trip)).budget!.threshold, expected, reason: code);
      }
    });

    test('chưa đặt ngân sách thì budget là null, không thành 0', () async {
      final (repo, _) = _repo((_) => _json({'success': true, 'data': _summary(budget: null)}));
      expect(_ok(await repo.fetchSummary(_trip)).budget, isNull);
    });
  });

  group('TC-02 · danh sách nhiều trang', () {
    test('130 khoản: hai lời gọi, đủ và đúng thứ tự máy chủ trả', () async {
      final rows = [for (var i = 0; i < 130; i++) _expense('e-$i')];
      final (repo, adapter) = _repo((o) {
        final offset = o.queryParameters['offset'] as int;
        return _page(rows.skip(offset).take(100), offset: offset, total: 130);
      });

      final items = _ok(await repo.fetchAll(_trip));

      expect(adapter.requests.map((r) => r.path).toSet(), {'$_base/expenses'});
      expect(adapter.requests.map((r) => r.queryParameters), [
        {'limit': 100, 'offset': 0},
        {'limit': 100, 'offset': 100},
      ]);
      expect(items.map((e) => e.id), rows.map((r) => r['id']));
    });

    test('danh sách trôi giữa hai trang: bỏ khoản trùng, gặp trang rỗng thì dừng', () async {
      final (repo, adapter) = _repo((o) {
        final offset = o.queryParameters['offset'] as int;
        return switch (offset) {
          0 => _page([for (var i = 0; i < 100; i++) _expense('e-$i')], offset: 0, total: 150),
          100 => _page([_expense('e-99'), _expense('e-100')], offset: 100, total: 150),
          _ => _page(const [], offset: offset, total: 150),
        };
      });

      final items = _ok(await repo.fetchAll(_trip));

      expect(items, hasLength(101));
      expect(items.map((e) => e.id).toSet(), hasLength(101));
      expect(adapter.requests, hasLength(3));
    });

    test('theo hoạt động: gửi activityId; nhóm lạ đọc thành Khác', () async {
      final (repo, adapter) = _repo((_) => _page([_expense('e-1', category: 'spa', activityId: 'a-1')], offset: 0, total: 1));

      final items = _ok(await repo.listForActivity(_trip, 'a-1'));

      expect(adapter.requests.single.queryParameters, {'limit': 100, 'offset': 0, 'activityId': 'a-1'});
      expect(items.single.category, ExpenseCategory.other);
      expect(items.single.activityId, 'a-1');
    });
  });

  group('TC-03 · ghi khoản chi', () {
    (RemoteTripExpenseRepository, _Adapter) saved({String? crossed}) => _repo((_) => _json({
          'success': true,
          'data': {
            'expense': _expense('e-9'),
            'summary': _summary(),
            'budgetAlert': {'crossed': crossed},
          },
        }, status: 201));

    test('từ tab: không có activityId, mô tả trống thì không gửi', () async {
      final (repo, adapter) = saved();

      final added = _ok(await repo.add(
        _trip,
        ExpenseDraft(amountVnd: 450000, category: ExpenseCategory.transport, date: DateTime(2027, 1, 9)),
        'key-1',
      ));

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '$_base/expenses');
      expect(request.headers['Idempotency-Key'], 'key-1');
      expect(request.data, {'amountVnd': 450000, 'category': 'transport', 'date': '2027-01-09'});
      expect(added.expense.id, 'e-9');
      expect(added.budgetAlert, isNull);
      expect(added.summary.totalSpentVnd, 2150000);
    });

    test('từ hoạt động: gửi mô tả và mã hoạt động, đọc ngưỡng vừa chạm', () async {
      final (repo, adapter) = saved(crossed: 'reached_80');

      final added = _ok(await repo.add(
        _trip,
        ExpenseDraft(
          amountVnd: 1000,
          category: ExpenseCategory.food,
          date: DateTime(2027, 1, 10),
          description: 'Cà phê',
          activityId: 'a-1',
        ),
        'key-2',
      ));

      expect(adapter.requests.single.data, {
        'amountVnd': 1000,
        'category': 'food',
        'date': '2027-01-10',
        'description': 'Cà phê',
        'activityId': 'a-1',
      });
      expect(added.budgetAlert, BudgetAlert.reached80);
    });
  });

  group('TASK-227 TC-01 · sửa khoản chi', () {
    Future<Object?> bodyOf(ExpensePatch patch) async {
      final (repo, adapter) = _repo((_) => _json({
            'success': true,
            'data': {
              'expense': {..._expense('e-1'), 'version': 4},
              'summary': _summary(),
              'budgetAlert': {'crossed': null},
            },
          }));
      final saved = _ok(await repo.edit(_trip, 'e-1', patch));
      expect(saved.expense.version, 4);
      expect(saved.summary.totalSpentVnd, 2150000);
      final request = adapter.requests.single;
      expect((request.method, request.path), ('PATCH', '$_base/expenses/e-1'));
      expect(request.contentType, 'application/merge-patch+json');
      expect(request.headers.containsKey('Idempotency-Key'), isFalse);
      return request.data;
    }

    test('chỉ gửi version và phần đã đổi', () async {
      expect(await bodyOf(const ExpensePatch(version: 3, amountVnd: 500000)), {'version': 3, 'amountVnd': 500000});
      expect(await bodyOf(const ExpensePatch(version: 3, category: ExpenseCategory.tickets)), {
        'version': 3,
        'category': 'tickets',
      });
      expect(await bodyOf(ExpensePatch(version: 3, date: DateTime(2027, 1, 9))), {'version': 3, 'date': '2027-01-09'});
    });

    test('xoá trắng mô tả, bỏ gắn nơi thì gửi null; có giá trị thì gửi giá trị', () async {
      expect(await bodyOf(const ExpensePatch(version: 3, description: (value: null))), {
        'version': 3,
        'description': null,
      });
      expect(await bodyOf(const ExpensePatch(version: 3, activityId: (value: null))), {
        'version': 3,
        'activityId': null,
      });
      expect(await bodyOf(const ExpensePatch(version: 3, description: (value: 'Bún'), activityId: (value: 'a-1'))), {
        'version': 3,
        'description': 'Bún',
        'activityId': 'a-1',
      });
    });
  });

  group('TASK-227 TC-02 · xoá khoản chi', () {
    test('200: đọc tổng hợp mới', () async {
      final (repo, adapter) = _repo((_) => _json({
            'success': true,
            'data': {'id': 'e-1', 'deletedAt': '2027-01-10T13:00:00Z', 'summary': _summary()},
          }));
      expect(_ok(await repo.delete(_trip, 'e-1')).expenseCount, 6);
      expect((adapter.requests.single.method, adapter.requests.single.path), ('DELETE', '$_base/expenses/e-1'));
    });

    test('404, 5xx, mất mạng', () async {
      final (gone, _) = _repo((_) => _error(404, 'EXPENSE_NOT_FOUND', 'Không tìm thấy khoản chi này.'));
      expect((_err(await gone.delete(_trip, 'e-1')) as ApiFailure).code, 'EXPENSE_NOT_FOUND');
      final (down, _) = _repo((_) => _error(503, 'COMMON_UNAVAILABLE', 'Bận'));
      expect(_err(await down.delete(_trip, 'e-1')), isA<ServerFailure>());
      final (offline, _) = _repo((o) => throw DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
            error: const SocketException('mất mạng'),
          ));
      expect(_err(await offline.delete(_trip, 'e-1')), isA<OfflineFailure>());
    });
  });

  group('TASK-228 · ngân sách chi tiêu', () {
    Map<String, Object?> trip({Object? budget}) => {
          'id': _trip,
          'version': 3,
          'myRole': 'owner',
          'budgetVnd': 9000000,
          'spendingBudgetVnd': budget,
        };

    test('TC-01 · đọc version và ngân sách chi tiêu, không lẫn ngân sách lên lịch', () async {
      final (repo, adapter) = _repo((_) => _json({'success': true, 'data': trip(budget: 5000000)}));
      final budget = _ok(await repo.fetchBudget(_trip));
      expect((budget.version, budget.budgetVnd), (3, 5000000));
      expect((adapter.requests.single.method, adapter.requests.single.path), ('GET', '/api/app/v1/trip/trips/$_trip'));

      final (unset, _) = _repo((_) => _json({'success': true, 'data': trip()}));
      expect(_ok(await unset.fetchBudget(_trip)).budgetVnd, isNull);
    });

    test('TC-02 · chỉ gửi version và spendingBudgetVnd', () async {
      final (repo, adapter) = _repo((_) => _json({'success': true, 'data': trip(budget: 5000000)}));
      _ok(await repo.setBudget(_trip, version: 3, budgetVnd: 5000000));
      final request = adapter.requests.single;
      expect((request.method, request.path), ('PATCH', '/api/app/v1/trip/trips/$_trip'));
      expect(request.contentType, 'application/merge-patch+json');
      expect(request.data, {'version': 3, 'spendingBudgetVnd': 5000000});
    });
  });

  group('TC-04 · lỗi', () {
    test('thân sai hình dạng và 5xx là ServerFailure', () async {
      final (bad, _) = _repo((_) => _json({
            'success': true,
            'data': {'totalSpentVnd': 'nhiều'},
          }));
      expect(_err(await bad.fetchSummary(_trip)), isA<ServerFailure>());

      final (noPage, _) = _repo((_) => _json({'success': true, 'data': <Object>[]}));
      expect(_err(await noPage.fetchAll(_trip)), isA<ServerFailure>());

      final (down, _) = _repo((_) => _error(503, 'COMMON_UNAVAILABLE', 'Bận'));
      expect(_err(await down.fetchAll(_trip)), isA<ServerFailure>());
    });

    test('mất mạng là OfflineFailure', () async {
      final (repo, _) = _repo((o) => throw DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
            error: const SocketException('mất mạng'),
          ));
      expect(_err(await repo.fetchSummary(_trip)), isA<OfflineFailure>());
    });

    test('trang sau lỗi thì cả danh sách lỗi, không trả danh sách thiếu', () async {
      final (repo, _) = _repo((o) => o.queryParameters['offset'] == 0
          ? _page([for (var i = 0; i < 100; i++) _expense('e-$i')], offset: 0, total: 130)
          : _error(500, 'COMMON_INTERNAL_ERROR', 'Lỗi'));
      expect(_err(await repo.fetchAll(_trip)), isA<ServerFailure>());
    });

    test('Người xem ghi khoản chi: giữ mã và câu của máy chủ', () async {
      final (repo, _) = _repo((_) => _error(403, 'TRIP_NOT_EDITOR', 'Bạn chỉ xem được chuyến này, chưa sửa được.'));
      final failure = _err(await repo.add(
        _trip,
        ExpenseDraft(amountVnd: 1, category: ExpenseCategory.food, date: DateTime(2027, 1, 10)),
        'k',
      )) as ApiFailure;
      expect(failure.code, 'TRIP_NOT_EDITOR');
      expect(failure.displayMessage, 'Bạn chỉ xem được chuyến này, chưa sửa được.');
    });
  });
}
