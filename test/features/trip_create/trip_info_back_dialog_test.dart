// TASK-026 · TC-16, TC-17: hộp "Bỏ thông tin vừa nhập?" khi quay lại RD-31 mà chưa lưu (AC-AI-17.8).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/trip_create/domain/trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/domain/trip_detail.dart';
import 'package:travel_connect/features/trip_create/domain/trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/domain/trip_input.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';
import 'package:travel_connect/features/trip_create/state/trip_submit_controller.dart';

import '../../support/trip_dates.dart';

// Đúng nguyên văn AC-AI-17.8 (PRD).
const _title = 'Bỏ thông tin vừa nhập?';
const _stay = 'Ở lại';
const _discard = 'Bỏ';

const _daNang = Destination(id: 'd-danang', name: 'Đà Nẵng', province: '');

class _Edit implements TripEditRepository {
  @override
  Future<Result<TripDetail>> fetch(String id) async => Ok(
    TripDetail(
      id: id,
      version: 4,
      destinations: const [TripStop(destinationId: 'd-danang', name: 'Đà Nẵng', order: 1)],
      startDate: DateTime(2027, 1, 10),
      endDate: DateTime(2027, 1, 12),
      budgetVnd: 10000000,
      interests: const ['food'],
      hasItinerary: false,
      itineraryMismatch: false,
    ),
  );

  @override
  Future<Result<TripDetail>> update(String id, TripPatch patch) => Completer<Result<TripDetail>>().future;
}

class _Create implements TripCreateRepository {
  _Create(this.result);
  final Future<Result<CreatedTrip>> Function() result;

  @override
  Future<Result<CreatedTrip>> create(TripInput input, {required String idempotencyKey}) => result();
}

class _Planner implements PlannerRepository {
  PlanJob get _job => const PlanJob(id: 'job-1', tripId: 'trip-1', kind: PlanJobKind.initial, status: PlanJobStatus.running);

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async => Ok(_job);

  @override
  Future<Result<PlanJob>> get(String jobId) async => Ok(_job);
}

