// TASK-029 · TC-02, TC-03 (repository lịch trình giả: dự phòng, ghi chú, ngân sách)
// và TC-07 → TC-13, TC-15 (RD-57c, 57f, 57h trên màn).

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_itinerary_source.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import '../../support/fake_trip_expense_repository.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/data/fake_itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/activity_detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/activity_extras_sheets.dart';

const _trip = fixtureItineraryTripId;
const _cham = '01900000-0000-7000-8000-0000000a1002';
const _destDaNang = '01900000-0000-7000-8000-000000000002';
const _linhUng = '01900000-0000-7000-8000-0000000e0207';
const _chuaCau = '01900000-0000-7000-8000-0000000e0101';
const _sonTra = '01900000-0000-7000-8000-0000000a1001';
const _baDuong = '01900000-0000-7000-8000-0000000a1004';
const _banhXeo = '01900000-0000-7000-8000-0000000e0102';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _error = 'Đã có lỗi xảy ra. Vui lòng thử lại.';

T _ok<T>(Result<T> result) => switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw TestFailure('Mong Ok, nhận $failure'),
    };

Failure _err<T>(Result<T> result) => switch (result) {
      Ok() => throw TestFailure('Mong Err, nhận Ok'),
      Err(:final failure) => failure,
    };

ItineraryActivity _find(Itinerary it, String id) => it.find(id)!.activity;

