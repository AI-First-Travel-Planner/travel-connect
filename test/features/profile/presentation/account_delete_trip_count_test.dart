// TASK-176 · TC-T176-1 → 9: số chuyến sẽ xoá ở màn Xoá tài khoản (RD-74) đọc từ máy chủ.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/presentation/account_delete_screen.dart';
import 'package:travel_connect/features/profile/state/account_deletion.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

TripSummary _row(int i, [TripRole? role]) =>
    TripSummary(id: 't$i', membership: const TripMembership(status: MembershipStatus.active), myRole: role);

/// Máy chủ chuyến đi: [total] chuyến của mình, theo sau là các chuyến mình chỉ là thành viên, vai trò trong [joined].
class _Trips {
  _Trips(this.total, {this.joined = const []});

  int total;
  final List<TripRole> joined;
  Failure? failure;
  Completer<void>? gate;
  final calls = <({TripPhase? phase, int limit, int offset})>[];

  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, required int limit, required int offset}) async {
    calls.add((phase: phase, limit: limit, offset: offset));
    await gate?.future;
    if (failure case final f?) return Err(f);
    final rows = [
      for (var i = 0; i < total; i++) _row(i, i.isEven ? TripRole.owner : null),
      for (final (i, role) in joined.indexed) _row(total + i, role),
    ];
    return Ok(TripListResult(
      items: rows.skip(offset).take(limit).toList(),
      pagination: (limit: limit, offset: offset, total: rows.length),
      counts: (ongoing: 0, upcoming: 0, past: 0),
    ));
  }
}

/// Repository tạo mới mỗi lần provider dựng lại, như app thật; dùng lại một đối tượng thì `invalidate` không lộ ra.
class _Repository extends Fake implements TripManageRepository {
  _Repository(this._trips);

  final _Trips _trips;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) =>
      _trips.fetchTrips(phase: phase, limit: limit, offset: offset);
}

/// Màn đứng trước RD-74, để kiểm lần đầu mở và mở lại.
class _Page {
  _Page(this.trips, {this.deletions = const [], this.localTrips = 0});

  final _Trips trips;

  /// Kết quả lần lượt của từng yêu cầu xoá.
  final List<Result<DateTime?>> deletions;

  /// Số chuyến đang giữ trong bộ nhớ app.
  final int localTrips;
  int deletes = 0;
  int signOuts = 0;

  /// Đóng phiên thì rời màn, như app thật.
  bool leaveOnSignOut = false;
  final _navigator = GlobalKey<NavigatorState>();
  final _state = ValueNotifier(AppState());

  /// Thay dữ liệu trong máy bằng bản trống, như `_wipe` ở `app.dart` khi đóng phiên.
  void replaceState() => _state.value = AppState();

  Future<void> start(WidgetTester tester, {Size size = const Size(400, 1400), double textScale = 1}) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = size * 3;
    addTearDown(tester.view.reset);
    addTearDown(() => _state.value.dispose());
    final state = _state.value;
    for (var i = 1; i <= localTrips; i++) {
      state.trips.add(Trip(id: i, destinations: const [], start: DateTime(2026), end: DateTime(2026)));
    }
    await tester.pumpWidget(ProviderScope(
      overrides: [
        tripManageRepositoryProvider.overrideWith((ref, _) => _Repository(trips)),
        accountDeletionProvider.overrideWithValue(() async => deletions[deletes++]),
      ],
      child: ValueListenableBuilder(
        valueListenable: _state,
        builder: (_, state, child) => AppScope(state: state, child: child!),
        child: LaunchScope(
          store: LaunchStore(email: 'hoaian@example.com', verified: true),
          onChanged: () {},
          onSignOut: () {
            signOuts++;
            if (leaveOnSignOut) _navigator.currentState!.popUntil((route) => route.isFirst);
          },
          child: MaterialApp(
            navigatorKey: _navigator,
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const AccountDeleteScreen())),
                  child: const Text('mở'),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await open(tester);
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    expect(find.byType(AccountDeleteScreen), findsOneWidget);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(AppButton, L10n.deleteKeep));
    await tester.pumpAndSettle();
    expect(find.byType(AccountDeleteScreen), findsNothing);
  }

  Future<void> confirmDelete(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(AppButton, L10n.settingsDeleteAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.text(L10n.deleteConfirm));
    await tester.pumpAndSettle();
  }
}

/// Dòng chuyến đi đang ghi đúng [text], không kèm con số nào khác.
void _expectRow(String text) {
  expect(find.text(text), findsOneWidget);
  expect(find.textContaining(RegExp(r'^(\d+ chuyến đi|Mọi chuyến đi)$')), findsOneWidget);
  expect(find.text(L10n.deleteTripsRowSub), findsOneWidget);
}

void _expectButtonsEnabled(WidgetTester tester) {
  for (final label in [L10n.settingsDeleteAccount, L10n.deleteKeep]) {
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, label)).onPressed, isNotNull, reason: label);
  }
}