Future<void> _open(WidgetTester tester, Widget screen, {TripCreateRepository? create, AppState? state}) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final List<Override> overrides = [
    tripEditRepositoryProvider.overrideWithValue(_Edit()),
    destinationCatalogProvider.overrideWith((ref) async => const [_daNang]),
    tripCreateRepositoryProvider.overrideWithValue(
      create ?? _Create(() async => const Ok(CreatedTrip(id: 'trip-1', version: 1))),
    ),
    plannerRepositoryProvider.overrideWithValue(_Planner()),
  ];
  await tester.pumpWidget(
    appRoot(
      overrides,
      child: AppScope(
        state: state ?? AppState(),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
                child: const Text('Mở'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

/// Nút quay lại trên thanh trên.
Future<void> _back(WidgetTester tester) => _tap(tester, find.byType(BackButton));

/// Cử chỉ hệ thống.
Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Finder _inDialog(Finder matching) => find.descendant(of: find.byType(AlertDialog), matching: matching);
Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);

Future<void> _pickDaNang(WidgetTester tester) async {
  await _tap(tester, find.byIcon(Icons.add).first);
  await _tap(tester, find.widgetWithText(ListTile, 'Đà Nẵng'));
  await _tap(tester, find.byType(AppButton).last);
}

Future<void> _setBudget(WidgetTester tester, String amount) async {
  await _tap(tester, find.text(L10n.budgetWholeTrip));
  await tester.enterText(find.byType(TextField).last, amount);
  await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
}

TripDraft _fullDraft() => TripDraft(
  destinations: const [_daNang],
  start: DateTime(2027, 1, 10),
  end: DateTime(2027, 1, 12),
  budget: 5000000,
);

void main() {
  testWidgets('TC-16 · chuyến mới đã chọn một nơi: hỏi; "Ở lại" giữ màn, "Bỏ" đóng', (tester) async {
    await _open(tester, const TripInfoScreen());
    await _pickDaNang(tester);

    await _back(tester);
    expect(find.text(_title), findsOneWidget);
    await _tap(tester, _inDialog(find.text(_stay)));
    expect(find.byType(TripInfoScreen), findsOneWidget);
    expect(find.text('Đà Nẵng'), findsOneWidget);

    await _back(tester);
    await _tap(tester, _inDialog(find.text(_discard)));
    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('TC-16 · cử chỉ quay lại của hệ thống cũng hỏi', (tester) async {
    await _open(tester, const TripInfoScreen());
    await _pickDaNang(tester);

    await _systemBack(tester);

    expect(find.text(_title), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsOneWidget);
  });

  testWidgets('TC-16 · chuyến mới không chọn gì: đóng ngay', (tester) async {
    await _open(tester, const TripInfoScreen());

    await _back(tester);

    expect(find.text(_title), findsNothing);
    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('TC-16 · nháp truyền vào chưa sửa: đóng ngay', (tester) async {
    await _open(tester, TripInfoScreen(initialDraft: _fullDraft()));

    await _back(tester);

    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('chuyến cục bộ đã sửa: hỏi', (tester) async {
    final trip = Trip(
      id: 9,
      destinations: const [_daNang],
      start: DateTime(2027, 1, 10),
      end: DateTime(2027, 1, 12),
      budget: 3000000,
    );
    final state = AppState()..trips.add(trip);
    await _open(tester, TripInfoScreen(existingTrip: trip), state: state);
    await _setBudget(tester, '4000000');

    await _back(tester);
    await _tap(tester, _inDialog(find.text(_discard)));

    expect(find.byType(TripInfoScreen), findsNothing);
    expect(state.trips.single.budget, 3000000, reason: '"Bỏ" không lưu');
  });

  testWidgets('TASK-099 TC-18 · chuyến mới chỉ đổi giờ: hỏi', (tester) async {
    await _open(tester, TripInfoScreen(initialDraft: _fullDraft()));
    await _tap(tester, find.text('Giờ đi và về'));
    await _tap(tester, _inSheet(find.text('Giờ đi')));
    await _tap(tester, _inDialog(find.text('Xong')));
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, 'Xong')));
    expect(find.text('Đi 08:00'), findsOneWidget);

    await _back(tester);

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('TASK-099 AC-10 · chuyến trên máy chủ chỉ đổi giờ: hỏi', (tester) async {
    await _open(tester, const TripInfoScreen.server(tripId: 'trip-1'));
    await _tap(tester, find.text('Giờ đi và về'));
    await _tap(tester, _inSheet(find.text('Giờ đi')));
    await _tap(tester, _inDialog(find.text('Xong')));
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, 'Xong')));

    await _back(tester);

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('TASK-099 TC-22 · chuyến chỉ có trong phiên: không có dòng "Giờ đi và về"', (tester) async {
    final trip = Trip(
      id: 9,
      destinations: const [_daNang],
      start: DateTime(2027, 1, 10),
      end: DateTime(2027, 1, 12),
      budget: 3000000,
    );
    await _open(tester, TripInfoScreen(existingTrip: trip), state: AppState()..trips.add(trip));
    expect(find.text(L10n.people), findsOneWidget);
    expect(find.text('Giờ đi và về'), findsNothing);
  });

  testWidgets('TC-17 · chuyến trên máy chủ đã sửa: hỏi', (tester) async {
    await _open(tester, const TripInfoScreen.server(tripId: 'trip-1'));
    await _setBudget(tester, '12000000');

    await _back(tester);

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('chuyến trên máy chủ chưa đổi, hoặc đổi rồi đổi lại: đóng ngay', (tester) async {
    await _open(tester, const TripInfoScreen.server(tripId: 'trip-1'));
    await _setBudget(tester, '12000000');
    await _setBudget(tester, '10000000');

    await _back(tester);

    expect(find.text(_title), findsNothing);
    expect(find.byType(TripInfoScreen), findsNothing);
  });

  testWidgets('đang gửi PATCH: không cho quay lại', (tester) async {
    await _open(tester, const TripInfoScreen.server(tripId: 'trip-1'));
    await _setBudget(tester, '12000000');
    await tester.tap(find.widgetWithText(AppButton, L10n.saveChanges));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(TripInfoScreen), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('đang gửi POST chuyến mới: không cho quay lại', (tester) async {
    final pending = Completer<Result<CreatedTrip>>();
    await _open(tester, TripInfoScreen(initialDraft: _fullDraft()), create: _Create(() => pending.future));
    await tester.tap(find.widgetWithText(AppButton, L10n.saveForLater));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(TripInfoScreen), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('chuyến mới đã tạo xong rồi quay lại từ màn chờ: không hỏi', (tester) async {
    await _open(tester, const TripInfoScreen());
    await _pickDaNang(tester);
    await _setBudget(tester, '5000000');
    await _tap(tester, find.text(L10n.chooseDates));
    final now = DateTime.now();
    await pickTripDates(tester, now.add(const Duration(days: 1)), now.add(const Duration(days: 2)));
    await _tap(tester, find.widgetWithText(AppButton, L10n.homePlan));
    await tester.tap(find.text(L10n.introSkip));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // TASK-084 (Type B5): RD-61 thay RD-31, nên quay lại từ màn chờ là về thẳng màn đã mở RD-31.
    expect(find.byType(PlanningScreen), findsOneWidget);
    expect(find.byType(TripInfoScreen, skipOffstage: false), findsNothing);
    await _systemBack(tester);
    expect(find.text('Mở'), findsOneWidget);

    expect(find.text(_title), findsNothing);
    expect(find.byType(TripInfoScreen), findsNothing);
  });
}
