// TASK-227 · TC-03 đến TC-13: sửa, xoá khoản chi và gắn nơi trong lịch, mở từ tab Chi tiêu RD-22.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/expense/presentation/expense_form_screen.dart';
import 'package:travel_connect/features/expense/presentation/expense_tab.dart';
import 'package:travel_connect/features/expense/state/expense_tab_controller.dart';

import '../../support/fake_trip_expense_repository.dart';

const _trip = 'trip-1';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _conflict = 'Khoản chi vừa được người khác sửa.';
final _first = DateTime(2026, 12, 12);
final _last = DateTime(2026, 12, 14);

final _places = [
  ExpensePlace(activityId: 'cho-dem', name: 'Chợ đêm Sơn Trà', date: DateTime(2026, 12, 13), startTime: 1140),
  ExpensePlace(activityId: 'linh-ung', name: 'Chùa Linh Ứng', date: DateTime(2026, 12, 12), startTime: 570),
  ExpensePlace(activityId: 'mi-quang', name: 'Mì Quảng Cô Bảy', date: DateTime(2026, 12, 12), startTime: 720),
];

TripExpense _e(
  String id,
  int amount, {
  DateTime? date,
  ExpenseCategory category = ExpenseCategory.food,
  String text = 'Bữa tối',
  String? activityId,
  int version = 1,
}) => TripExpense(
  id: id,
  amountVnd: amount,
  category: category,
  description: text,
  date: date ?? _first,
  activityId: activityId,
  version: version,
);

class _Expenses extends FakeTripExpenseRepository {
  final patches = <ExpensePatch>[];
  final deletes = <String>[];

  /// Lỗi trả lần lượt cho các lần sửa, xoá; hết thì làm thật.
  final editFailures = <Failure>[];
  final deleteFailures = <Failure>[];
  Failure? readFailure;

  @override
  Future<Result<ExpenseSummary>> fetchSummary(String tripId) async {
    if (readFailure case final failure?) return Err(failure);
    return super.fetchSummary(tripId);
  }

  @override
  Future<Result<ExpenseAdded>> edit(String tripId, String expenseId, ExpensePatch patch) async {
    patches.add(patch);
    if (editFailures.isNotEmpty) return Err(editFailures.removeAt(0));
    return super.edit(tripId, expenseId, patch);
  }

  @override
  Future<Result<ExpenseSummary>> delete(String tripId, String expenseId) async {
    deletes.add(expenseId);
    if (deleteFailures.isNotEmpty) return Err(deleteFailures.removeAt(0));
    return super.delete(tripId, expenseId);
  }
}

