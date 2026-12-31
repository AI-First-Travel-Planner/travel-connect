import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
// Widget test các luồng lịch trình: màn lịch từng ngày, Chi tiêu/Kỷ niệm/Ghi chú,
// danh sách chuyến đi, so sánh phương án và xem chi tiết phương án.

import 'package:flutter/material.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/shared/activity_extras/state/activity_extras_provider.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_extras_lookup.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import 'support/auth_mocks.dart';
import 'support/fake_trip_members_repository.dart';
import 'support/legacy_trip_overrides.dart';
import 'support/sample_plan.dart';

void _test(String description, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(2400, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Widget _host(Widget child, {AppState? state}) => appRoot(
  remoteOverrides,
  child: withLegacyTrips(
    AppScope(
      state: state ?? AppState(),
      child: MaterialApp(theme: AppTheme.light(), home: child),
    ),
  ),
);

/// Máy chủ giả cho job đã xong: trả đúng [options] kèm mã phương án, lượt mới thì đang chạy.
class _ServerJob implements PlannerRepository, PlanOptionsRepository {
  _ServerJob(List<PlanOption> source)
    : options = [
        for (final (i, o) in source.indexed)
          PlanOption(
            name: o.name,
            summary: o.summary,
            estimatedCost: o.estimatedCost,
            who: o.who,
            days: o.days,
            overBudget: o.overBudget,
            missing: o.missing,
            serverId: 'o-$i',
            jobId: 'job-1',
            rank: i + 1,
          ),
      ];

  final List<PlanOption> options;

  PlanJob get _job => const PlanJob(id: 'job-2', tripId: 'trip-1', kind: PlanJobKind.initial, status: PlanJobStatus.running);

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async => Ok(_job);

  @override
  Future<Result<PlanJob>> get(String jobId) async => Ok(_job);

  @override
  Future<Result<List<PlanOption>>> list(String jobId) async => Ok(options);

  @override
  Future<Result<void>> report({
    required String jobId,
    required String optionId,
    required String? reason,
    required String idempotencyKey,
  }) async => const Ok(null);

  @override
  Future<Result<void>> select({
    required String tripId,
    required String jobId,
    required String optionId,
    required String idempotencyKey,
  }) async => const Ok(null);
}

/// Lịch đã lưu mà RD-63 đọc sau khi chọn: chưa có ngày nào.
class _Itineraries implements ItineraryRepository {
  @override
  Future<Result<Itinerary>> load(String tripId) async => Ok(Itinerary(tripId: tripId, version: 1, days: const []));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

/// RD-62 chỉ chạy lượt máy chủ (TASK-085): job có chuyến máy chủ, repository giả.
Future<void> _pumpOptions(WidgetTester tester, AppState state, PlanningJob job) async {
  final server = _ServerJob(job.options);
  await tester.pumpWidget(
    appRoot(
      [
        plannerRepositoryProvider.overrideWithValue(server),
        planOptionsRepositoryProvider.overrideWithValue(server),
        itineraryRepositoryProvider.overrideWithValue(_Itineraries()),
        activityExtrasLookupProvider.overrideWithValue(ItineraryExtrasLookup(_Itineraries())),
      ],
      child: AppScope(
        state: state,
        child: MaterialApp(theme: AppTheme.light(), home: OptionsScreen(job: job)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Phần sửa lịch tại chỗ còn ở `DayPlanView`; RD-63e của máy chủ thì khoá sửa (BUG-024).
Widget _planView(PlanningJob job) {
  final option = job.options.first;
  return Scaffold(
    body: DayPlanView(
      days: option.days,
      city: job.trip.destinations.first.name,
      title: job.trip.title,
      planName: option.name,
      start: job.trip.start,
      people: job.trip.people ?? 1,
      saved: false,
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().length == 1) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

Trip _tripWithPlan(AppState state, {DateTime? start, int days = 2, int? budget}) {
  final day0 = start ?? DateTime(2026, 12, 20);
  final trip = state.addTrip(
    TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
      start: day0,
      end: day0.add(Duration(days: days - 1)),
      budget: budget,
      people: 2,
    ),
  );
  final option = samplePlan(
    TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
      start: day0,
      end: day0.add(Duration(days: days - 1)),
      people: 2,
    ),
  ).first;
  state.savePlan(trip, option);
  return trip;
}

PlanningJob _jobWithOptions(AppState state, {int? budget, String? serverTripId, String? jobId}) {
  final draft = TripDraft(
    destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
    start: DateTime(2026, 12, 20),
    end: DateTime(2026, 12, 21),
    budget: budget,
    people: 2,
  );
  final trip = state.addTrip(draft);
  final job = PlanningJob(draft: draft, trip: trip, serverTripId: serverTripId, jobId: jobId)
    ..options = samplePlan(draft)
    ..done = true;
  state.results = job;
  return job;
}

void main() {
  test('xoá đúng lượt đang chạy và giữ chuyến chờ chọn khác', () {
    final state = AppState();
    final ready = _jobWithOptions(state);
    final draft = TripDraft();
    final running = PlanningJob(draft: draft, trip: state.addTrip(draft));
    state.running = running;
    final source = AppTripSource.of(state);
    final rows = source.snapshot();
    expect(rows.first.scheduleStatus, ScheduleStatus.optionsReady);
    expect(source.preview(rows.last.id)?.planningInProgress, isTrue);
    expect(source.remove(rows.last.id), isTrue);
    expect(state.running, isNull);
    expect(state.results, same(ready));
    expect(state.trips.single, same(ready.trip));
  });
  for (final dev in [false, true]) {
    _test('RD-11 qua Trang chủ, sửa và xoá cùng chuyến (dev: $dev)', (tester) async {
      await tester.pumpWidget(
        appRoot(
          dev ? devOverrides : remoteOverrides,
          child: withLegacyTrips(
            TravelConnectApp(authRepository: MockAuthRepository(), launch: LaunchStore(onboarded: true, signedIn: true)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final state = AppScope.read(tester.element(find.byType(HomeScreen)));
      final trip = _tripWithPlan(state);
      final source = AppTripSource.of(state);
      final uuid = source.snapshot().single.id;
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip(L10n.homeSeeTrips));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(uuid)), findsOneWidget);
      await _tap(tester, find.descendant(of: find.byKey(ValueKey(uuid)), matching: find.text(trip.title)));
      // TASK-051 AC-10 (Sang chốt Type B 23/12): chuyến có ngày đi mở RD-63 đọc từ máy chủ, không dùng AppState.
      final opened = tester.widget<ItineraryScreen>(find.byType(ItineraryScreen));
      expect(opened.trip, isNull);
      expect(opened.serverTripId, uuid);
      expect(opened.localTrip, same(trip), reason: 'chỉ để nút Thông tin chuyến mở RD-31 của chuyến');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      state.updateTrip(
        trip,
        TripDraft(
          destinations: const [Destination(name: 'Huế', province: 'Huế')],
        ),
      );
      await tester.pumpAndSettle();
      expect(source.snapshot().single.id, uuid);
      expect(find.text('Huế'), findsOneWidget);
      await _tap(
        tester,
        find.descendant(of: find.byKey(ValueKey(uuid)), matching: find.byIcon(Icons.more_vert)),
      );
      await _tap(tester, find.text('Xoá chuyến đi'));
      await _tap(tester, find.widgetWithText(AppButton, 'Xoá'));
      expect(state.trips, isEmpty);
      expect(find.byKey(ValueKey(uuid)), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(L10n.homeMyTrips), findsNothing);
    });
  }
  _test('RD-11: mất mạng, lỗi, thử lại và rỗng ở 130%', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    await tester.pumpWidget(
      appRoot(
        remoteOverrides,
        child: withLegacyTrips(
          AppScope(
            state: AppState(),
            child: MaterialApp(
              home: MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
                child: const TripsScreen(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(TripsScreen)), listen: false);
    for (final mode in [MockScenario.offline, MockScenario.error, MockScenario.empty]) {
      container.read(mockScenarioProvider.notifier).select(mode);
      await tester.pumpAndSettle();
      if (mode == MockScenario.empty) {
        expect(find.text(L10n.tripsEmpty), findsOneWidget);
        expect(find.text(L10n.homePlan), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
      } else {
        expect(
          find.textContaining(mode == MockScenario.offline ? 'Không có kết nối mạng' : 'Đã có lỗi xảy ra'),
          findsOneWidget,
        );
        await _tap(tester, find.text('Thử lại'));
      }
      expect(tester.takeException(), isNull);
    }
  });
  _test('RD-11: chờ duyệt, vai trò người xem và nhãn lịch', (tester) async {
    final rows = [
      const TripSummary(
        id: 'pending',
        membership: TripMembership(status: MembershipStatus.pendingApproval, ownerDisplayName: 'Minh'),
      ),
      for (final status in ScheduleStatus.values)
        TripSummary(
          id: status.name,
          title: status.name,
          phase: TripPhase.upcoming,
          scheduleStatus: status,
          myRole: TripRole.viewer,
          membership: const TripMembership(status: MembershipStatus.active),
          startDate: '2027-01-10',
          endDate: '2027-01-12',
          calendarDays: 3,
        ),
    ];
    await tester.pumpWidget(
      appRoot(
        [
          tripManageRepositoryProvider.overrideWith((ref, source) => FakeTripManageRepository(seed: rows)),
          tripMembersRepositoryProvider.overrideWithValue(FakeTripMembersRepository()),
        ],
        child: AppScope(
          state: AppState(),
          child: const MaterialApp(home: TripsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chờ Minh đồng ý'), findsOneWidget);
    expect(find.text('Có 3 phương án, chọn một'), findsOneWidget);
    expect(find.text('Người đi'), findsNothing);
    await _tap(tester, find.byIcon(Icons.more_vert).first);
    expect(find.text('Rời chuyến đi'), findsOneWidget);
    expect(find.text('Xoá chuyến đi'), findsNothing);
    await _tap(tester, find.text('Rời chuyến đi'));
    await _tap(tester, find.text('Huỷ'));
    await tester.drag(find.byType(ListView), const Offset(0, -520));
    await tester.pumpAndSettle();
    expect(find.text('10/01 – 12/01/2027'), findsOneWidget);
    expect(find.text('Lịch trình chưa khớp'), findsOneWidget);
  });

  _test('RD-11: bản dev có ba nhóm và xem trước xoá', (tester) async {
    // Future của asset từ ca trước gắn với đồng hồ giả đã kết thúc.
    rootBundle.evict('assets/fixtures/trip/trips_user_a.json');
    tester.view.physicalSize = const Size(1080, 1920);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      appRoot(
        devOverrides,
        child: withLegacyTrips(
          AppScope(
            state: AppState(),
            child: MaterialApp(theme: AppTheme.light(), home: const TripsScreen()),
          ),
          fixtures: true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 310));
    expect(find.byType(Skeleton), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Ngày 2/3'), findsOneWidget);
    expect(find.text('12:00 Quán Bà Dưỡng'), findsOneWidget);
    expect(find.byTooltip('Lên lịch chuyến mới'), findsOneWidget);
    await _tap(tester, find.byIcon(Icons.more_vert).first);
    await _tap(tester, find.text('Xoá chuyến đi'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(find.text('Xoá chuyến Đà Nẵng · Hội An?'), findsOneWidget);
    expect(find.textContaining('Cả nhóm 2 người khác'), findsOneWidget);
    await _tap(tester, find.text('Huỷ'));
    expect(find.text('Đà Nẵng · Hội An'), findsOneWidget);
    await _tap(tester, find.text('Đà Nẵng · Hội An'));
    expect(find.byType(ItineraryScreen), findsOneWidget);
    expect(find.byIcon(Icons.tune), findsNothing);
    // TASK-051 FR-T051-2 (Sang chốt Type B 23/12): màn summary không còn là khung "chưa xác định" mà đọc lịch từ máy chủ.
    expect(tester.widget<ItineraryScreen>(find.byType(ItineraryScreen)).serverTripId, isNotNull);
  });

  group('Lịch trình đã lưu (RD-63)', () {
    _test('chuyến chưa có lịch: báo trống và mở được Thông tin chuyến', (tester) async {
      final state = AppState();
      final trip = state.addTrip(TripDraft(destinations: const [Destination(name: 'Huế', province: 'Huế')]));
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      expect(find.text(L10n.tripIdle), findsOneWidget);
      await _tap(tester, find.text(L10n.infoTripInfo));
      expect(find.text(L10n.budgetWholeTrip), findsOneWidget);
    });

    _test('có lịch: hiện ngày và đổi được sang các tab Chi tiêu, Kỷ niệm, Ghi chú', (tester) async {
      final state = AppState();
      final trip = _tripWithPlan(state);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      expect(find.byType(DayPlanView), findsOneWidget);
      expect(find.text(L10n.tabsItinerary), findsOneWidget);

      Future<void> reopen(String tab) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
        await _tap(tester, find.text(tab));
      }

      await _tap(tester, find.text(L10n.tabsSpend));
      expect(find.text('Đã chi (ước tính)'), findsOneWidget);
      expect(find.text('Chưa có ngân sách cho chuyến này'), findsOneWidget);

      await reopen(L10n.tabsMemory);
      expect(find.text('Thêm ảnh cho chuyến đi'), findsOneWidget);
      await _tap(tester, find.byTooltip('Chụp ảnh'));
      expect(find.textContaining('cần quyền camera'), findsOneWidget);

      await reopen(L10n.tabsNotes);
      expect(find.text('Chưa có ghi chú nào'), findsOneWidget);

      // Ghi chú thường.
      await tester.enterText(find.byType(TextField), 'Mua quà ở phố cổ');
      await tester.pumpAndSettle();
      await _tap(tester, find.byIcon(Icons.send));
      expect(find.text('Ghi chú'), findsOneWidget);
      expect(find.text('Mua quà ở phố cổ'), findsOneWidget);

      // Việc cần làm: bật chế độ rồi thêm, rồi đánh dấu xong.
      await _tap(tester, find.byIcon(Icons.checklist));
      await tester.enterText(find.byType(TextField), 'Đổi tiền');
      await tester.pumpAndSettle();
      await _tap(tester, find.byIcon(Icons.send));
      expect(find.textContaining('Việc cần làm'), findsOneWidget);
      await _tap(tester, find.text('Đổi tiền'));
      expect(find.textContaining('Xong 1/1'), findsOneWidget);
    });

    _test('chi tiêu có ngân sách thấp: cảnh báo hết ngân sách', (tester) async {
      final state = AppState();
      final trip = _tripWithPlan(state, budget: 1000);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));

      await _tap(tester, find.text(L10n.tabsSpend));
      expect(find.textContaining('Đã hết ngân sách'), findsOneWidget);
      expect(find.text('Đã dùng hết ngân sách của chuyến đi.'), findsOneWidget);
    });
  });

  group('Danh sách chuyến đi (RD-11)', () {
    _test('chưa có chuyến: hướng dẫn tạo và mở form', (tester) async {
      await tester.pumpWidget(_host(const TripsScreen()));
      await tester.pumpAndSettle();
      expect(find.text(L10n.tripsEmpty), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);

      await _tap(tester, find.text(L10n.tripsFillManually));
      expect(find.text(L10n.budgetWholeTrip), findsOneWidget);
    });

    _test('nhóm Đang đi, Sắp đi, Đã đi theo ngày và mở được chuyến', (tester) async {
      final state = AppState();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      _tripWithPlan(state, start: today);
      _tripWithPlan(state, start: today.add(const Duration(days: 5)));
      _tripWithPlan(state, start: today.subtract(const Duration(days: 10)));

      await tester.pumpWidget(_host(const TripsScreen(), state: state));
      await tester.pumpAndSettle();
      expect(find.text(L10n.tripsGoing), findsOneWidget);
      // Sang chốt 31/12/2026 (BUG-060): vé có ô "Tình trạng", nên chữ có ở tiêu đề nhóm và trên vé.
      expect(find.text(L10n.tripsNext), findsNWidgets(2));
      expect(find.text(L10n.tripsPast), findsNWidgets(2));
      expect(find.byType(FloatingActionButton), findsOneWidget);

      await _tap(tester, find.text('Hội An').first);
      expect(find.byType(ItineraryScreen), findsOneWidget);
    });

    _test('menu chuyến: xoá sau khi xác nhận', (tester) async {
      final state = AppState();
      _tripWithPlan(state);
      // Cố định "hôm nay" trước ngày bắt đầu 20/12/2026 để chuyến luôn ở nhóm Sắp đi (BUG-001).
      await tester.pumpWidget(_host(TripsScreen(today: DateTime(2026, 12, 10)), state: state));
      await tester.pumpAndSettle();

      await _tap(tester, find.byIcon(Icons.more_vert));
      await _tap(tester, find.text('Xoá chuyến đi'));
      expect(find.textContaining('Xoá chuyến'), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, 'Xoá').last);
      expect(state.trips, isEmpty);
      expect(find.text(L10n.tripsEmpty), findsOneWidget);
    });

    _test('nút tạo mới mở tấm chọn cách tạo', (tester) async {
      final state = AppState();
      _tripWithPlan(state);
      await tester.pumpWidget(_host(const TripsScreen(), state: state));
      await tester.pumpAndSettle();

      await _tap(tester, find.byType(FloatingActionButton));
      expect(find.text(L10n.tellAi), findsOneWidget);
      expect(find.text(L10n.fillInfo), findsOneWidget);
      await _tap(tester, find.text(L10n.fillInfo));
      expect(find.text(L10n.budgetWholeTrip), findsOneWidget);
    });
  });

  group('So sánh phương án (RD-62)', () {
    _test('chọn phương án: xác nhận rồi lưu lịch trình', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state, serverTripId: 'trip-1', jobId: 'job-1');
      await _pumpOptions(tester, state, job);

      expect(find.text(L10n.optionsQuestion), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.optionsChoose).first);
      expect(find.textContaining(L10n.optionsPickTitle), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.optionsChoose).last);
      expect(job.trip.hasPlan, isTrue);
      expect(find.text(L10n.optionsSaved), findsOneWidget);
    });

    _test('mở phương án khác rồi xem chi tiết', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state, serverTripId: 'trip-1', jobId: 'job-1');
      await _pumpOptions(tester, state, job);

      // Phương án thứ hai chưa mở: chạm để mở.
      await _tap(tester, find.text(job.options[1].name));
      await _tap(tester, find.widgetWithText(AppButton, L10n.optionsViewDay).first);
      expect(find.byType(DetailScreen), findsOneWidget);
    });

    _test('báo phương án không phù hợp: gửi xong báo đã nhận', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state, serverTripId: 'trip-1', jobId: 'job-1');
      await _pumpOptions(tester, state, job);

      await _tap(tester, find.byIcon(Icons.flag_outlined).first);
      expect(find.text(L10n.optionsFlag), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, L10n.optionsFlagSend));
      expect(find.text(L10n.optionsFlagSent), findsOneWidget);
    });

    _test('lên lịch lại: hỏi lại rồi mở màn chờ', (tester) async {
      final state = AppState();
      // TASK-084: màn chờ chỉ chạy lượt thật, nên job có chuyến máy chủ và repository giả.
      final job = _jobWithOptions(state, serverTripId: 'trip-1', jobId: 'job-1');
      await _pumpOptions(tester, state, job);

      await _tap(tester, find.text(L10n.optionsRedo));
      expect(find.text('Lên lịch lại?'), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.widgetWithText(AppButton, L10n.redo)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(L10n.planning), findsWidgets);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('Lịch từng ngày của phương án', () {
    _test('đổi ngày, thêm ngày và thêm hoạt động', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      await tester.pumpWidget(_host(_planView(job), state: state));

      expect(find.text(L10n.chooseThisPlan), findsOneWidget);

      // Chuyển sang ngày 2 bằng chip ngày.
      await _tap(tester, find.text('${L10n.dayN} 2').first);
      expect(find.text('${L10n.dayN} 2'), findsWidgets);

      // Menu ngày: thêm một ngày mới ngay sau ngày đang xem.
      await _tap(tester, find.byIcon(Icons.more_vert).last);
      await _tap(tester, find.text(L10n.addDayAfter));
      await _tap(tester, find.text('${L10n.dayN} 3').first);

      // Ngày mới chưa có hoạt động: thêm một hoạt động từ gợi ý.
      expect(find.text(L10n.emptyDay), findsOneWidget);
      await _tap(tester, find.textContaining(L10n.addActivity).first);
      expect(find.text('Cà phê ven sông'), findsOneWidget);
      await _tap(tester, find.text('Cà phê ven sông'));
      expect(find.text('Cà phê ven sông'), findsOneWidget);
    });

    _test('sửa điểm dừng: ghim, đổi giờ, xoá', (tester) async {
      final state = AppState();
      final job = _jobWithOptions(state);
      await tester.pumpWidget(_host(_planView(job), state: state));

      final stopName = job.options.first.days.first.stops.first.name;
      await _tap(tester, find.text(stopName).first);
      expect(find.text(L10n.startTime), findsOneWidget);

      await _tap(tester, find.byIcon(Icons.push_pin));
      // TASK-052: chip "Thêm ngày" của trang cũng có Icons.add; tìm đúng nút tăng giờ bắt đầu trong tấm sửa.
      await _tap(tester, find.byTooltip('Tăng ${L10n.startTime}'));
      await _tap(tester, find.byIcon(Icons.close).last);

      await _tap(tester, find.text(stopName).first);
      await _tap(tester, find.byIcon(Icons.delete_outline).last);
      expect(find.text('Đã xoá'), findsOneWidget);
    });
  });
}
