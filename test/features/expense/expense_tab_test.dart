// TASK-226 · TC-05 đến TC-12, TC-14: tab Chi tiêu RD-22 và luồng ghi khoản chi từ tab.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/expense/presentation/expense_form_screen.dart';
import 'package:travel_connect/features/expense/presentation/expense_tab.dart';
import 'package:travel_connect/features/expense/state/expense_tab_controller.dart';

import '../../support/fake_trip_expense_repository.dart';

const _trip = 'trip-1';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _error = 'Đã có lỗi xảy ra. Vui lòng thử lại.';

/// Chuyến 12/12 đến 14/12/2026 như design RD-22; hôm nay mặc định là 13/12.
final _first = DateTime(2026, 12, 12);
final _last = DateTime(2026, 12, 14);

TripExpense _e(String id, int amount, DateTime date, {ExpenseCategory category = ExpenseCategory.food, String? text}) =>
    TripExpense(
      id: id,
      amountVnd: amount,
      category: category,
      description: text ?? 'Khoản $id',
      date: date,
      activityId: null,
      version: 1,
    );

/// Sáu khoản, tổng 1.560.000; hai khoản trước ngày đi.
List<TripExpense> _sample() => [
      _e('khach-san', 900000, DateTime(2026, 12, 1), category: ExpenseCategory.lodging, text: 'Chỗ ở'),
      _e('ve', 220000, DateTime(2026, 12, 5), category: ExpenseCategory.tickets, text: 'Vé Bà Nà'),
      _e('mi-quang', 100000, DateTime(2026, 12, 12), text: 'Mì Quảng Cô Bảy'),
      _e('taxi', 150000, DateTime(2026, 12, 12), category: ExpenseCategory.transport, text: 'Đi lại'),
      _e('nuoc', 120000, DateTime(2026, 12, 12), category: ExpenseCategory.other, text: 'Khác'),
      _e('ca-phe', 70000, DateTime(2026, 12, 13), text: 'Cà phê sáng'),
    ];

class _Expenses extends FakeTripExpenseRepository {
  _Expenses(MockScenario Function() scenario) : super(scenario: scenario);

  final drafts = <ExpenseDraft>[];
  final keys = <String>[];

  /// Có thì giữ mọi lời đọc hoặc ghi tới khi hoàn thành.
  Completer<void>? readGate;
  Completer<void>? listGate;
  Completer<void>? addGate;

  /// Lỗi trả lần lượt cho các lần ghi; hết thì ghi thật.
  final addFailures = <Failure>[];
  Failure? readFailure;

  @override
  Future<Result<ExpenseSummary>> fetchSummary(String tripId) async {
    await readGate?.future;
    if (readFailure case final failure?) {
      summaryCalls++;
      return Err(failure);
    }
    return super.fetchSummary(tripId);
  }

  @override
  Future<Result<List<TripExpense>>> fetchAll(String tripId) async {
    await listGate?.future;
    return super.fetchAll(tripId);
  }

  @override
  Future<Result<ExpenseAdded>> add(String tripId, ExpenseDraft draft, String idempotencyKey) async {
    drafts.add(draft);
    keys.add(idempotencyKey);
    await addGate?.future;
    if (addFailures.isNotEmpty) return Err(addFailures.removeAt(0));
    return super.add(tripId, draft, idempotencyKey);
  }
}

