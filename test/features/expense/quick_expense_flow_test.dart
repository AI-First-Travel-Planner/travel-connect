// TASK-229 · TC-02 đến TC-06, TC-09: ghi chi tiêu nhanh từ menu nút giữa.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/app_tab_bar.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/core/shared/trip_expense/domain/trip_expense.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/expense/presentation/expense_form_screen.dart';
import 'package:travel_connect/features/expense/state/expense_tab_controller.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

import '../../support/fake_trip_expense_repository.dart';

const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _error = 'Đã có lỗi xảy ra. Vui lòng thử lại.';

TripSummary _trip(
  String id,
  String title,
  String start,
  String end,
  TripPhase phase, {
  bool hasItinerary = false,
  TripRole role = TripRole.owner,
}) => TripSummary(
  id: id,
  title: title,
  startDate: start,
  endDate: end,
  phase: phase,
  hasItinerary: hasItinerary,
  myRole: role,
  membership: const TripMembership(status: MembershipStatus.active),
);

/// Danh sách chuyến theo thứ tự máy chủ trả; [failures] trả trước rồi mới tới danh sách.
class _Trips extends Fake implements TripManageRepository {
  _Trips(this.items);

  final List<TripSummary> items;
  final failures = <Failure>[];
  var calls = 0;

  /// Có thì giữ lời đọc tới khi hoàn thành.
  Completer<void>? gate;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    calls++;
    await gate?.future;
    if (failures.isNotEmpty) return Err(failures.removeAt(0));
    return Ok(
      TripListResult(
        items: items,
        pagination: (limit: limit, offset: offset, total: items.length),
        counts: (ongoing: 0, upcoming: 0, past: 0),
      ),
    );
  }
}

class _Expenses extends FakeTripExpenseRepository {
  final trips = <String>[];
  Failure? failure;

  @override
  Future<Result<ExpenseAdded>> add(String tripId, ExpenseDraft draft, String idempotencyKey) async {
    trips.add(tripId);
    if (failure case final failure?) return Err(failure);
    return super.add(tripId, draft, idempotencyKey);
  }
}

