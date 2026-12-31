// TASK-228 · TC-03 đến TC-12: đặt ngân sách chi tiêu, nút theo vai trò ở tab Chi tiêu RD-22.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/expense/presentation/expense_tab.dart';
import 'package:travel_connect/features/expense/state/expense_tab_controller.dart';

import '../../support/fake_trip_expense_repository.dart';

const _trip = 'trip-1';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _error = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
const _conflict = 'Chuyến đi vừa được sửa ở thiết bị khác. Vui lòng tải lại.';

TripExpense _e(int amount) => TripExpense(
  id: 'a',
  amountVnd: amount,
  category: ExpenseCategory.food,
  description: 'Bữa tối',
  date: DateTime(2026, 12, 12),
  activityId: null,
  version: 1,
);

class _Expenses extends FakeTripExpenseRepository {
  final saves = <(int, int)>[];

  /// Lỗi trả lần lượt; hết thì làm thật.
  final loadFailures = <Failure>[];
  final saveFailures = <Failure>[];
  Completer<void>? loadGate;
  Completer<void>? saveGate;
  Failure? summaryFailure;

  @override
  Future<Result<ExpenseSummary>> fetchSummary(String tripId) async {
    if (summaryFailure case final failure?) return Err(failure);
    return super.fetchSummary(tripId);
  }

  @override
  Future<Result<SpendingBudget>> fetchBudget(String tripId) async {
    await loadGate?.future;
    if (loadFailures.isNotEmpty) return Err(loadFailures.removeAt(0));
    return super.fetchBudget(tripId);
  }

  @override
  Future<Result<SpendingBudget>> setBudget(String tripId, {required int version, required int budgetVnd}) async {
    saves.add((version, budgetVnd));
    await saveGate?.future;
    if (saveFailures.isNotEmpty) return Err(saveFailures.removeAt(0));
    return super.setBudget(tripId, version: version, budgetVnd: budgetVnd);
  }
}

