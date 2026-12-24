// TASK-025 · FR-T025-5: màn chờ AI (RD-61) với chuyến đã tạo trên máy chủ không tạo chuyến cục bộ.
// TASK-084: không còn lượt giả; RD-61 bắt buộc có chuyến máy chủ.
// TASK-021 §11 A1 (Sang chốt 22/12, Type B): ca có `serverTripId` nay chạy lượt thật qua repository giả, không còn lượt giả 2 giây.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';

/// Lượt thật giả: `202` rồi lần hỏi đầu đã `succeeded` với 3 phương án.
class _FakePlanner implements PlannerRepository {
  /// Số lần hỏi còn trả `running` trước khi `succeeded`.
  _FakePlanner({this.runningGets = 0});

  int runningGets;

  PlanJob _job(PlanJobStatus status, {int? optionCount}) => PlanJob(
    id: 'job-1',
    tripId: '01900000-0000-7000-8000-0000000b0001',
    kind: PlanJobKind.initial,
    status: status,
    optionCount: optionCount,
  );

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async =>
      Ok(_job(PlanJobStatus.queued));

  @override
  Future<Result<PlanJob>> get(String jobId) async => runningGets-- > 0
      ? Ok(_job(PlanJobStatus.running))
      : Ok(_job(PlanJobStatus.succeeded, optionCount: 3));
}

TripDraft _draft() => TripDraft(
  destinations: const [Destination(id: '01900000-0000-7000-8000-000000000002', name: 'Đà Nẵng', province: '')],
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 3),
  budget: 10000000,
);

Future<void> _pump(WidgetTester tester, AppState state, PlanningScreen screen, {_FakePlanner? planner}) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [plannerRepositoryProvider.overrideWithValue(planner ?? _FakePlanner())],
      child: AppScope(state: state, child: MaterialApp(theme: AppTheme.light(), home: screen)),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  test('TASK-084 TC-12 · không có chuyến máy chủ thì không dựng được màn chờ', () {
    expect(() => PlanningScreen(draft: _draft()), throwsAssertionError);
    final job = PlanningJob(draft: _draft(), trip: AppState().previewTrip(_draft()));
    expect(() => PlanningScreen(draft: _draft(), existingJob: job), throwsAssertionError);
  });

  testWidgets('TASK-084 TC-10 · máy chủ còn running 10 giây: chưa báo sẵn sàng, không thêm chuyến', (tester) async {
    final state = AppState();
    await _pump(
      tester,
      state,
      PlanningScreen(draft: _draft(), serverTripId: '01900000-0000-7000-8000-0000000b0001'),
      planner: _FakePlanner(runningGets: 5),
    );

    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.textContaining('phương án cho bạn'), findsNothing, reason: 'giây ${(i + 1) * 2}');
      expect(state.isPlanning, isTrue);
    }
    expect(state.trips, isEmpty);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Có 3 phương án cho bạn'), findsOneWidget);
    expect(state.trips, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('có serverTripId: lượt thật chạy (isPlanning) nhưng không tạo chuyến cục bộ', (tester) async {
    final state = AppState();
    await _pump(tester, state, PlanningScreen(draft: _draft(), serverTripId: '01900000-0000-7000-8000-0000000b0001'));

    expect(state.trips, isEmpty);
    expect(state.isPlanning, isTrue);
    expect(find.text(L10n.planning), findsWidgets);
    expect(find.text('Đà Nẵng'), findsOneWidget);

    // Lần hỏi đầu sau 2 giây thấy lượt xong: kết quả chờ chọn, vẫn không có chuyến cục bộ.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(state.isPlanning, isFalse);
    expect(state.results, isNotNull);
    expect(state.results!.jobId, 'job-1');
    expect(state.trips, isEmpty);
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpWidget(const SizedBox());
  });
}