void main() {
  late _Expenses expenses;
  setUp(() => expenses = _Expenses());

  Future<void> start(WidgetTester tester, _Trips trips, {double textScale = 1, bool settle = true}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          tripManageRepositoryProvider.overrideWith((ref, source) => trips),
          tripExpenseRepositoryProvider.overrideWithValue(expenses),
          expenseClockProvider.overrideWithValue(() => DateTime(2027, 1, 2)),
        ],
        child: AppScope(
          state: state,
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
              body: Builder(
                builder: (context) =>
                    TextButton(onPressed: () => openQuickExpenseFlow(context), child: const Text('mở luồng')),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mở luồng'));
    if (settle) {
      await tester.pumpAndSettle();
      return;
    }
    // Vòng chờ quay mãi nên không chờ lắng được.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fillAndSave(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('expense-amount-field')), '50000');
    await tester.pump();
    await tap(tester, find.widgetWithText(AppChip, 'Ăn uống'));
    await tap(tester, find.widgetWithText(AppButton, 'Thêm chi tiêu'));
  }

  final hue = _trip('hue', 'Huế', '2027-01-20', '2027-01-22', TripPhase.upcoming);

  testWidgets('TC-02 · đúng một chuyến thì vào thẳng biểu mẫu, không có dòng "Ở đâu"', (tester) async {
    await start(tester, _Trips([hue]));
    expect(find.text('Chi cho chuyến nào?'), findsNothing);
    expect(find.byType(ExpenseFormScreen), findsOneWidget);
    expect(find.text('Ở đâu'), findsNothing);
    expect(find.text('Trước chuyến đi'), findsOneWidget, reason: 'chưa tới ngày đi');
  });

  testWidgets('TC-03 · nhiều chuyến: đang đi ở trên, sắp đi gần nhất trước; chọn đúng chuyến', (tester) async {
    await start(
      tester,
      _Trips([
        _trip('da-lat', 'Đà Lạt', '2026-11-01', '2026-11-03', TripPhase.past),
        hue,
        _trip('da-nang', 'Đà Nẵng', '2027-01-01', '2027-01-03', TripPhase.ongoing),
        _trip('sa-pa', 'Sa Pa', '2027-01-05', '2027-01-07', TripPhase.upcoming),
        _trip('ban', 'Chuyến của bạn', '2027-01-06', '2027-01-07', TripPhase.upcoming, role: TripRole.viewer),
      ]),
    );
    expect(find.text('Chi cho chuyến nào?'), findsOneWidget);
    final tops = [
      for (final t in ['Đà Nẵng', 'Sa Pa', 'Huế', 'Đà Lạt']) tester.getTopLeft(find.text(t)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.text('Đang đi'), findsOneWidget);
    expect(find.text('20/1 – 22/1/2027'), findsOneWidget);
    expect(find.text('Chuyến của bạn'), findsNothing, reason: 'chỉ được xem thì không ghi được');

    await tap(tester, find.text('Huế'));
    await fillAndSave(tester);
    expect(expenses.trips, ['hue']);
  });

  testWidgets('BUG-065 · bỏ tấm, danh sách về đúng lúc tấm đang trượt ra: màn bên dưới còn nguyên', (tester) async {
    final trips = _Trips([hue])..gate = Completer<void>();
    await start(tester, trips, settle: false);
    expect(find.text('Chi cho chuyến nào?'), findsOneWidget);
    await tester.tapAt(const Offset(20, 40));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Chi cho chuyến nào?'), findsOneWidget, reason: 'tấm còn đang trượt ra');
    trips.gate!.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Chi cho chuyến nào?'), findsNothing);
    expect(find.text('mở luồng'), findsOneWidget);
    expect(find.byType(ExpenseFormScreen), findsNothing);
  });

  testWidgets('TC-04 · chưa có chuyến: báo và mở được màn tạo chuyến', (tester) async {
    await start(tester, _Trips([]));
    expect(find.text('Bạn chưa có chuyến đi nào.'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Tạo lịch trình'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TripInfoScreen), findsOneWidget);
  });

  testWidgets('mọi chuyến đều chỉ được xem: nói đúng lý do', (tester) async {
    await start(
      tester,
      _Trips([_trip('ban', 'Chuyến của bạn', '2027-01-06', '2027-01-07', TripPhase.upcoming, role: TripRole.viewer)]),
    );
    expect(find.text('Bạn chưa có chuyến nào ghi được chi tiêu.'), findsOneWidget);
  });

  testWidgets('TC-04 · lỗi máy chủ, mất mạng: "Thử lại" đọc lại', (tester) async {
    final trips = _Trips([hue, _trip('sa-pa', 'Sa Pa', '2027-01-05', '2027-01-07', TripPhase.upcoming)])
      ..failures.addAll(const [ServerFailure(), OfflineFailure()]);
    await start(tester, trips);
    expect(find.text(_error), findsOneWidget);
    await tap(tester, find.text('Thử lại'));
    expect(find.text(_offline), findsOneWidget);
    await tap(tester, find.text('Thử lại'));
    expect(find.text('Sa Pa'), findsOneWidget);
    expect(trips.calls, 3);
  });

  testWidgets('TC-05 · chuyến chưa có lịch: lưu xong về màn cũ, báo, không có "Xem"', (tester) async {
    await start(tester, _Trips([hue]));
    await fillAndSave(tester);
    expect(find.text('mở luồng'), findsOneWidget);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('Xem'), findsNothing);
  });

  testWidgets('TC-05 · chuyến có lịch: "Xem" mở tab Chi tiêu của chuyến đó', (tester) async {
    await start(tester, _Trips([_trip('hue', 'Huế', '2027-01-20', '2027-01-22', TripPhase.upcoming, hasItinerary: true)]));
    await fillAndSave(tester);
    // Chưa gắn kho lịch nên chỉ kiểm màn được mở với đúng chuyến và đúng tab.
    await tester.tap(find.text('Xem'));
    await tester.pump();
    final screen = tester.widget<ItineraryScreen>(find.byType(ItineraryScreen, skipOffstage: false));
    expect((screen.serverTripId, screen.initialTab), ('hue', 'spend'));
    tester.takeException();
  });

  testWidgets('TC-06 · máy chủ từ chối: dải lỗi chỉ có "Đóng", không báo đã lưu', (tester) async {
    expenses.failure = const ApiFailure(
      code: 'TRIP_NOT_EDITOR',
      messageVi: 'Bạn chỉ xem được chuyến này, chưa sửa được.',
    );
    await start(tester, _Trips([hue]));
    await fillAndSave(tester);
    expect(find.text('Bạn chỉ xem được chuyến này, chưa sửa được.'), findsOneWidget);
    await tap(tester, find.widgetWithText(TextButton, 'Đóng'));
    expect(find.text('Đã lưu'), findsNothing);
  });

  testWidgets('TC-09 · chữ 130%, màn 360dp, tên dài: không tràn; mỗi dòng đọc thành một nút', (tester) async {
    final handle = tester.ensureSemantics();
    const long = 'Đà Nẵng · Hội An · Bà Nà · Cù Lao Chàm · Huế · Lăng Cô';
    await start(
      tester,
      _Trips([
        hue,
        for (var i = 0; i < 12; i++) _trip('d-$i', '$long $i', '2027-01-01', '2027-01-03', TripPhase.ongoing),
      ]),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.bySemanticsLabel('$long 0, 1/1 – 3/1/2027, Đang đi')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });
}