void main() {
  late _Expenses expenses;
  late int denied;
  setUp(() {
    expenses = _Expenses();
    denied = 0;
  });

  Widget host({bool canEdit = true, bool canSetBudget = true, double textScale = 1}) => ProviderScope(
    retry: (_, _) => null,
    overrides: [
      tripExpenseRepositoryProvider.overrideWithValue(expenses),
      expenseClockProvider.overrideWithValue(() => DateTime(2026, 12, 13)),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ExpenseTab(
                tripId: _trip,
                firstDay: DateTime(2026, 12, 12),
                lastDay: DateTime(2026, 12, 14),
                canEdit: canEdit,
                canSetBudget: canSetBudget,
                onDenied: () => denied++,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  void widgetTest(
    String description,
    Future<void> Function(WidgetTester) body, {
    Size size = const Size(1200, 3600),
  }) {
    testWidgets(description, (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await body(tester);
    });
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final set = find.widgetWithText(AppButton, 'Đặt ngân sách');
  final field = find.byKey(const Key('expense-budget-field'));
  final save = find.widgetWithText(AppButton, 'Lưu ngân sách');
  bool canSave(WidgetTester tester) => tester.widget<AppButton>(save).onPressed != null;
  String text(WidgetTester tester) => tester.widget<TextField>(field).controller!.text;

  Future<void> type(WidgetTester tester, String value) async {
    await tester.enterText(field, value);
    await tester.pump();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
  }

  /// Mở tấm từ menu ba chấm khi đã có ngân sách.
  Future<void> openEdit(WidgetTester tester) async {
    await open(tester);
    await tap(tester, find.byIcon(AppIcons.dotsThree));
    await tap(tester, find.text('Sửa ngân sách'));
  }

  widgetTest('TC-03, TC-04 · chưa có gì: đặt 5.000.000 thì khối tổng theo ngân sách mới', (tester) async {
    await open(tester);
    expect(set, findsOneWidget);
    expect(find.byIcon(AppIcons.dotsThree), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tap(tester, set);
    expect(find.text('Ngân sách cả chuyến'), findsOneWidget);
    expect(text(tester), isEmpty);
    expect(canSave(tester), isFalse);
    await type(tester, '0');
    expect(canSave(tester), isFalse);
    await type(tester, '5000000');
    expect(canSave(tester), isTrue);
    await tap(tester, save);

    expect(field, findsNothing);
    expect(find.text('Đã lưu ngân sách'), findsOneWidget);
    expect(expenses.saves, [(1, 5000000)]);
    expect(find.text('0 đ'), findsOneWidget);
    expect(find.text('/ 5.000.000 đ'), findsOneWidget);
    expect(find.text('Còn 5.000.000 đ'), findsOneWidget);
    expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);
    expect(set, findsNothing);
  });

  widgetTest('TC-05 · hạ ngân sách thấp hơn số đã chi vẫn lưu được', (tester) async {
    expenses
      ..seedExpenses(_trip, [_e(1560000)])
      ..seedBudget(_trip, 3000000);
    await openEdit(tester);
    expect(text(tester), '3.000.000');
    expect(canSave(tester), isFalse);
    await type(tester, '1500000');
    await tap(tester, save);
    expect(find.text('Vượt ngân sách 60.000 đ'), findsOneWidget);
  });

  widgetTest('TC-06 · chuyến vừa bị sửa ở nơi khác: giữ số đã nhập, tải lại rồi lưu bằng version mới', (tester) async {
    await open(tester);
    await tap(tester, set);
    await type(tester, '5000000');
    expenses.tripVersion = 7;
    await tap(tester, save);
    expect(find.text(_conflict), findsOneWidget);
    expect(text(tester), '5.000.000');
    expect(canSave(tester), isFalse);

    await tap(tester, find.text('Tải lại'));
    expect(text(tester), '5.000.000');
    expect(expenses.saves, hasLength(1), reason: 'không tự gửi lại');
    await tap(tester, save);
    expect(expenses.saves.last, (7, 5000000));
    expect(find.text('Đã lưu ngân sách'), findsOneWidget);
  });

  widgetTest('TC-06 · máy chủ đã có đúng số đang nhập: tải lại xong thì đóng, tab theo ngân sách mới', (tester) async {
    await open(tester);
    await tap(tester, set);
    await type(tester, '5000000');
    expenses
      ..tripVersion = 7
      ..seedBudget(_trip, 5000000);
    await tap(tester, save);
    await tap(tester, find.text('Tải lại'));
    expect(field, findsNothing);
    expect(expenses.saves, hasLength(1));
    expect(find.text('Đã lưu ngân sách'), findsOneWidget);
    expect(find.text('/ 5.000.000 đ'), findsOneWidget);
  });

  widgetTest('đang đọc chuyến: nhập được, chưa lưu được; số mới về không đè số đã gõ', (tester) async {
    expenses.seedBudget(_trip, 3000000);
    await open(tester);
    expenses
      ..loadGate = Completer<void>()
      ..seedBudget(_trip, 4000000);
    await tap(tester, find.byIcon(AppIcons.dotsThree));
    await tap(tester, find.text('Sửa ngân sách'));
    expect(text(tester), '3.000.000');
    await type(tester, '6000000');
    expect(canSave(tester), isFalse);
    expenses.loadGate!.complete();
    await tester.pumpAndSettle();
    expect(text(tester), '6.000.000');
    expect(canSave(tester), isTrue);
  });

  widgetTest('TC-12 · đọc chuyến lỗi thì có "Thử lại", chưa lưu được', (tester) async {
    expenses.loadFailures.add(const OfflineFailure());
    await open(tester);
    await tap(tester, set);
    expect(find.text(_offline), findsOneWidget);
    await type(tester, '5000000');
    expect(canSave(tester), isFalse);
    await tap(tester, find.text('Thử lại'));
    expect(find.text(_offline), findsNothing);
    expect(canSave(tester), isTrue);
  });

  for (final (name, failure, message) in <(String, Failure, String)>[
    ('mất mạng', const OfflineFailure(), _offline),
    ('lỗi máy chủ', const ServerFailure(), _error),
    (
      'số tiền sai theo máy chủ',
      const ApiFailure(
        code: 'TRIP_VALIDATION_FAILED',
        messageVi: 'Thông tin chuyến chưa hợp lệ.',
        fieldErrors: [
          FieldError(
            field: 'spendingBudgetVnd',
            code: 'TRIP_BUDGET_NOT_POSITIVE',
            messageVi: 'Ngân sách phải lớn hơn 0.',
          ),
        ],
      ),
      'Ngân sách phải lớn hơn 0.',
    ),
  ]) {
    widgetTest('TC-09 · lưu gặp $name: giữ tấm và số đã nhập, lưu lại được', (tester) async {
      expenses.saveFailures.add(failure);
      await open(tester);
      await tap(tester, set);
      await type(tester, '5000000');
      await tap(tester, save);
      expect(find.text(message), findsOneWidget);
      expect(text(tester), '5.000.000');
      await tap(tester, save);
      expect(find.text('Đã lưu ngân sách'), findsOneWidget);
    });
  }

  widgetTest('TC-09 · không còn là Trưởng nhóm: đóng tấm, báo và đọc lại vai trò', (tester) async {
    expenses.saveFailures.add(
      const ApiFailure(code: 'TRIP_NOT_OWNER', messageVi: 'Chỉ trưởng nhóm làm được việc này.'),
    );
    await open(tester);
    await tap(tester, set);
    await type(tester, '5000000');
    await tap(tester, save);
    expect(field, findsNothing);
    expect(find.text('Chỉ trưởng nhóm làm được việc này.'), findsOneWidget);
    expect(denied, 1);
  });

  widgetTest('BUG-065 · đang lưu mà kéo tấm xuống: tấm không đóng, lưu xong vẫn báo và tab theo số mới', (tester) async {
    await open(tester);
    await tap(tester, set);
    await type(tester, '5000000');
    expenses.saveGate = Completer<void>();
    await tester.tap(save);
    await tester.pump();
    await tester.drag(find.text('Ngân sách cả chuyến'), const Offset(0, 900));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(field, findsOneWidget);

    expenses.saveGate!.complete();
    await tester.pumpAndSettle();
    expect(field, findsNothing);
    expect(find.text('Đã lưu ngân sách'), findsOneWidget);
    expect(find.text('/ 5.000.000 đ'), findsOneWidget);
  });

  widgetTest('TC-10 · lưu được nhưng đọc lại tab lỗi: vẫn báo đã lưu, tab có "Thử lại"', (tester) async {
    await open(tester);
    await tap(tester, set);
    await type(tester, '5000000');
    expenses.summaryFailure = const ServerFailure();
    await tap(tester, save);
    expect(find.text('Đã lưu ngân sách'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  widgetTest('TC-07 · Người sửa không có lối ngân sách; Người xem không được mời thêm khoản chi', (tester) async {
    await tester.pumpWidget(host(canSetBudget: false));
    await tester.pumpAndSettle();
    expect(set, findsNothing);
    expect(find.byIcon(AppIcons.dotsThree), findsNothing);
    expect(find.text('Thêm khoản chi đầu tiên nhé.'), findsOneWidget);

    await tester.pumpWidget(host(canEdit: false, canSetBudget: false));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);
    expect(find.text('Thêm khoản chi đầu tiên nhé.'), findsNothing);
  });

  widgetTest('TC-11 · chữ 130%, màn 360dp, bàn phím mở: thấy ô nhập và nút lưu', (tester) async {
    await tester.pumpWidget(host(textScale: 1.3));
    await tester.pumpAndSettle();
    await tap(tester, set);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final keyboardTop = (2400 - 900) / 3;
    expect(tester.getBottomLeft(field).dy, lessThan(keyboardTop));
    expect(tester.getBottomLeft(save).dy, lessThanOrEqualTo(keyboardTop));
  }, size: const Size(1080, 2400));
}