void main() {
  late _Expenses expenses;
  var scenario = MockScenario.normal;
  var today = DateTime(2026, 12, 13);

  setUp(() {
    scenario = MockScenario.normal;
    today = DateTime(2026, 12, 13);
    expenses = _Expenses(() => scenario);
  });

  Widget host({double textScale = 1}) => ProviderScope(
        retry: (_, _) => null,
        overrides: [
          tripExpenseRepositoryProvider.overrideWithValue(expenses),
          expenseClockProvider.overrideWithValue(() => today),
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
          // Khung giống RD-63: thân tab nằm trong vùng cuộn chung với ảnh bìa, nút "+" chồng lên.
          home: Scaffold(
            body: Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    const SliverToBoxAdapter(child: SizedBox(height: 200)),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: ExpenseTab(tripId: _trip, firstDay: _first, lastDay: _last),
                    ),
                  ],
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: ExpenseAddButton(tripId: _trip, firstDay: _first, lastDay: _last),
                ),
              ],
            ),
          ),
        ),
      );

  void widgetTest(String description, Future<void> Function(WidgetTester) body,
      {Size size = const Size(1200, 6000)}) {
    testWidgets(description, (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await body(tester);
    });
  }

  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    await tester.pumpWidget(host(textScale: textScale));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final add = find.byTooltip('Thêm chi tiêu');
  final menu = find.byIcon(AppIcons.dotsThree);
  final save = find.widgetWithText(AppButton, 'Thêm chi tiêu');
  final amount = find.byKey(const Key('expense-amount-field'));

  Future<void> fill(WidgetTester tester, {String money = '450000', String? group = 'Ăn uống'}) async {
    await tester.enterText(amount, money);
    await tester.pump();
    if (group != null) await tap(tester, find.widgetWithText(AppChip, group));
  }

  group('TC-05 · trạng thái của tab', () {
    widgetTest('đang tải: khung xương, chưa có nút "+"', (tester) async {
      expenses.readGate = Completer<void>();
      await tester.pumpWidget(host());
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(Skeleton), findsOneWidget);
      expect(add, findsNothing);

      expenses.readGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(Skeleton), findsNothing);
      expect(add, findsOneWidget);
    });

    widgetTest('rỗng, chưa đặt ngân sách: 0 đ, không thanh tiến độ, không ba chấm', (tester) async {
      await open(tester);
      expect(find.text('Đã chi'), findsOneWidget);
      expect(find.text('0 đ'), findsOneWidget);
      expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);
      expect(find.text('Thêm khoản chi đầu tiên nhé.'), findsOneWidget);
      expect(find.text('Sắp có'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.textContaining('/ '), findsNothing);
      expect(menu, findsNothing);
      expect(add, findsOneWidget);
    });

    widgetTest('rỗng, đã đặt ngân sách: thanh trống, còn nguyên ngân sách', (tester) async {
      expenses.seedBudget(_trip, 5000000);
      await open(tester);
      expect(find.text('0 đ'), findsOneWidget);
      expect(find.text('/ 5.000.000 đ'), findsOneWidget);
      expect(find.text('Còn 5.000.000 đ'), findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0);
      expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);
    });

    widgetTest('lỗi rồi mất mạng, "Thử lại" đọc lại cả tổng hợp và danh sách', (tester) async {
      scenario = MockScenario.error;
      await open(tester);
      expect(find.text(_error), findsOneWidget);
      expect(add, findsNothing);
      expect((expenses.summaryCalls, expenses.listCalls), (1, 1));

      scenario = MockScenario.offline;
      await tap(tester, find.text('Thử lại'));
      expect(find.text(_offline), findsOneWidget);

      scenario = MockScenario.normal;
      await tap(tester, find.text('Thử lại'));
      expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);
      expect((expenses.summaryCalls, expenses.listCalls), (3, 3));
    });

    widgetTest('chỉ danh sách lỗi: cả tab ở trạng thái lỗi', (tester) async {
      expenses.listFailure = const ServerFailure();
      await open(tester);
      expect(find.text(_error), findsOneWidget);
      expect(find.text('Đã chi'), findsNothing);
    });

    widgetTest('chuyến không còn: báo không tìm thấy, không có "Thử lại"', (tester) async {
      expenses.readFailure = const ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'x');
      await open(tester);
      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      expect(add, findsNothing);
    });
  });

  group('TC-06 · khối tổng theo ngân sách', () {
    for (final (name, budget, day, line, value) in [
      ('dưới 80%', 3000000, 13, 'Còn 1.440.000 đ', 0.52),
      ('từ 80%, chuyến chưa kết thúc', 1800000, 14, 'Sắp hết ngân sách, còn 240.000 đ', 0.86),
      ('từ 80%, chuyến đã kết thúc', 1800000, 15, 'Còn 240.000 đ', 0.86),
      ('đúng 80%, chuyến chưa kết thúc', 1950000, 13, 'Sắp hết ngân sách, còn 390.000 đ', 0.8),
      ('đúng 80%, chuyến đã kết thúc', 1950000, 15, 'Còn 390.000 đ', 0.8),
      ('đúng 100%', 1560000, 13, 'Đã dùng 100% ngân sách', 1.0),
      ('vượt', 1500000, 13, 'Vượt ngân sách 60.000 đ', 1.0),
      ('vượt, chuyến đã kết thúc', 1500000, 20, 'Vượt ngân sách 60.000 đ', 1.0),
    ]) {
      widgetTest(name, (tester) async {
        today = DateTime(2026, 12, day);
        expenses
          ..seedExpenses(_trip, _sample())
          ..seedBudget(_trip, budget);
        await open(tester);
        expect(find.text('1.560.000 đ'), findsOneWidget);
        expect(find.text(line), findsOneWidget);
        expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, value);
      });
    }

    widgetTest('chưa đặt ngân sách: không thanh, không số ngân sách', (tester) async {
      expenses.seedExpenses(_trip, _sample());
      await open(tester);
      expect(find.text('1.560.000 đ'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.textContaining('/ '), findsNothing);
      expect(find.textContaining('Còn '), findsNothing);
    });
  });

  group('TC-07 · danh sách', () {
    /// Khoá từng nhóm, từng dòng đứng đúng thứ tự từ trên xuống.
    void expectOrder(WidgetTester tester, List<String> keys) {
      final tops = [for (final k in keys) tester.getTopLeft(find.byKey(Key(k))).dy];
      expect(tops, [...tops]..sort(), reason: '$keys');
    }

    Finder inGroup(String key, String text) =>
        find.descendant(of: find.byKey(Key('expense-group-$key')), matching: find.text(text));

    widgetTest('theo ngày: ngày mới trước, trước ngày đi gom vào cuối, có tổng từng nhóm', (tester) async {
      expenses.seedExpenses(_trip, _sample());
      await open(tester);
      expectOrder(tester, [
        'expense-group-2026-12-13', 'expense-ca-phe', //
        'expense-group-2026-12-12', 'expense-nuoc', 'expense-taxi', 'expense-mi-quang', //
        'expense-group-before', 'expense-ve', 'expense-khach-san',
      ]);
      expect(inGroup('2026-12-13', '13 thg 12, hôm nay'), findsOneWidget);
      expect(inGroup('2026-12-12', '12 thg 12'), findsOneWidget);
      expect(inGroup('2026-12-12', '370.000 đ'), findsOneWidget);
      expect(inGroup('before', 'Trước chuyến đi'), findsOneWidget);
      expect(inGroup('before', '1.120.000 đ'), findsOneWidget);
      // Máy chủ tự điền "Đi lại", "Chỗ ở", "Khác": hiện theo tên nhóm của design.
      for (final serverName in ['Đi lại', 'Chỗ ở', 'Khác']) {
        expect(find.text(serverName), findsNothing);
      }
      expect(inGroup('2026-12-12', 'Di chuyển'), findsNWidgets(2), reason: 'mô tả và dòng phụ');
    });

    widgetTest('theo nhóm rồi về theo ngày', (tester) async {
      expenses.seedExpenses(_trip, _sample());
      await open(tester);

      await tap(tester, menu);
      expect(find.text('Xem theo ngày'), findsNothing);
      await tap(tester, find.text('Xem theo nhóm'));
      for (final (key, total) in [
        ('food', '170.000 đ'),
        ('transport', '150.000 đ'),
        ('lodging', '900.000 đ'),
        ('tickets', '220.000 đ'),
        ('other', '120.000 đ'),
      ]) {
        expect(inGroup(key, total), findsWidgets);
      }
      expect(find.byKey(const Key('expense-group-shopping')), findsNothing, reason: 'nhóm không có khoản thì ẩn');
      expectOrder(tester, [for (final k in ['food', 'transport', 'lodging', 'tickets', 'other']) 'expense-group-$k']);
      expect(find.text('Trước chuyến đi'), findsNothing);

      await tap(tester, menu);
      await tap(tester, find.text('Xem theo ngày'));
      expect(find.text('13 thg 12, hôm nay'), findsOneWidget);
    });

    widgetTest('mô tả người dùng tự gõ trùng tên nhóm khác thì giữ nguyên', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 1000, _first, category: ExpenseCategory.food, text: 'Khác')]);
      await open(tester);
      expect(find.text('Khác'), findsOneWidget);
    });
  });

  group('ghi khoản chi từ tab', () {
    widgetTest('TC-08 · thiếu ô thì báo, đủ thì lưu: khoản mới vào danh sách, khối tổng theo máy chủ', (tester) async {
      expenses
        ..seedExpenses(_trip, _sample())
        ..seedBudget(_trip, 5000000);
      await open(tester);
      await tap(tester, add);
      expect(find.text('Còn thiếu: số tiền, nhóm chi phí'), findsOneWidget);
      expect(find.text('13 thg 12, hôm nay'), findsOneWidget, reason: 'ngày chi mặc định là hôm nay');
      expect(find.text('Ở đâu'), findsNothing);

      await tap(tester, save);
      expect(find.text('Nhập số tiền.'), findsOneWidget);
      expect(find.text('Chọn nhóm chi phí.'), findsOneWidget);
      expect(expenses.drafts, isEmpty);

      await fill(tester);
      expect(find.textContaining('Còn thiếu'), findsNothing);
      await tap(tester, save);

      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.text('Đã lưu'), findsOneWidget);
      expect(find.text('2.010.000 đ'), findsOneWidget);
      expect(find.text('Còn 2.990.000 đ'), findsOneWidget);
      expect(find.text('520.000 đ'), findsOneWidget, reason: 'tổng ngày 13/12');
      expect(
        tester.getTopLeft(find.text('450.000 đ')).dy,
        lessThan(tester.getTopLeft(find.text('Cà phê sáng')).dy),
        reason: 'ghi sau thì đứng trước trong ngày',
      );
      final draft = expenses.drafts.single;
      expect((draft.amountVnd, draft.category, draft.date), (450000, ExpenseCategory.food, DateTime(2026, 12, 13)));
      expect((draft.description, draft.activityId), (null, null));
      expect((expenses.summaryCalls, expenses.listCalls), (1, 1), reason: 'không đọc lại sau khi ghi');
    });

    for (final (name, budget, money, text) in [
      ('chạm 80%', 2450000, '450000', 'Đã lưu. Đã dùng 82% ngân sách'),
      ('vượt', 1950000, '450000', 'Đã lưu. Vượt ngân sách 60.000 đ'),
      ('đúng 100%', 2010000, '450000', 'Đã lưu. Đã dùng 100% ngân sách'),
    ]) {
      widgetTest('TC-09 · $name', (tester) async {
        expenses
          ..seedExpenses(_trip, _sample())
          ..seedBudget(_trip, budget);
        await open(tester);
        await tap(tester, add);
        await fill(tester, money: money);
        await tap(tester, save);
        expect(find.text(text), findsOneWidget);
      });
    }

    widgetTest('TC-10 · mỗi nội dung một khoá, đặt lại nội dung cũ thì dùng lại khoá cũ', (tester) async {
      await open(tester);
      await tap(tester, add);
      await fill(tester);
      expenses.addFailures.addAll(const [OfflineFailure(), OfflineFailure(), ServerFailure()]);

      await tap(tester, save);
      expect(find.text(_offline), findsOneWidget);
      expect(find.text('450.000'), findsOneWidget);
      await tap(tester, find.widgetWithText(TextButton, 'Thử lại'));
      await fill(tester, money: '500000', group: null);
      await tap(tester, save);
      expect(find.text(_error), findsOneWidget);
      await fill(tester, money: '450000', group: null);
      await tap(tester, save);

      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(expenses.keys, hasLength(4));
      final [a, b, c, d] = expenses.keys;
      expect(b, a);
      expect(c, isNot(a));
      expect(d, a);
      expect(find.text('Đã lưu'), findsOneWidget);
    });

    widgetTest('khoá bị máy chủ từ chối vì khác nội dung: "Thử lại" gửi khoá mới', (tester) async {
      await open(tester);
      await tap(tester, add);
      await fill(tester);
      expenses.addFailures.add(const ApiFailure(code: 'COMMON_IDEMPOTENCY_KEY_MISMATCH', messageVi: 'Mã đã dùng.'));
      await tap(tester, save);
      expect(find.text('Mã đã dùng.'), findsOneWidget);
      await tap(tester, find.widgetWithText(TextButton, 'Thử lại'));
      expect(expenses.keys.toSet(), hasLength(2));
    });

    widgetTest('TC-10 · đang gửi: bấm Back, nút đóng, bấm lưu lần nữa đều không có tác dụng', (tester) async {
      await open(tester);
      await tap(tester, add);
      await fill(tester);
      expenses.addGate = Completer<void>();
      await tester.tap(save);
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byTooltip('Đóng'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byType(AppButton), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      expect(find.text('Bỏ thay đổi vừa nhập?'), findsNothing);
      expect(expenses.keys, hasLength(1));

      expenses.addGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.text('Đã lưu'), findsOneWidget);
    });

    for (final code in ['TRIP_NOT_EDITOR', 'TRIP_NOT_FOUND']) {
      widgetTest('$code: dải lỗi chỉ có "Đóng"', (tester) async {
        await open(tester);
        await tap(tester, add);
        await fill(tester);
        expenses.addFailures.add(ApiFailure(code: code, messageVi: 'Câu của máy chủ.'));
        await tap(tester, save);
        expect(find.text('Câu của máy chủ.'), findsOneWidget);
        expect(find.text('Thử lại'), findsNothing);
        await tap(tester, find.widgetWithText(TextButton, 'Đóng'));
        expect(find.byType(ExpenseFormScreen), findsNothing);
        expect(find.text('Đã lưu'), findsNothing);
      });
    }

    for (final (name, day, sent) in [
      ('chưa tới ngày đi: gửi hôm nay', DateTime(2026, 11, 20), DateTime(2026, 11, 20)),
      ('đang đi: gửi ngày liền trước ngày đi', DateTime(2026, 12, 13), DateTime(2026, 12, 11)),
    ]) {
      widgetTest('TC-11 · "Trước chuyến đi", $name', (tester) async {
        today = day;
        await open(tester);
        await tap(tester, add);
        await tap(tester, find.byKey(const Key('expense-date-row')));
        expect(find.text('Đặt cọc, mua vé trước'), findsOneWidget);
        await tap(tester, find.text('Trước chuyến đi').last);
        expect(find.text('Trước chuyến đi'), findsOneWidget);
        await fill(tester);
        await tap(tester, save);
        expect(expenses.drafts.single.date, sent);
        expect(find.text('Trước chuyến đi'), findsOneWidget, reason: 'tiêu đề nhóm trên tab');
      });
    }

    widgetTest('ngày chi mặc định: chưa đi thì "Trước chuyến đi", đi xong thì ngày cuối', (tester) async {
      today = DateTime(2026, 11, 20);
      await open(tester);
      await tap(tester, add);
      expect(find.text('Trước chuyến đi'), findsOneWidget);
      await tap(tester, find.byTooltip('Đóng'));

      today = DateTime(2026, 12, 20);
      await tap(tester, add);
      expect(find.text('14 thg 12'), findsOneWidget);
    });

    widgetTest('TC-12 · người khác vừa ghi: đọc lại danh sách một lần', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 1000, _first)]);
      await open(tester);
      expenses.seedExpenses(_trip, [_e('a', 1000, _first), _e('cua-nguoi-khac', 2000, _first)]);
      await tap(tester, add);
      await fill(tester);
      await tap(tester, save);
      expect(find.text('Khoản cua-nguoi-khac'), findsOneWidget);
      expect(find.text('453.000 đ'), findsOneWidget);
      expect((expenses.summaryCalls, expenses.listCalls), (1, 2));
    });

    widgetTest('TC-12 · máy chủ đã nhận thì đóng màn ngay, không chờ đọc lại danh sách', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 1000, _first)]);
      await open(tester);
      expenses
        ..seedExpenses(_trip, [_e('a', 1000, _first), _e('b', 2000, _first)])
        ..listGate = Completer<void>();
      await tap(tester, add);
      await fill(tester);
      await tap(tester, save);
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.text('Đã lưu'), findsOneWidget);
      expect(find.text('453.000 đ'), findsOneWidget);
      expect(find.text('Khoản b'), findsNothing);

      expenses.listGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Khoản b'), findsOneWidget);
    });

    widgetTest('TC-12 · đọc lại lỗi: giữ danh sách đang có, không chuyển sang trạng thái lỗi', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 1000, _first)]);
      await open(tester);
      expenses
        ..seedExpenses(_trip, [_e('a', 1000, _first), _e('b', 2000, _first)])
        ..listFailure = const ServerFailure();
      await tap(tester, add);
      await fill(tester);
      await tap(tester, save);
      expect(find.text(_error), findsNothing);
      expect(find.text('Khoản a'), findsOneWidget);
      expect(find.text('450.000 đ'), findsWidgets);
      expect(find.text('453.000 đ'), findsOneWidget);
    });

    widgetTest('đóng khi đã nhập thì hỏi, chưa nhập thì đóng luôn', (tester) async {
      await open(tester);
      await tap(tester, add);
      await tap(tester, find.byTooltip('Đóng'));
      expect(find.byType(ExpenseFormScreen), findsNothing);

      await tap(tester, add);
      await fill(tester, group: null);
      await tap(tester, find.byTooltip('Đóng'));
      await tap(tester, find.text('Bỏ'));
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(expenses.drafts, isEmpty);
    });
  });

  group('TC-14 · chữ 130%, màn 360dp, trình đọc màn hình', () {
    widgetTest('tab và biểu mẫu không tràn', (tester) async {
      expenses
        ..seedExpenses(_trip, [
          ..._sample(),
          _e('dai', 9999999999, _first, text: 'Bữa tối hải sản cả nhà ở quán ven biển Mỹ Khê, có thêm nước và tráng miệng'),
        ])
        ..seedBudget(_trip, 10000000000);
      await open(tester, textScale: 1.3);
      expect(tester.takeException(), isNull);
      await tap(tester, menu);
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Xem theo nhóm'));
      expect(tester.takeException(), isNull);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tap(tester, find.byKey(const Key('expense-date-row')));
      expect(tester.takeException(), isNull);
    }, size: const Size(1080, 2400));

    widgetTest('dòng khoản chi đọc thành một câu, thanh tiến độ đọc phần trăm', (tester) async {
      final handle = tester.ensureSemantics();
      expenses
        ..seedExpenses(_trip, [_e('a', 450000, _first, text: 'Bữa tối')])
        ..seedBudget(_trip, 1000000);
      await open(tester);
      expect(find.bySemanticsLabel('Bữa tối, Ăn uống, 450.000 đ'), findsOneWidget);
      expect(find.bySemanticsLabel('Đã dùng 45% ngân sách'), findsOneWidget);
      handle.dispose();
    });
  });
}