void main() {
  testWidgets('TC-T176-1: ghi tổng số chuyến của máy chủ, không phải số dòng của trang', (tester) async {
    final page = _Page(_Trips(7));
    await page.start(tester);
    expect(page.trips.calls, [(phase: null, limit: 50, offset: 0)]);
    _expectRow('7 chuyến đi');
  });

  testWidgets('TASK-037 (B-41): chỉ đếm chuyến mình là trưởng nhóm, đọc đủ mọi trang', (tester) async {
    final page = _Page(_Trips(52, joined: [TripRole.viewer, TripRole.editor, TripRole.unknown]));
    await page.start(tester);
    expect([for (final call in page.trips.calls) call.offset], [0, 50]);
    _expectRow('52 chuyến đi');
  });

  testWidgets('TASK-037 (B-41): chỉ có chuyến của người khác thì ghi "Mọi chuyến đi", không ghi số 0', (tester) async {
    final page = _Page(_Trips(0, joined: [TripRole.viewer]));
    await page.start(tester);
    _expectRow('Mọi chuyến đi');
  });

  testWidgets('TC-T176-2: số chưa về thì ghi "Mọi chuyến đi", hai nút bấm được; số về thì đổi tại chỗ', (tester) async {
    final gate = Completer<void>();
    final page = _Page(_Trips(7)..gate = gate);
    await page.start(tester);
    expect(page.trips.calls, hasLength(1));
    _expectRow('Mọi chuyến đi');
    expect(find.byType(CircularProgressIndicator), findsNothing);
    _expectButtonsEnabled(tester);
    final before = tester.getRect(find.text(L10n.deleteWarning));

    gate.complete();
    await tester.pumpAndSettle();
    _expectRow('7 chuyến đi');
    expect(tester.getRect(find.text(L10n.deleteWarning)), before);
  });

  for (final (name, failure) in const <(String, Failure)>[
    ('lỗi 500', ServerFailure(code: 'COMMON_INTERNAL_ERROR', correlationId: 'ref-500')),
    ('mất mạng', OfflineFailure()),
    ('401', UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED')),
  ]) {
    testWidgets('TC-T176-3: đọc số chuyến gặp $name thì ghi "Mọi chuyến đi", không báo lỗi, giữ phiên', (tester) async {
      final page = _Page(_Trips(7)..failure = failure);
      await page.start(tester);
      // Chờ thêm: không tự gọi lại.
      await tester.pump(const Duration(seconds: 30));
      expect(page.trips.calls, hasLength(1));
      _expectRow('Mọi chuyến đi');
      expect(find.text(_vi.stateErrorMessage), findsNothing);
      expect(find.text(_vi.stateOfflineMessage), findsNothing);
      expect(find.text(_vi.stateRetry), findsNothing);
      expect(page.signOuts, 0);
      _expectButtonsEnabled(tester);
    });
  }

  testWidgets('TC-T176-4: chưa có chuyến nào thì ghi "Mọi chuyến đi", không ghi số 0', (tester) async {
    final page = _Page(_Trips(0));
    await page.start(tester);
    expect(page.trips.calls, hasLength(1));
    _expectRow('Mọi chuyến đi');
  });

  testWidgets('TC-T176-5: máy chủ trả 2 thì ghi 2, không lấy 3 chuyến trong bộ nhớ', (tester) async {
    final page = _Page(_Trips(2), localTrips: 3);
    await page.start(tester);
    _expectRow('2 chuyến đi');
  });

  testWidgets('TC-T176-5: máy chủ lỗi thì ghi "Mọi chuyến đi", không lấy 3 chuyến trong bộ nhớ', (tester) async {
    final page = _Page(_Trips(2)..failure = const ServerFailure(), localTrips: 3);
    await page.start(tester);
    _expectRow('Mọi chuyến đi');
  });

  testWidgets('TC-T176-6: đóng rồi mở lại thì đọc lại, không hiện số của lần trước', (tester) async {
    final page = _Page(_Trips(2));
    await page.start(tester);
    _expectRow('2 chuyến đi');
    await page.close(tester);

    final gate = Completer<void>();
    page.trips
      ..total = 1
      ..gate = gate;
    await page.open(tester);
    _expectRow('Mọi chuyến đi');
    gate.complete();
    await tester.pumpAndSettle();
    _expectRow('1 chuyến đi');
    expect(page.trips.calls, hasLength(2));
  });

  for (final leave in [false, true]) {
    testWidgets('TC-T176-7: xoá xong khi số chưa về, ${leave ? 'màn đã đóng' : 'màn còn mở'}; số về muộn không lỗi',
        (tester) async {
      final gate = Completer<void>();
      final page = _Page(_Trips(7)..gate = gate, deletions: [Ok(DateTime.utc(2026, 12, 30))])..leaveOnSignOut = leave;
      await page.start(tester);
      await page.confirmDelete(tester);
      expect(page.deletes, 1);
      expect(page.signOuts, 1);
      expect(find.text('Tài khoản của bạn đã được xoá.'), findsOneWidget);
      expect(find.byType(AccountDeleteScreen), leave ? findsNothing : findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(page.trips.calls, hasLength(1));
    });
  }

  testWidgets('TC-T176-7: số về lúc hộp thoại đang mở thì hộp thoại vẫn mở', (tester) async {
    final gate = Completer<void>();
    final page = _Page(_Trips(7)..gate = gate);
    await page.start(tester);
    await tester.tap(find.widgetWithText(AppButton, L10n.settingsDeleteAccount));
    await tester.pumpAndSettle();
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text(L10n.deleteAskTitle), findsOneWidget);
    expect(page.deletes, 0);
    _expectRow('7 chuyến đi');
  });

  testWidgets('TC-T176-8: xoá lỗi, thử lại, dọn dữ liệu sau khi xoá đều không đếm lại', (tester) async {
    final page = _Page(_Trips(2), deletions: [
      const Err(ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE', correlationId: 'ref-503')),
      Ok(DateTime.utc(2026, 12, 30)),
    ]);
    await page.start(tester);
    await page.confirmDelete(tester);
    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
    _expectRow('2 chuyến đi');
    expect(page.trips.calls, hasLength(1));

    await tester.ensureVisible(find.text(_vi.stateRetry));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_vi.stateRetry));
    await tester.pumpAndSettle();
    expect(page.deletes, 2);
    expect(page.signOuts, 1);

    // App làm mới nguồn chuyến khi đóng phiên (`_wipe` ở `app.dart`), lúc màn có thể còn trong cây.
    ProviderScope.containerOf(tester.element(find.byType(AccountDeleteScreen)), listen: false)
        .invalidate(tripManageRepositoryProvider);
    await tester.pumpAndSettle();
    expect(page.trips.calls, hasLength(1));
  });

  testWidgets('TC-T176-8: đóng phiên thay dữ liệu trong máy khi màn còn trong cây thì không đếm lại', (tester) async {
    final page = _Page(_Trips(2), deletions: [Ok(DateTime.utc(2026, 12, 30))]);
    await page.start(tester);
    await page.confirmDelete(tester);
    expect(page.signOuts, 1);

    page.replaceState();
    await tester.pumpAndSettle();
    expect(find.byType(AccountDeleteScreen), findsOneWidget);
    expect(page.trips.calls, hasLength(1));
  });

  testWidgets('TC-T176-9: 120 chuyến, chữ 130%, khung 360×640 không tràn', (tester) async {
    final page = _Page(_Trips(120));
    await page.start(tester, size: const Size(360, 640), textScale: 1.3);
    expect(find.text('120 chuyến đi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
