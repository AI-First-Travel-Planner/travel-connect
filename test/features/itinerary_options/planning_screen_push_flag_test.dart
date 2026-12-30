// TASK-152 · TC-T152-11, 13: màn chờ báo mình đang ở trên cùng để app bỏ thông báo "phương án đã xong".

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/push_device/state/push_banner_controller.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';

const _tripId = '01900000-0000-7000-8000-0000000b0001';

/// Lượt tạo chạy mãi: màn chờ không tự chuyển sang màn chọn phương án.
class _RunningPlanner implements PlannerRepository {
  static const _job = PlanJob(id: 'job-1', tripId: _tripId, kind: PlanJobKind.initial, status: PlanJobStatus.running);

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async => const Ok(_job);

  @override
  Future<Result<PlanJob>> get(String jobId) async => const Ok(_job);
}

void main() {
  testWidgets('đang hiện, bị che, hiện lại, quá giờ chờ rồi đóng', (tester) async {
    tester.view.physicalSize = const Size(1200, 2700);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    var now = DateTime(2026, 12, 30);
    final container = ProviderContainer(overrides: [
      plannerRepositoryProvider.overrideWithValue(_RunningPlanner()),
      planPollConfigProvider.overrideWithValue(PlanPollConfig(now: () => now)),
    ]);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: AppScope(
        state: AppState(),
        child: MaterialApp(navigatorKey: navigator, theme: AppTheme.light(), home: const SizedBox()),
      ),
    ));
    final planning = container.read(planningPresenceProvider);
    expect(planning.showing, isFalse);

    Future<void> push(Widget screen) async {
      navigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => screen));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> pop() async {
      navigator.currentState!.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
    }

    final draft = TripDraft(
      destinations: const [Destination(id: '01900000-0000-7000-8000-000000000002', name: 'Đà Nẵng', province: '')],
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 3),
      budget: 10000000,
    );
    await push(PlanningScreen(draft: draft, serverTripId: _tripId));
    expect(tester.takeException(), isNull);
    expect(planning.showing, isTrue);

    await push(const Scaffold());
    expect(planning.showing, isFalse);

    await pop();
    expect(planning.showing, isTrue);

    // Quá giờ chờ thì màn dừng hỏi máy chủ, không tự báo nữa (TC-T152-18).
    now = now.add(const Duration(seconds: 90));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.byType(PlanningScreen), findsOneWidget);
    expect(planning.showing, isFalse);

    await pop();
    expect(find.byType(PlanningScreen), findsNothing);
    expect(tester.takeException(), isNull);
    expect(planning.showing, isFalse);
    // Lượt tạo còn hỏi máy chủ theo giờ: đóng trước khi test kiểm timer.
    container.dispose();
  });
}