void main() {
  late _Expenses expenses;
  setUp(() => expenses = _Expenses());

  Widget host({double textScale = 1}) => ProviderScope(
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
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ExpenseTab(tripId: _trip, firstDay: _first, lastDay: _last, places: _places),
                ),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: ExpenseAddButton(tripId: _trip, firstDay: _first, lastDay: _last, places: _places),
            ),
          ],
        ),
      ),
    ),
  );

  void widgetTest(
    String description,
    Future<void> Function(WidgetTester) body, {
    Size size = const Size(1200, 6000),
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

  /// Mở tab rồi bấm khoản [id].
  Future<void> open(WidgetTester tester, String id, {double textScale = 1}) async {
    await tester.pumpWidget(host(textScale: textScale));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(Key('expense-$id')));
    expect(find.text('Sửa chi tiêu'), findsOneWidget);
  }

  final amount = find.byKey(const Key('expense-amount-field'));
  final description = find.byKey(const Key('expense-description-field'));
  final placeRow = find.byKey(const Key('expense-place-row'));
  final save = find.widgetWithText(AppButton, 'Lưu');
  final remove = find.byTooltip('Xoá khoản chi');
  bool canSave(WidgetTester tester) => tester.widget<AppButton>(save).onPressed != null;
  String textOf(WidgetTester tester, Finder field) => tester.widget<TextField>(field).controller!.text;

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pump();
  }

  widgetTest('TC-03 · điền sẵn đủ năm phần; đổi rồi đặt lại như cũ thì "Lưu" lại mờ', (tester) async {
    expenses.seedExpenses(_trip, [_e('a', 450000, activityId: 'linh-ung')]);
    await open(tester, 'a');
    expect(textOf(tester, amount), '450.000');
    expect(textOf(tester, description), 'Bữa tối');
    expect(tester.widget<AppChip>(find.widgetWithText(AppChip, 'Ăn uống')).selected, isTrue);
    expect(find.text('12 thg 12'), findsOneWidget);
    expect(find.text('Chùa Linh Ứng'), findsOneWidget);
    expect(canSave(tester), isFalse);

    await type(tester, amount, '500000');
    expect(canSave(tester), isTrue);
    await type(tester, amount, '450000');
    expect(canSave(tester), isFalse);

    await type(tester, amount, '');
    expect(find.text('Còn thiếu: số tiền'), findsOneWidget);
    await tap(tester, save);
    expect(find.text('Nhập số tiền.'), findsOneWidget);
    expect(expenses.patches, isEmpty);
  });

  widgetTest('TC-04 · mô tả máy chủ tự điền thì để trống; đổi nhóm không gửi mô tả', (tester) async {
    expenses.seedExpenses(_trip, [_e('a', 90000, category: ExpenseCategory.transport, text: 'Đi lại')]);
    await open(tester, 'a');
    expect(textOf(tester, description), isEmpty);
    await tap(tester, find.widgetWithText(AppChip, 'Vé'));
    await tap(tester, save);
    final patch = expenses.patches.single;
    expect((patch.version, patch.category, patch.description), (1, ExpenseCategory.tickets, null));
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('Vé'), findsNWidgets(2), reason: 'tên khoản và dòng phụ');
  });

  widgetTest('TC-05 · sửa số tiền cập nhật tại chỗ; đổi ngày thì đọc lại danh sách một lần', (tester) async {
    expenses.seedExpenses(_trip, [_e('a', 450000), _e('b', 100000, text: 'Nước')]);
    await open(tester, 'a');
    expect(expenses.listCalls, 1);
    await type(tester, amount, '500000');
    await tap(tester, save);
    expect((expenses.patches.single.amountVnd, expenses.patches.single.date), (500000, null));
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('500.000 đ'), findsOneWidget);
    expect(find.text('600.000 đ'), findsWidgets);
    expect(expenses.listCalls, 1);

    await tap(tester, find.byKey(const Key('expense-a')));
    await tap(tester, find.byKey(const Key('expense-date-row')));
    await tap(tester, find.text('14 thg 12'));
    await tap(tester, save);
    expect(expenses.patches.last.date, DateTime(2026, 12, 14));
    expect(expenses.patches.last.version, 2);
    expect(find.byKey(const Key('expense-group-2026-12-14')), findsOneWidget);
    expect(expenses.listCalls, 2);
  });

  widgetTest('TC-06 · người khác vừa sửa: tải lại giữ ô mình đổi, ô khác theo bản mới', (tester) async {
    expenses.seedExpenses(_trip, [_e('a', 450000)]);
    await open(tester, 'a');
    expenses.seedExpenses(_trip, [_e('a', 700000, version: 5)]);
    await type(tester, description, 'Hải sản');
    await tap(tester, save);
    expect(find.text(_conflict), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);

    expenses.readFailure = const OfflineFailure();
    await tap(tester, find.text('Tải lại'));
    expect(find.text(_offline), findsOneWidget);
    expect(find.text('Tải lại'), findsOneWidget);
    expect(textOf(tester, description), 'Hải sản');

    expenses.readFailure = null;
    await tap(tester, find.text('Tải lại'));
    expect(textOf(tester, description), 'Hải sản');
    expect(textOf(tester, amount), '700.000');
    expect(expenses.patches, hasLength(1), reason: 'không tự gửi lại');

    await tap(tester, save);
    final patch = expenses.patches.last;
    expect((patch.version, patch.description?.value, patch.amountVnd), (5, 'Hải sản', null));
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('700.000 đ'), findsWidgets);
  });

  widgetTest('TC-07 · lần gửi trước đã vào máy chủ: tải lại thấy đúng phần đã đổi thì đóng', (tester) async {
    expenses.seedExpenses(_trip, [_e('a', 450000)]);
    await open(tester, 'a');
    expenses.editFailures.add(const OfflineFailure());
    await type(tester, amount, '500000');
    await tap(tester, save);
    expect(find.text(_offline), findsOneWidget);

    expenses.seedExpenses(_trip, [_e('a', 500000, version: 2)]);
    await tap(tester, find.text('Thử lại'));
    expect(find.text(_conflict), findsOneWidget);
    await tap(tester, find.text('Tải lại'));
    expect(find.byType(ExpenseFormScreen), findsNothing);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(expenses.patches, hasLength(2));
  });

  group('BUG-065 · "Tải lại" khi không còn gì để lưu', () {
    Future<void> conflict(WidgetTester tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000)]);
      await open(tester, 'a');
      expenses.seedExpenses(_trip, [_e('a', 700000, version: 5)]);
      await type(tester, amount, '500000');
      await tap(tester, save);
      expect(find.text(_conflict), findsOneWidget);
    }

    widgetTest('đang xoá trắng ô tiền: ở lại màn, ô vẫn trống, không báo đã lưu', (tester) async {
      await conflict(tester);
      await type(tester, amount, '');
      await tap(tester, find.text('Tải lại'));
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      expect(textOf(tester, amount), isEmpty);
      expect(find.text('Đã lưu'), findsNothing);
    });

    widgetTest('đã đặt lại như cũ: theo bản mới, ở lại màn, "Lưu" mờ', (tester) async {
      await conflict(tester);
      await type(tester, amount, '450000');
      await tap(tester, find.text('Tải lại'));
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      expect(textOf(tester, amount), '700.000');
      expect(canSave(tester), isFalse);
      expect(find.text('Đã lưu'), findsNothing);
    });

    widgetTest('chuyến không còn: chỉ có "Đóng", đóng xong tab báo không tìm thấy', (tester) async {
      await conflict(tester);
      expenses.readFailure = const ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'Chuyến không còn.');
      await tap(tester, find.text('Tải lại'));
      expect(find.text('Chuyến không còn.'), findsOneWidget);
      expect(find.text('Tải lại'), findsNothing);
      await tap(tester, find.widgetWithText(TextButton, 'Đóng'));
      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
    });
  });

  group('xoá', () {
    widgetTest('TC-08 · "Huỷ" thì không gửi; đồng ý thì khoản biến mất, tổng theo máy chủ', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000), _e('b', 100000, text: 'Nước')]);
      await open(tester, 'a');
      await tap(tester, remove);
      expect(find.text('Xoá khoản chi này?'), findsOneWidget);
      expect(find.text('Bữa tối, 450.000 đ. Xoá rồi không lấy lại được.'), findsOneWidget);
      await tap(tester, find.text('Huỷ'));
      expect(expenses.deletes, isEmpty);

      await tap(tester, remove);
      await tap(tester, find.text('Xoá'));
      expect(expenses.deletes, ['a']);
      expect(find.text('Đã xoá khoản chi'), findsOneWidget);
      expect(find.text('Hoàn tác'), findsNothing);
      expect(find.byKey(const Key('expense-a')), findsNothing);
      expect(find.text('100.000 đ'), findsNWidgets(3), reason: 'khối tổng, tổng ngày và khoản còn lại');
      expect(expenses.listCalls, 1);
    });

    widgetTest('TC-08 · máy chủ báo không còn: coi như đã xoá và đọc lại tab', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000)]);
      await open(tester, 'a');
      expenses.seedExpenses(_trip, []);
      await tap(tester, remove);
      await tap(tester, find.text('Xoá'));
      expect(find.text('Đã xoá khoản chi'), findsOneWidget);
      expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);
      expect(expenses.listCalls, 2);
    });

    widgetTest('TC-08 · mất mạng thì ở lại màn, "Thử lại" xoá được mà không hỏi lần nữa', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000)]);
      await open(tester, 'a');
      expenses.deleteFailures.add(const OfflineFailure());
      await tap(tester, remove);
      await tap(tester, find.text('Xoá'));
      expect(find.text(_offline), findsOneWidget);
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      await tap(tester, find.text('Thử lại'));
      expect(find.text('Xoá khoản chi này?'), findsNothing);
      expect(expenses.deletes, ['a', 'a']);
      expect(find.text('Chưa có chi tiêu nào'), findsOneWidget, reason: 'TC-09');
    });

    widgetTest('mô tả máy chủ tự điền: hộp hỏi hiện tên nhóm của design', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 90000, category: ExpenseCategory.transport, text: 'Đi lại')]);
      await open(tester, 'a');
      await tap(tester, remove);
      expect(find.text('Di chuyển, 90.000 đ. Xoá rồi không lấy lại được.'), findsOneWidget);
    });
  });

  group('TC-10 · gắn nơi', () {
    widgetTest('thêm từ tab: chọn nơi thì gửi mã hoạt động, ngày và nhóm giữ nguyên', (tester) async {
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Thêm chi tiêu'));
      expect(find.text('Chọn một nơi trong lịch trình'), findsOneWidget);
      await type(tester, amount, '80000');
      await tap(tester, find.widgetWithText(AppChip, 'Ăn uống'));
      await tap(tester, placeRow);
      final tops = [
        for (final t in ['Không gắn nơi nào', 'Chùa Linh Ứng', 'Mì Quảng Cô Bảy', 'Chợ đêm Sơn Trà'])
          tester.getTopLeft(find.text(t)).dy,
      ];
      expect(tops, [...tops]..sort(), reason: 'theo ngày rồi theo giờ');
      expect(find.text('12 thg 12, 09:30'), findsOneWidget);
      await tap(tester, find.text('Chùa Linh Ứng'));
      await tap(tester, find.widgetWithText(AppButton, 'Thêm chi tiêu'));

      final saved = expenses.debugExpenses(_trip).single;
      expect((saved.activityId, saved.category, saved.date), ('linh-ung', ExpenseCategory.food, DateTime(2026, 12, 13)));
      expect(find.text('Chùa Linh Ứng'), findsOneWidget, reason: 'dòng phụ trên tab là tên nơi');
    });

    widgetTest('sửa: "Không gắn nơi nào" thì gửi null', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000, activityId: 'mi-quang')]);
      await open(tester, 'a');
      await tap(tester, placeRow);
      await tap(tester, find.text('Không gắn nơi nào'));
      expect(find.text('Chọn một nơi trong lịch trình'), findsOneWidget);
      await tap(tester, save);
      expect(expenses.patches.single.activityId, (value: null));
      expect(find.text('Mì Quảng Cô Bảy'), findsNothing);
    });
  });

  group('TC-11 · lỗi khi lưu', () {
    widgetTest('nơi vừa bị xoá khỏi lịch: bỏ gắn, báo dưới dòng, lưu lại được', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000)]);
      await open(tester, 'a');
      await tap(tester, placeRow);
      await tap(tester, find.text('Chùa Linh Ứng'));
      await type(tester, amount, '500000');
      expenses.editFailures.add(
        const ApiFailure(code: 'EXPENSE_ACTIVITY_INVALID', messageVi: 'Hoạt động này không còn trong lịch.'),
      );
      await tap(tester, save);
      expect(find.text('Hoạt động này không còn trong lịch.'), findsOneWidget);
      expect(find.text('Chọn một nơi trong lịch trình'), findsOneWidget);
      expect(textOf(tester, amount), '500.000');
      await tap(tester, save);
      expect((expenses.patches.last.amountVnd, expenses.patches.last.activityId), (500000, null));
      expect(find.text('Đã lưu'), findsOneWidget);
    });

    widgetTest('khoản đã bị người khác xoá: đóng màn, báo và đọc lại tab', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000)]);
      await open(tester, 'a');
      expenses.seedExpenses(_trip, []);
      await type(tester, amount, '500000');
      await tap(tester, save);
      expect(find.byType(ExpenseFormScreen), findsNothing);
      expect(find.text('Không tìm thấy khoản chi này.'), findsOneWidget);
      expect(find.text('Chưa có chi tiêu nào'), findsOneWidget);
    });

    widgetTest('Người xem: dải lỗi chỉ có "Đóng"', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000)]);
      await open(tester, 'a');
      expenses.editFailures.add(
        const ApiFailure(code: 'TRIP_NOT_EDITOR', messageVi: 'Bạn chỉ xem được chuyến này, chưa sửa được.'),
      );
      await type(tester, amount, '500000');
      await tap(tester, save);
      expect(find.text('Bạn chỉ xem được chuyến này, chưa sửa được.'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      await tap(tester, find.widgetWithText(TextButton, 'Đóng'));
      expect(find.byType(ExpenseFormScreen), findsNothing);
    });
  });

  group('TC-13 · ngày ngoài lịch', () {
    widgetTest('chọn lại "Trước chuyến đi" thì giữ ngày gốc', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000, date: DateTime(2026, 12, 1))]);
      await open(tester, 'a');
      expect(find.text('Trước chuyến đi'), findsOneWidget);
      await tap(tester, find.byKey(const Key('expense-date-row')));
      await tap(tester, find.text('Trước chuyến đi').last);
      expect(canSave(tester), isFalse);
    });

    widgetTest('ngày sau khi về: có dòng riêng để chọn lại, không bị đổi ngầm', (tester) async {
      expenses.seedExpenses(_trip, [_e('a', 450000, date: DateTime(2026, 12, 16))]);
      await open(tester, 'a');
      expect(find.text('16 thg 12'), findsOneWidget);
      await tap(tester, find.byKey(const Key('expense-date-row')));
      await tap(tester, find.text('13 thg 12, hôm nay'));
      expect(canSave(tester), isTrue);
      await tap(tester, find.byKey(const Key('expense-date-row')));
      await tap(tester, find.text('16 thg 12'));
      await type(tester, amount, '500000');
      await tap(tester, save);
      expect((expenses.patches.single.date, expenses.patches.single.amountVnd), (null, 500000));
    });
  });

  widgetTest('TC-12 · chữ 130%, màn 360dp: màn sửa và tấm "Ở đâu" không tràn', (tester) async {
    _places.add(
      ExpensePlace(
        activityId: 'dai',
        name: 'Khu du lịch sinh thái suối khoáng nóng Núi Thần Tài và công viên nước',
        date: DateTime(2026, 12, 14),
        startTime: 480,
      ),
    );
    addTearDown(_places.removeLast);
    expenses.seedExpenses(_trip, [_e('a', 9999999999, activityId: 'dai')]);
    await open(tester, 'a', textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(remove, findsOneWidget);
    await tap(tester, placeRow);
    expect(tester.takeException(), isNull);
  }, size: const Size(1080, 2400));

  widgetTest('đóng khi đã đổi thì hỏi, chưa đổi thì đóng luôn', (tester) async {
    expenses.seedExpenses(_trip, [_e('a', 450000)]);
    await open(tester, 'a');
    await tap(tester, find.byTooltip('Đóng'));
    expect(find.byType(ExpenseFormScreen), findsNothing);

    await tap(tester, find.byKey(const Key('expense-a')));
    await type(tester, amount, '1000');
    await tap(tester, find.byTooltip('Đóng'));
    expect(find.text('Bỏ thay đổi vừa nhập?'), findsOneWidget);
    await tap(tester, find.text('Bỏ'));
    expect(find.byType(ExpenseFormScreen), findsNothing);
    expect(expenses.patches, isEmpty);
  });
}
