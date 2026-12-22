// TASK-021 · TC-18 (FR-T021-6, AC-12): dòng lượt ở Trang chủ (RD-01) với lượt thật.
// Chạm dòng không được mở RD-31 (chuyến chưa có lịch cũng `idle`) và không được `POST` lượt mới.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _jobId = '01900000-0000-7000-8000-0000000c0001';

class _Repo implements PlannerRepository {
  int starts = 0;
  int gets = 0;

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async {
    starts++;
    return const Err(ServerFailure());
  }

  @override
  Future<Result<PlanJob>> get(String jobId) async {
    gets++;
    return Ok(PlanJob(id: jobId, tripId: _tripId, kind: PlanJobKind.initial, status: PlanJobStatus.running));
  }
}

PlanningJob _realJob(AppState state, {String? jobId = _jobId}) {
  final draft = TripDraft(
    destinations: const [Destination(id: 'd1', name: 'Đà Nẵng', province: '')],
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 3),
    budget: 10000000,
  );
  return PlanningJob(draft: draft, trip: state.previewTrip(draft), serverTripId: _tripId, jobId: jobId);
}

Future<_Repo> _pump(WidgetTester tester, AppState state) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final repo = _Repo();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [plannerRepositoryProvider.overrideWithValue(repo)],
      child: AppScope(
        state: state,
        child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
      ),
    ),
  );
  await tester.pump();
  return repo;
}

void main() {
  testWidgets('(a) lượt thật đang chạy: nhãn "AI đang lên lịch trình"; chạm mở RD-61, không POST, không mở RD-31', (tester) async {
    final state = AppState();
    state.running = _realJob(state);
    final repo = await _pump(tester, state);

    expect(find.text(L10n.tripWaitingAi), findsOneWidget);
    await tester.tap(find.text(L10n.tripWaitingAi));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PlanningScreen), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsNothing);
    expect(repo.starts, 0);
    expect(tester.widget<PlanningScreen>(find.byType(PlanningScreen)).existingJob, same(state.running));

    await tester.pump(const Duration(seconds: 2));
    expect(repo.gets, 1, reason: 'gắn vào lượt có sẵn: chỉ GET');
    expect(repo.starts, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('(b) lượt thật failed: dòng ghi "Chưa lên được lịch trình", chạm mở RD-61 trạng thái lỗi, không POST', (tester) async {
    final state = AppState();
    final job = _realJob(state);
    state.failPlanning(job, message: 'Điểm đến chưa đủ dữ liệu để tạo lịch trình.');
    final repo = await _pump(tester, state);

    expect(find.text(L10n.planningFailedTitle), findsOneWidget);
    expect(find.text(L10n.tripWaitingAi), findsNothing);
    expect(state.isPlanning, isFalse, reason: 'lượt lỗi không chặn lên lịch chuyến khác');

    await tester.tap(find.text(L10n.planningFailedTitle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PlanningScreen), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsNothing);
    expect(find.text('Điểm đến chưa đủ dữ liệu để tạo lịch trình.'), findsOneWidget);
    expect(find.text(L10n.retry), findsOneWidget);
    expect(repo.starts, 0);
    expect(repo.gets, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('(c) lượt thật đã succeeded: chạm dòng mở OptionsScreen', (tester) async {
    final state = AppState();
    final job = _realJob(state)
      ..done = true
      ..optionCount = 2;
    job.options = const [];
    state.results = job;
    await _pump(tester, state);

    await tester.tap(find.text('Có 3 phương án, chọn một'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(OptionsScreen), findsOneWidget);
    expect(find.byType(TripInfoScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('lượt giả (không có serverTripId) giữ nhánh cũ: chuyến idle mở RD-31', (tester) async {
    final state = AppState();
    final draft = TripDraft(destinations: const [Destination(name: 'Huế', province: 'Huế')]);
    state.running = PlanningJob(draft: draft, trip: state.previewTrip(draft));
    await _pump(tester, state);

    await tester.tap(find.text(L10n.tripWaitingAi));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(TripInfoScreen), findsOneWidget);
    expect(find.byType(PlanningScreen), findsNothing);
  });
}