/// Mã fieldError nằm trong `ITINERARY_VALIDATION_FAILED` (itinerary.md §2.4).
String _fieldCode(Failure failure) => (failure as ApiFailure).fieldErrors.single.code;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeItineraryRepository repo;

  setUp(() => repo = FakeItineraryRepository(loader: FixtureLoader(rootBundle, Duration.zero)));

  group('repository lịch trình giả', () {
    test('searchPlaces lọc theo loại và điểm đến, xếp điểm đánh giá giảm dần, chuyến cục bộ rỗng', () async {
      final rows = _ok(await repo.searchPlaces(_trip, kind: ActivityKind.attraction, destinationId: _destDaNang));
      expect(rows.map((r) => r.place.name).take(2), ['Chùa Linh Ứng', 'Cầu Rồng']);
      expect(rows.every((r) => r.kind == ActivityKind.attraction && r.place.destinationId == _destDaNang), isTrue);
      expect(rows.map((r) => r.place.id), isNot(contains(_chuaCau)));
      expect(rows.last.place.rating, isNull);
      expect(_ok(await repo.searchPlaces('local-1', kind: ActivityKind.attraction)), isEmpty);
    });

    test('TC-02 · gắn dự phòng → đổi sang → hoàn tác', () async {
      final start = _find(_ok(await repo.load(_trip)), _cham);
      final set = _ok(await repo.updateActivity(
        _trip,
        _cham,
        ActivityPatch(version: start.version, backupPlaceId: (value: _linhUng)),
      ));
      final withBackup = _find(set.itinerary, _cham);
      expect(withBackup.backup?.name, 'Chùa Linh Ứng');
      expect(withBackup.version, start.version + 1);

      final swap = _ok(await repo.swapBackup(_trip, _cham, withBackup.version));
      final swapped = _find(swap.itinerary, _cham);
      expect(swapped.place.name, 'Chùa Linh Ứng');
      expect(swapped.backup?.name, 'Bảo tàng Điêu khắc Chăm');
      expect(swapped.startTime, start.startTime);
      expect(swapped.durationMinutes, start.durationMinutes);
      expect(swapped.version, withBackup.version + 1);
      expect(swap.undoToken, isNotNull);
      // Chùa Linh Ứng chưa có giờ mở cửa: cảnh báo tính lại như TASK-028.
      expect(swapped.warnings.map((w) => w.type), contains(WarningType.openingHoursUnknown));

      final undone = _find(_ok(await repo.undo(_trip, swap.undoToken!)).itinerary, _cham);
      expect(undone.place.name, 'Bảo tàng Điêu khắc Chăm');
      expect(undone.backup?.name, 'Chùa Linh Ứng');
    });

    test('ghi chú, ngân sách lưu và xoá bằng null', () async {
      final start = _find(_ok(await repo.load(_trip)), _cham);
      final saved = _find(
        _ok(await repo.updateActivity(
          _trip,
          _cham,
          ActivityPatch(version: start.version, note: (value: 'Mang áo khoác'), budgetVnd: (value: 150000)),
        )).itinerary,
        _cham,
      );
      expect(saved.note, 'Mang áo khoác');
      expect(saved.budgetVnd, 150000);
      expect(saved.startTime, start.startTime);

      final cleared = _find(
        _ok(await repo.updateActivity(
          _trip,
          _cham,
          ActivityPatch(version: saved.version, note: (value: null), budgetVnd: (value: null)),
        )).itinerary,
        _cham,
      );
      expect(cleared.note, isNull);
      expect(cleared.budgetVnd, isNull);
    });

    test('TC-03 · lỗi theo contract: chưa có dự phòng, khác điểm đến, ghi chú 501 ký tự, ngân sách 0', () async {
      final a = _find(_ok(await repo.load(_trip)), _cham);
      expect((_err(await repo.swapBackup(_trip, _cham, a.version)) as ApiFailure).code, 'ITINERARY_NO_BACKUP');
      expect(
        _fieldCode(_err(await repo.updateActivity(_trip, _cham, ActivityPatch(version: a.version, backupPlaceId: (value: _chuaCau))))),
        'ITINERARY_BACKUP_NOT_ALLOWED',
      );
      expect(
        _fieldCode(_err(await repo.updateActivity(_trip, _cham, ActivityPatch(version: a.version, note: (value: 'x' * 501))))),
        'ITINERARY_NOTE_TOO_LONG',
      );
      expect(
        _fieldCode(_err(await repo.updateActivity(_trip, _cham, ActivityPatch(version: a.version, budgetVnd: (value: 0))))),
        'ITINERARY_BUDGET_NOT_POSITIVE',
      );
      // Lỗi không đổi gì: version giữ nguyên.
      expect(_find(_ok(await repo.load(_trip)), _cham).version, a.version);
    });
  });

  group('RD-57c, 57f, 57h trên màn', () {
    var itineraryScenario = MockScenario.normal;
    var expenseScenario = MockScenario.normal;
    late _SpyExpenses expenses;

    FakeItineraryRepository fixtureRepo() => FakeItineraryRepository(
          loader: FixtureLoader(rootBundle, Duration.zero),
          scenario: () => itineraryScenario,
        );

    Widget host(Widget home,
        {required FakeItineraryRepository repo, AppState? state, double textScale = 1, bool withExpenses = true}) {
      final appState = state ?? AppState();
      return ProviderScope(
        retry: (_, _) => null,
        overrides: [
          itineraryRepositoryProvider.overrideWithValue(repo),
          if (withExpenses) tripExpenseRepositoryProvider.overrideWithValue(expenses),
          localItinerarySourceProvider.overrideWithValue(AppItinerarySource.of(appState)),
        ],
        child: AppScope(
          state: appState,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: home,
          ),
        ),
      );
    }

    void widgetTest(String description, Future<void> Function(WidgetTester) body,
        {Size size = const Size(1200, 4800)}) {
      testWidgets(description, (tester) async {
        itineraryScenario = MockScenario.normal;
        expenseScenario = MockScenario.normal;
        expenses = _SpyExpenses(loader: FixtureLoader(rootBundle, Duration.zero), scenario: () => expenseScenario);
        rootBundle.clear();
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

    Finder button(String label) => find.widgetWithText(AppButton, label);
    Finder appBarTitle(String name) => find.descendant(of: find.byType(AppBar), matching: find.text(name));

    Future<void> open(WidgetTester tester, FakeItineraryRepository repo, String activityId,
        {AppState? state, String tripId = _trip, double textScale = 1, bool withExpenses = true}) async {
      await tester.pumpWidget(host(ActivityDetailScreen(tripId: tripId, activityId: activityId),
          repo: repo, state: state, textScale: textScale, withExpenses: withExpenses));
      await tester.pumpAndSettle();
    }

    widgetTest('TC-07 · hoạt động có ghi chú, ngân sách, dự phòng, một khoản chi', (tester) async {
      final r = fixtureRepo();
      final start = _find(_ok((await tester.runAsync(() => r.load(_trip)))!), _baDuong);
      await tester.runAsync(() => r.updateActivity(
            _trip,
            _baDuong,
            ActivityPatch(
              version: start.version,
              note: (value: 'Gọi trước 30 phút'),
              budgetVnd: (value: 200000),
              backupPlaceId: (value: _banhXeo),
            ),
          ));
      await open(tester, r, _baDuong);

      expect(find.text(L10n.activityBackup), findsOneWidget);
      expect(find.text('Bánh xèo Bà Dưỡng'), findsOneWidget);
      expect(button(L10n.activityBackupSwap), findsOneWidget);
      expect(find.byTooltip(L10n.activityBackupRemove('Bánh xèo Bà Dưỡng')), findsOneWidget);
      expect(find.text(L10n.activityBackupAdd), findsNothing);
      expect(find.text('Dự kiến 200.000 đ'), findsOneWidget);
      expect(find.text('Đã chi 450.000 đ'), findsOneWidget);
      expect(button(L10n.activityBudgetEdit), findsOneWidget);
      expect(find.text('Gọi trước 30 phút'), findsOneWidget);
      expect(find.text('Bữa tối Quán Bà Dưỡng'), findsOneWidget);
      expect(find.text('450.000 đ'), findsOneWidget);
    });

    widgetTest('TC-08 · thêm dự phòng → Đổi sang → Hoàn tác', (tester) async {
      await open(tester, fixtureRepo(), _cham);
      await tap(tester, find.text(L10n.activityBackupAdd));
      expect(find.text(L10n.activityBackupHint), findsOneWidget);
      final rows = find.descendant(of: find.byType(BottomSheet), matching: find.byType(ListTile));
      expect(rows, findsNWidgets(4));
      expect(find.text('Bán đảo Sơn Trà'), findsNothing, reason: 'nơi đã có trong lịch bị bỏ');
      expect(find.text(L10n.activityRatingPoints('4.8')), findsOneWidget);

      await tap(tester, find.text('Chùa Linh Ứng'));
      expect(find.text(L10n.activityBackup), findsOneWidget);
      expect(find.text('Chùa Linh Ứng'), findsOneWidget);

      await tap(tester, button(L10n.activityBackupSwap));
      expect(find.text(L10n.activityBackupSwapped('Chùa Linh Ứng')), findsOneWidget);
      expect(appBarTitle('Chùa Linh Ứng'), findsOneWidget);
      expect(find.text('Bảo tàng Điêu khắc Chăm'), findsWidgets, reason: 'nơi cũ lui về dự phòng');

      await tap(tester, find.text(L10n.undo));
      expect(appBarTitle('Bảo tàng Điêu khắc Chăm'), findsOneWidget);
    });

    widgetTest('TC-08 · chuyến cục bộ chạm "Thêm dự phòng"', (tester) async {
      final (state, _) = _localTrip();
      final repo = FakeItineraryRepository(local: AppItinerarySource.of(state), scenario: () => itineraryScenario);
      await open(tester, repo, '2', state: state, tripId: '5');
      await tap(tester, find.text(L10n.activityBackupAdd));
      expect(find.text(L10n.activityBackupNone), findsOneWidget);
    });

    widgetTest('TC-09 · nơi chưa có giá: đặt ngân sách 150.000', (tester) async {
      await open(tester, fixtureRepo(), _sonTra);
      expect(find.text(L10n.activityPlannedUnknown), findsOneWidget);
      expect(find.textContaining('Dự kiến 0'), findsNothing);

      await tap(tester, button(L10n.activityBudgetSet));
      expect(find.text(L10n.activityBudgetTitle), findsOneWidget);
      expect(tester.widget<AppButton>(button(L10n.activityBudgetSave)).onPressed, isNull);

      await tester.enterText(find.byKey(const Key('activity-budget-field')), '150000');
      await tester.pump();
      expect(find.text('150.000'), findsOneWidget);
      expect(tester.widget<AppButton>(button(L10n.activityBudgetSave)).onPressed, isNotNull);

      await tap(tester, button(L10n.activityBudgetSave));
      expect(find.text('Dự kiến 150.000 đ'), findsOneWidget);
      expect(find.text(L10n.activityBudgetSaved), findsOneWidget);
      expect(button(L10n.activityBudgetEdit), findsOneWidget);
    });

    widgetTest('TC-10 · lưu ghi chú, xoá, Hoàn tác', (tester) async {
      await open(tester, fixtureRepo(), _cham);
      expect(find.text(L10n.activityNoteEmpty), findsOneWidget);

      await tap(tester, button(L10n.activityNote));
      expect(tester.widget<AppButton>(button(L10n.activityNoteSave)).onPressed, isNull);
      await tester.enterText(find.byKey(const Key('activity-note-field')), 'Mang áo khoác');
      await tester.pump();
      await tap(tester, button(L10n.activityNoteSave));
      expect(find.text(L10n.activityNoteSaved), findsOneWidget);
      expect(find.text('Mang áo khoác'), findsOneWidget);

      await tap(tester, find.byTooltip(L10n.delete));
      expect(find.text(L10n.activityNoteEmpty), findsOneWidget);
      expect(find.text(L10n.activityDeleted), findsOneWidget);

      await tap(tester, find.text(L10n.undo));
      expect(find.text('Mang áo khoác'), findsOneWidget);
    });

    widgetTest('TC-11 · thêm chi tiêu từ quán ăn: chọn sẵn Ăn uống, thiếu tiền, lưu 120.000', (tester) async {
      await open(tester, fixtureRepo(), _baDuong);
      expect(find.text('Đã chi 450.000 đ'), findsOneWidget);

      await tap(tester, button(L10n.activityExpense));
      final food = find.widgetWithText(AppChip, L10n.expenseFood);
      expect(tester.widget<AppChip>(food).selected, isTrue);
      expect(find.text(L10n.expenseMissing([L10n.expenseMissingAmount])), findsOneWidget);
      expect(find.text('10 thg 1'), findsOneWidget);

      await tap(tester, button(L10n.expenseAdd));
      expect(find.text(L10n.expenseAmountRequired), findsOneWidget);
      expect(expenses.keys, isEmpty);

      await tester.enterText(find.byKey(const Key('expense-amount-field')), '120000');
      await tester.pump();
      expect(find.text('120.000'), findsOneWidget);
      expect(find.textContaining('Còn thiếu'), findsNothing);
      await tap(tester, button(L10n.expenseAdd));

      expect(find.byType(ActivityDetailScreen), findsOneWidget);
      expect(find.text(L10n.expenseSaved), findsOneWidget);
      expect(find.text('120.000 đ'), findsOneWidget);
      expect(find.text(L10n.expenseFood), findsOneWidget, reason: 'không mô tả thì lấy tên nhóm');
      expect(find.text('Đã chi 570.000 đ'), findsOneWidget);
    });

    widgetTest('TASK-226 TC-13 · khoản chi không mô tả hiện tên nhóm của design, không hiện chữ máy chủ tự điền',
        (tester) async {
      await open(tester, fixtureRepo(), _baDuong);
      await tap(tester, button(L10n.activityExpense));
      expect(find.text(L10n.expenseWhere), findsOneWidget);
      expect(find.byKey(const Key('expense-date-row')), findsNothing, reason: 'ngày theo hoạt động, không đổi được');
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '80000');
      await tester.pump();
      await tap(tester, find.widgetWithText(AppChip, L10n.expenseTransport));
      await tap(tester, button(L10n.expenseAdd));

      final saved = expenses.debugExpenses(_trip).last;
      expect((saved.description, saved.activityId, saved.date), ('Đi lại', _baDuong, DateTime(2027, 1, 10)));
      expect(find.text(L10n.expenseTransport), findsOneWidget);
      expect(find.text('Đi lại'), findsNothing);
    });

    widgetTest('TC-12 · lưu chi tiêu khi mất mạng rồi Thử lại cùng key; đóng khi đã nhập', (tester) async {
      await open(tester, fixtureRepo(), _baDuong);
      await tap(tester, button(L10n.activityExpense));
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '50000');
      await tester.pump();

      expenseScenario = MockScenario.offline;
      await tap(tester, button(L10n.expenseAdd));
      expect(find.text(_offline), findsOneWidget);
      expect(find.text('50.000'), findsOneWidget);
      expect(expenses.debugExpenses(_trip), hasLength(1));

      expenseScenario = MockScenario.normal;
      await tap(tester, find.widgetWithText(TextButton, L10n.retry));
      expect(expenses.keys, hasLength(2));
      expect(expenses.keys.toSet(), hasLength(1), reason: 'Thử lại giữ Idempotency-Key');
      expect(expenses.debugExpenses(_trip), hasLength(2));
      expect(find.text('50.000 đ'), findsOneWidget);

      await tap(tester, button(L10n.activityExpense));
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '1000');
      await tester.pump();
      await tap(tester, find.byTooltip(L10n.close));
      expect(find.text(L10n.expenseDiscardTitle), findsOneWidget);
      await tap(tester, find.text(L10n.expenseStay));
      expect(find.text('1.000'), findsOneWidget);
      await tap(tester, find.byTooltip(L10n.close));
      await tap(tester, find.text(L10n.expenseDiscard));
      expect(find.byType(ActivityDetailScreen), findsOneWidget);
      expect(expenses.debugExpenses(_trip), hasLength(2));
    });

    widgetTest('TC-12 · chạm ngưỡng ngân sách: snackbar theo budgetAlert', (tester) async {
      expenses.seedExpenses(_trip, [
        TripExpense(
          id: 'seed',
          activityId: null,
          amountVnd: 3900000,
          category: ExpenseCategory.other,
          description: 'Đã chi trước',
          date: DateTime(2027, 1, 9),
          version: 1,
        ),
      ]);
      await open(tester, fixtureRepo(), _baDuong);
      await tap(tester, button(L10n.activityExpense));
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '150000');
      await tester.pump();
      await tap(tester, button(L10n.expenseAdd));
      expect(find.text(L10n.expenseSavedUsed(81)), findsOneWidget);

      await tap(tester, button(L10n.activityExpense));
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '1000000');
      await tester.pump();
      await tap(tester, button(L10n.expenseAdd));
      expect(find.text('Đã lưu. Vượt ngân sách 50.000 đ'), findsOneWidget);
    });

    widgetTest('chưa có backend chi tiêu: không nút Chi tiêu, không đọc khoản chi, ghi "Đã chi chưa xác định"',
        (tester) async {
      await open(tester, fixtureRepo(), _baDuong, withExpenses: false);
      expect(tester.takeException(), isNull);
      expect(button(L10n.activityExpense), findsNothing);
      expect(find.byKey(const Key('activity-expenses-loading')), findsNothing);
      expect(find.text(L10n.activityExpenseEmpty), findsNothing);
      expect(find.textContaining('Đã chi 0'), findsNothing);
      expect(find.text(L10n.activitySpentUnknown), findsNWidgets(2));
    });

    widgetTest('TC-13 · mục Chi tiêu đang tải rồi rỗng', (tester) async {
      final gate = Completer<void>();
      expenses.gate = gate;
      await open(tester, fixtureRepo(), _cham);
      expect(find.byKey(const Key('activity-expenses-loading')), findsOneWidget);
      expect(find.text(L10n.activitySpentUnknown), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(L10n.activityExpenseEmpty), findsOneWidget);
      expect(find.text('Đã chi 0 đ'), findsOneWidget);
    });

    widgetTest('TC-13 · mục Chi tiêu lỗi rồi mất mạng, Thử lại; Cố định vẫn bấm được', (tester) async {
      expenseScenario = MockScenario.error;
      await open(tester, fixtureRepo(), _cham);
      expect(find.text(_error), findsOneWidget);
      expect(find.text(L10n.activitySpentUnknown), findsOneWidget);

      await tap(tester, find.byType(Switch));
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

      expenseScenario = MockScenario.offline;
      await tap(tester, find.widgetWithText(TextButton, L10n.retry));
      expect(find.text(_offline), findsOneWidget);

      expenseScenario = MockScenario.normal;
      await tap(tester, find.widgetWithText(TextButton, L10n.retry));
      expect(find.text(L10n.activityExpenseEmpty), findsOneWidget);
    });

    widgetTest('bỏ dự phòng: "Đã xoá" rồi Hoàn tác; khoản chi có dòng ngày', (tester) async {
      final r = fixtureRepo();
      final start = _find(_ok((await tester.runAsync(() => r.load(_trip)))!), _baDuong);
      await tester.runAsync(() => r.updateActivity(
            _trip,
            _baDuong,
            ActivityPatch(version: start.version, backupPlaceId: (value: _banhXeo)),
          ));
      await open(tester, r, _baDuong);
      expect(find.text('10 thg 1'), findsNWidgets(2), reason: 'chip ngày và dòng ngày của khoản chi');

      await tap(tester, find.byTooltip(L10n.activityBackupRemove('Bánh xèo Bà Dưỡng')));
      expect(find.text(L10n.activityDeleted), findsOneWidget);
      expect(find.text(L10n.activityBackupAdd), findsOneWidget);

      await tap(tester, find.text(L10n.undo));
      expect(find.text('Bánh xèo Bà Dưỡng'), findsOneWidget);
    });

    widgetTest('lưu ghi chú khi mất mạng: trả về như cũ, snackbar có Thử lại', (tester) async {
      await open(tester, fixtureRepo(), _cham);
      await tap(tester, button(L10n.activityNote));
      await tester.enterText(find.byKey(const Key('activity-note-field')), 'Mang áo khoác');
      await tester.pump();
      itineraryScenario = MockScenario.offline;
      await tap(tester, button(L10n.activityNoteSave));
      expect(find.text(L10n.activityNoteEmpty), findsOneWidget);
      expect(find.text(_offline), findsOneWidget);

      itineraryScenario = MockScenario.normal;
      await tap(tester, find.widgetWithText(SnackBarAction, L10n.retry));
      expect(find.text('Mang áo khoác'), findsOneWidget);
    });

    widgetTest('nơi dự phòng bị máy chủ từ chối: báo đúng câu của trường', (tester) async {
      await open(tester, _OddSearchRepo(scenario: () => itineraryScenario), _cham);
      await tap(tester, find.text(L10n.activityBackupAdd));
      await tap(tester, find.text('Bánh xèo Bà Dưỡng'));
      expect(find.text('Nơi dự phòng không hợp lệ.'), findsOneWidget);
      expect(find.text(L10n.activityBackupAdd), findsOneWidget);
    });

    widgetTest('ô số tiền không nhận quá 10.000.000.000', (tester) async {
      await open(tester, fixtureRepo(), _baDuong);
      await tap(tester, button(L10n.activityExpense));
      final field = find.byKey(const Key('expense-amount-field'));
      await tester.enterText(field, '10000000000');
      await tester.pump();
      expect(find.text('10.000.000.000'), findsOneWidget);
      await tester.enterText(field, '10000000001');
      await tester.pump();
      expect(find.text('10.000.000.000'), findsOneWidget);
    });

    widgetTest('mục Chi tiêu lỗi rồi Thử lại: hiện khung xương trong lúc tải lại', (tester) async {
      expenseScenario = MockScenario.error;
      await open(tester, fixtureRepo(), _cham);
      final gate = Completer<void>();
      expenses.gate = gate;
      expenseScenario = MockScenario.normal;
      await tester.tap(find.widgetWithText(TextButton, L10n.retry));
      await tester.pump();
      expect(find.byKey(const Key('activity-expenses-loading')), findsOneWidget);
      expect(find.text(_error), findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(L10n.activityExpenseEmpty), findsOneWidget);
    });

    widgetTest('TC-15 · chữ 130%, màn 360dp: RD-57c và Thêm chi tiêu không tràn, lưới nhóm xuống hàng',
        (tester) async {
      final r = fixtureRepo();
      final start = _find(_ok((await tester.runAsync(() => r.load(_trip)))!), _baDuong);
      await tester.runAsync(() => r.updateActivity(
            _trip,
            _baDuong,
            ActivityPatch(version: start.version, note: (value: 'Gọi trước'), backupPlaceId: (value: _banhXeo)),
          ));
      await open(tester, r, _baDuong, textScale: 1.3);
      expect(tester.takeException(), isNull);

      await tap(tester, button(L10n.activityExpense));
      expect(tester.takeException(), isNull);
      final first = tester.getTopLeft(find.widgetWithText(AppChip, L10n.expenseFood));
      final last = tester.getTopLeft(find.widgetWithText(AppChip, L10n.expenseOther));
      expect(last.dy, greaterThan(first.dy));
    }, size: const Size(1080, 2400));

    // BUG-021 · các đường lỗi sau review PR 50.

    test('BUG-021 AC-1 · presentation của itinerary không import tầng data của chi tiêu', () {
      final files = Directory('lib/features/itinerary/presentation')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();
      expect(files, isNotEmpty);
      for (final file in files) {
        expect(file.readAsStringSync(), isNot(contains('trip_expense/data/')), reason: file.path);
      }
    });

    widgetTest('BUG-021 AC-3 · chi đúng bằng ngân sách: "Đã dùng 100% ngân sách", không "Vượt 0 đ"', (tester) async {
      expenses.seedExpenses(_trip, [
        TripExpense(
          id: 'seed',
          activityId: null,
          amountVnd: 4000000,
          category: ExpenseCategory.other,
          description: 'Đã chi trước',
          date: DateTime(2027, 1, 9),
          version: 1,
        ),
      ]);
      await open(tester, fixtureRepo(), _baDuong);
      await tap(tester, button(L10n.activityExpense));
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '1000000');
      await tester.pump();
      await tap(tester, button(L10n.expenseAdd));
      expect(find.text(L10n.expenseSavedUsed(100)), findsOneWidget);
      expect(find.textContaining('Vượt ngân sách'), findsNothing);
    });

    widgetTest('BUG-021 AC-2 · lỗi theo trường của máy chủ hiện dưới đúng ô; field lạ thì banner', (tester) async {
      await open(tester, fixtureRepo(), _baDuong);
      await tap(tester, button(L10n.activityExpense));
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '50000');
      await tester.pump();

      Future<void> rejectWith(String field, String message) async {
        expenses.nextAddFailure = ApiFailure(
          code: 'EXPENSE_VALIDATION_FAILED',
          messageVi: 'Khoản chi chưa hợp lệ.',
          fieldErrors: [FieldError(field: field, code: 'EXPENSE_VALIDATION_FAILED', messageVi: message)],
        );
        await tap(tester, button(L10n.expenseAdd));
      }

      await rejectWith('amountVnd', 'Số tiền vượt giới hạn.');
      expect(find.text('Số tiền vượt giới hạn.'), findsOneWidget);
      await rejectWith('description', 'Mô tả quá dài.');
      expect(find.text('Mô tả quá dài.'), findsOneWidget);
      await rejectWith('category', 'Nhóm chi phí không hợp lệ.');
      expect(find.text('Nhóm chi phí không hợp lệ.'), findsOneWidget);
      await rejectWith('date', 'Ngày chi nằm ngoài chuyến đi.');
      expect(find.text('Ngày chi nằm ngoài chuyến đi.'), findsOneWidget);
      // Lỗi của date nằm giữa dòng "Ngày chi" và dòng "Ở đâu".
      final dateRow = tester.getBottomLeft(find.text(L10n.expenseDate));
      final dateError = tester.getTopLeft(find.text('Ngày chi nằm ngoài chuyến đi.'));
      expect(dateError.dy, greaterThanOrEqualTo(dateRow.dy));
      expect(dateError.dy, lessThan(tester.getTopLeft(find.text(L10n.expenseWhere)).dy));

      await rejectWith('split', 'Cách chia chưa hợp lệ.');
      expect(find.text('Cách chia chưa hợp lệ.'), findsOneWidget);
      expect(find.widgetWithText(TextButton, L10n.retry), findsOneWidget);
      expect(find.byType(AddExpenseScreen), findsOneWidget);
    });

    widgetTest('BUG-021 AC-2 · lỗi lẫn lộn: trường có ô hiện dưới ô, phần còn lại lên banner', (tester) async {
      await open(tester, fixtureRepo(), _baDuong);
      await tap(tester, button(L10n.activityExpense));
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '50000');
      await tester.pump();
      expenses.nextAddFailure = const ApiFailure(
        code: 'EXPENSE_VALIDATION_FAILED',
        messageVi: 'Khoản chi chưa hợp lệ.',
        fieldErrors: [
          FieldError(field: 'amountVnd', code: 'EXPENSE_VALIDATION_FAILED', messageVi: 'Số tiền vượt giới hạn.'),
          FieldError(field: 'split', code: 'EXPENSE_VALIDATION_FAILED', messageVi: 'Cách chia chưa hợp lệ.'),
        ],
      );
      await tap(tester, button(L10n.expenseAdd));
      final amountError = find.descendant(of: find.byType(AppField), matching: find.text('Số tiền vượt giới hạn.'));
      expect(amountError, findsOneWidget);
      final banner = find.descendant(of: find.byType(AppBanner), matching: find.text('Cách chia chưa hợp lệ.'));
      expect(banner, findsOneWidget);
    });

    widgetTest('BUG-021 AC-4 · Thêm chi tiêu: lỗi theo trường có messageVi rỗng hiện câu ngoài dưới ô',
        (tester) async {
      await open(tester, fixtureRepo(), _baDuong);
      await tap(tester, button(L10n.activityExpense));
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '50000');
      await tester.pump();
      expenses.nextAddFailure = const ApiFailure(
        code: 'EXPENSE_VALIDATION_FAILED',
        messageVi: 'Khoản chi chưa hợp lệ.',
        fieldErrors: [FieldError(field: 'amountVnd', code: 'EXPENSE_VALIDATION_FAILED', messageVi: '  ')],
      );
      await tap(tester, button(L10n.expenseAdd));
      final under = find.descendant(of: find.byType(AppField), matching: find.text('Khoản chi chưa hợp lệ.'));
      expect(under, findsOneWidget);
    });

    widgetTest('BUG-021 AC-5 · tấm "Thêm dự phòng" lỗi máy chủ rồi Thử lại', (tester) async {
      await open(tester, fixtureRepo(), _cham);
      itineraryScenario = MockScenario.error;
      await tap(tester, find.text(L10n.activityBackupAdd));
      final sheet = find.byType(BottomSheet);
      expect(find.descendant(of: sheet, matching: find.byType(AppBanner)), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text(_offline)), findsNothing);

      itineraryScenario = MockScenario.normal;
      await tap(tester, find.widgetWithText(TextButton, L10n.retry));
      expect(find.descendant(of: sheet, matching: find.byType(ListTile)), findsNWidgets(4));
    });

    widgetTest('BUG-021 AC-4 · lỗi theo trường có messageVi rỗng: hiện câu ngoài, không snackbar trống',
        (tester) async {
      await open(tester, _RejectNoteRepo(scenario: () => itineraryScenario), _cham);
      await tap(tester, button(L10n.activityNote));
      await tester.enterText(find.byKey(const Key('activity-note-field')), 'Mang áo khoác');
      await tester.pump();
      await tap(tester, button(L10n.activityNoteSave));
      expect(find.text('Chỉnh sửa chưa hợp lệ.'), findsOneWidget);
    });

    widgetTest('BUG-021 AC-5 · ITINERARY_NO_BACKUP: snackbar, đọc lại lịch, ẩn "Đổi sang"', (tester) async {
      final r = _NoBackupRepo(scenario: () => itineraryScenario);
      final start = _find(_ok((await tester.runAsync(() => r.load(_trip)))!), _baDuong);
      await tester.runAsync(() => r.updateActivity(
            _trip,
            _baDuong,
            ActivityPatch(version: start.version, backupPlaceId: (value: _banhXeo)),
          ));
      await open(tester, r, _baDuong);
      await tap(tester, button(L10n.activityBackupSwap));
      expect(find.text('Hoạt động này chưa có nơi dự phòng.'), findsOneWidget);
      expect(button(L10n.activityBackupSwap), findsNothing);
      expect(find.text(L10n.activityBackupAdd), findsOneWidget);
    });

    widgetTest('BUG-021 AC-5 · EXPENSE_ACTIVITY_INVALID: banner "Đóng", đóng màn, không gửi lại', (tester) async {
      await open(tester, fixtureRepo(), _baDuong);
      await tap(tester, button(L10n.activityExpense));
      await tester.enterText(find.byKey(const Key('expense-amount-field')), '50000');
      await tester.pump();
      expenses.nextAddFailure =
          const ApiFailure(code: 'EXPENSE_ACTIVITY_INVALID', messageVi: 'Hoạt động này không còn trong lịch.');
      await tap(tester, button(L10n.expenseAdd));
      expect(find.text('Hoạt động này không còn trong lịch.'), findsOneWidget);
      expect(find.widgetWithText(TextButton, L10n.retry), findsNothing);

      await tap(tester, find.widgetWithText(TextButton, L10n.close));
      expect(find.byType(AddExpenseScreen), findsNothing);
      expect(find.byType(ActivityDetailScreen), findsOneWidget);
      expect(expenses.keys, hasLength(1));
    });

    widgetTest('BUG-021 AC-5 · tấm "Thêm dự phòng" mất mạng rồi Thử lại', (tester) async {
      await open(tester, fixtureRepo(), _cham);
      itineraryScenario = MockScenario.offline;
      await tap(tester, find.text(L10n.activityBackupAdd));
      expect(find.text(_offline), findsOneWidget);

      itineraryScenario = MockScenario.normal;
      await tap(tester, find.widgetWithText(TextButton, L10n.retry));
      final rows = find.descendant(of: find.byType(BottomSheet), matching: find.byType(ListTile));
      expect(rows, findsNWidgets(4));
    });

    widgetTest('BUG-021 AC-5 · đổi dự phòng khi mất mạng: Thử lại rồi đổi được', (tester) async {
      final r = fixtureRepo();
      final start = _find(_ok((await tester.runAsync(() => r.load(_trip)))!), _baDuong);
      await tester.runAsync(() => r.updateActivity(
            _trip,
            _baDuong,
            ActivityPatch(version: start.version, backupPlaceId: (value: _banhXeo)),
          ));
      await open(tester, r, _baDuong);
      itineraryScenario = MockScenario.offline;
      await tap(tester, button(L10n.activityBackupSwap));
      expect(find.text(_offline), findsOneWidget);

      itineraryScenario = MockScenario.normal;
      await tap(tester, find.widgetWithText(SnackBarAction, L10n.retry));
      expect(find.text(L10n.activityBackupSwapped('Bánh xèo Bà Dưỡng')), findsOneWidget);
      expect(appBarTitle('Bánh xèo Bà Dưỡng'), findsOneWidget);
    });
  });
}

/// Lịch mẫu, nhưng lưu hoạt động luôn bị từ chối với lỗi theo trường có `messageVi` rỗng.
class _RejectNoteRepo extends FakeItineraryRepository {
  _RejectNoteRepo({super.scenario}) : super(loader: FixtureLoader(rootBundle, Duration.zero));

  @override
  Future<Result<ItineraryEdit>> updateActivity(String tripId, String activityId, ActivityPatch patch) async =>
      const Err(ApiFailure(
        code: 'ITINERARY_VALIDATION_FAILED',
        messageVi: 'Chỉnh sửa chưa hợp lệ.',
        fieldErrors: [FieldError(field: 'note', code: 'ITINERARY_NOTE_TOO_LONG', messageVi: '')],
      ));
}

/// Lịch mẫu; lúc đổi dự phòng thì dự phòng vừa bị bỏ ở máy khác nên máy chủ trả `ITINERARY_NO_BACKUP`.
class _NoBackupRepo extends FakeItineraryRepository {
  _NoBackupRepo({super.scenario}) : super(loader: FixtureLoader(rootBundle, Duration.zero));

  @override
  Future<Result<ItineraryEdit>> swapBackup(String tripId, String activityId, int version) async {
    final current = switch (await load(tripId)) {
      Ok(:final value) => value.find(activityId)!.activity,
      Err() => throw StateError('không đọc được lịch'),
    };
    await updateActivity(tripId, activityId, ActivityPatch(version: current.version, backupPlaceId: (value: null)));
    return const Err(ApiFailure(code: 'ITINERARY_NO_BACKUP', messageVi: 'Hoạt động này chưa có nơi dự phòng.'));
  }
}

/// Bản giả chi tiêu ghi lại các `Idempotency-Key` đã gửi và cho giữ lần đọc ở trạng thái đang tải.
class _SpyExpenses extends FakeTripExpenseRepository {
  _SpyExpenses({super.loader, super.scenario});

  final keys = <String>[];
  Completer<void>? gate;

  /// Lần ghi kế tiếp trả lỗi này (giả máy chủ từ chối), rồi trở lại bình thường.
  Failure? nextAddFailure;

  @override
  Future<Result<ExpenseAdded>> add(String tripId, ExpenseDraft draft, String idempotencyKey) async {
    keys.add(idempotencyKey);
    final failure = nextAddFailure;
    if (failure != null) {
      nextAddFailure = null;
      return Err(failure);
    }
    return super.add(tripId, draft, idempotencyKey);
  }

  @override
  Future<Result<List<TripExpense>>> listForActivity(String tripId, String activityId) async {
    await gate?.future;
    return super.listForActivity(tripId, activityId);
  }
}

/// Lịch mẫu nhưng tìm nơi trả quán ăn cho mọi loại, để máy chủ (bản giả) từ chối dự phòng khác loại.
class _OddSearchRepo extends FakeItineraryRepository {
  _OddSearchRepo({super.scenario}) : super(loader: FixtureLoader(rootBundle, Duration.zero));

  @override
  Future<Result<List<PlaceCandidate>>> searchPlaces(String tripId, {ActivityKind? kind, String? destinationId}) =>
      super.searchPlaces(tripId, kind: ActivityKind.dining, destinationId: destinationId);
}

/// Chuyến cục bộ 1 ngày: Phố cổ, Cao lầu Cô Sáu (không có `destinationId` nên không có nơi dự phòng).
(AppState, Trip) _localTrip() {
  final state = AppState();
  final trip = Trip(
    id: 5,
    destinations: const [Destination(name: 'Hội An', province: 'Đà Nẵng')],
    start: DateTime(2026, 12, 25),
    end: DateTime(2026, 12, 25),
    people: 2,
    planName: 'Cân bằng',
    days: [
      PlanDay(date: DateTime(2026, 12, 25), stops: [
        Stop(id: 1, name: 'Phố cổ', time: 480, length: 120, kind: StopKind.spot, address: 'Hội An'),
        Stop(id: 2, name: 'Cao lầu Cô Sáu', time: 690, length: 60, kind: StopKind.eat, address: 'Hội An'),
      ]),
    ],
  );
  state.trips.add(trip);
  return (state, trip);
}
