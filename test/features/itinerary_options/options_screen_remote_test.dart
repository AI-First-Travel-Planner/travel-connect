// TASK-022 · TC-08 → TC-13: RD-62 với phương án đọc từ máy chủ (repository giả).
// Đủ 4 trạng thái của rule 04: đang tải, lỗi (có Thử lại), mất mạng, có dữ liệu; rỗng không xảy ra theo contract.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/activity_extras/state/activity_extras_provider.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_extras_lookup.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/fake_server_itinerary.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _jobId = '01900000-0000-7000-8000-0000000c0001';

PlanOption _option(
  int rank, {
  bool alternative = false,
  List<PlanViolation> violations = const [],
  int cost = 6237000,
}) => PlanOption(
  name: 'Phương án $rank',
  summary: '',
  estimatedCost: cost,
  who: 'cho 3 người',
  days: [
    PlanDay(
      date: DateTime(2026, 12, 1),
      stops: [Stop(id: rank, name: 'Nơi $rank', time: 510, length: 120, kind: StopKind.spot, address: '')],
    ),
  ],
  overBudget: false,
  missing: const [],
  serverId: 'o-$rank',
  jobId: _jobId,
  rank: rank,
  isAlternative: alternative,
  violations: violations,
);

/// Ngày 1 có điểm tham quan và quán ăn trong kho địa điểm, ngày 2 có nơi tự thêm (không `placeId`), ngày 3 trống.
PlanOption _editableOption() {
  Stop stop(int id, String name, int time, StopKind kind, {String? placeId}) =>
      Stop(id: id, name: name, time: time, length: 60, kind: kind, address: '', placeId: placeId);
  return PlanOption(
    name: 'Phương án 1',
    summary: '',
    estimatedCost: 6237000,
    who: 'cho 3 người',
    days: [
      PlanDay(
        date: DateTime(2026, 12, 1),
        stops: [
          stop(1, 'Nơi A', 510, StopKind.spot, placeId: 'p-a'),
          stop(2, 'Quán B', 660, StopKind.eat, placeId: 'p-b'),
        ],
      ),
      PlanDay(date: DateTime(2026, 12, 2), stops: [stop(3, 'Nơi C', 540, StopKind.spot)]),
      PlanDay(date: DateTime(2026, 12, 3), stops: []),
    ],
    overBudget: false,
    missing: const [],
    serverId: 'o-1',
    jobId: _jobId,
    rank: 1,
  );
}

List<String> _snapshot(List<PlanDay> days) => [
  for (final day in days) day.stops.map((s) => '${s.name} ${s.time} ${s.length} ${s.pinned}').join(' | '),
];

class _FakeOptions implements PlanOptionsRepository {
  final listReplies = <FutureOr<Result<List<PlanOption>>> Function()>[];
  final listIds = <String>[];
  final reports = <({String jobId, String optionId, String? reason, String key})>[];
  final reportReplies = <Result<void> Function()>[];
  final selects = <({String tripId, String jobId, String optionId, String key})>[];
  final selectReplies = <Result<void> Function()>[];

  /// Có thì `select` chờ tới khi hoàn tất (giữ request đang chạy).
  Completer<void>? selectGate;

  @override
  Future<Result<List<PlanOption>>> list(String jobId) async {
    listIds.add(jobId);
    return listReplies.removeAt(0)();
  }

  @override
  Future<Result<void>> report({
    required String jobId,
    required String optionId,
    required String? reason,
    required String idempotencyKey,
  }) async {
    reports.add((jobId: jobId, optionId: optionId, reason: reason, key: idempotencyKey));
    return reportReplies.isEmpty ? const Ok(null) : reportReplies.removeAt(0)();
  }

  @override
  Future<Result<void>> select({
    required String tripId,
    required String jobId,
    required String optionId,
    required String idempotencyKey,
  }) async {
    selects.add((tripId: tripId, jobId: jobId, optionId: optionId, key: idempotencyKey));
    await selectGate?.future;
    return selectReplies.isEmpty ? const Ok(null) : selectReplies.removeAt(0)();
  }
}

/// Lịch đã lưu cho RD-63 nhánh server mở sau khi chọn (TASK-051): chỉ cần biết `load` được gọi với `tripId` nào.
class _Itineraries implements ItineraryRepository {
  final loads = <String>[];

  /// Câu trả lời xếp sẵn; hết thì trả lịch một ngày trống.
  final replies = <Result<Itinerary>>[];

  /// Có thì `load` chờ tới khi hoàn tất, như mạng nghẽn.
  Completer<void>? gate;

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads.add(tripId);
    await gate?.future;
    if (replies.isNotEmpty) return replies.removeAt(0);
    return Ok(
      Itinerary(
        tripId: tripId,
        version: 1,
        days: [
          ItineraryDay(date: DateTime(2026, 12, 1), dayIndex: 1, destinationId: 'd-1', activities: const [], legs: const []),
        ],
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

TripDraft _draft() => TripDraft(
  destinations: const [Destination(id: '01900000-0000-7000-8000-000000000002', name: 'Đà Nẵng', province: '')],
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 3),
  budget: 10000000,
);

class _Rig {
  _Rig(this.tester);

  final WidgetTester tester;
  final repo = _FakeOptions();
  final itineraries = _Itineraries();
  final navigator = FakeCommunityNavigator();
  final state = AppState();
  final navigatorKey = GlobalKey<NavigatorState>();
  late final PlanningJob job;

  Future<void> open() async {
    tester.view.physicalSize = const Size(2400, 3200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    job = PlanningJob(
      draft: _draft(),
      trip: state.previewTrip(_draft()),
      serverTripId: _tripId,
      jobId: _jobId,
    )
      ..done = true
      ..optionCount = 3;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          planOptionsRepositoryProvider.overrideWithValue(repo),
          itineraryRepositoryProvider.overrideWithValue(itineraries),
          activityExtrasLookupProvider.overrideWithValue(ItineraryExtrasLookup(itineraries)),
          communityNavigatorProvider.overrideWithValue(navigator),
          tripManageRepositoryProvider.overrideWith((ref, source) => FakeTripManageRepository(seed: const [])),
        ],
        child: AppScope(
          state: state,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: Text('TRANG CHỦ')),
          ),
        ),
      ),
    );
    navigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => OptionsScreen(job: job)));
    await settle();
  }

  /// Không dùng `pumpAndSettle`: khung xương lấp lánh không dừng.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> choose(int index) async {
    await tester.tap(_chooseButtons().at(index));
    await settle();
  }

  /// "Xem chi tiết" thẻ đang mở ⇒ RD-63e.
  Future<void> openDetail() async {
    await tester.tap(find.text(L10n.optionsViewDay).first);
    await settle();
    expect(find.byType(DetailScreen), findsOneWidget);
  }

  Future<void> tap(Finder finder) async {
    await tester.tap(finder);
    await settle();
  }

  /// "Chọn lịch này" ở RD-63e rồi đồng ý ở hộp hỏi lại.
  Future<void> chooseFromDetail() async {
    await tester.tap(find.text(L10n.chooseThisPlan));
    await settle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
    await settle();
  }

  /// RD-62 và RD-63e đã đóng hẳn, không chỉ bị màn mới che: finder mặc định bỏ qua route bên dưới.
  Future<void> expectPlanRoutesClosedThenBackHome() async {
    expect(find.byType(DetailScreen, skipOffstage: false), findsNothing);
    expect(find.byType(OptionsScreen, skipOffstage: false), findsNothing);
    await tester.binding.handlePopRoute();
    await settle();
    expect(find.text('TRANG CHỦ'), findsOneWidget);
  }

  /// Nút hoặc cử chỉ quay lại của máy.
  Future<void> systemBack() async {
    await tester.binding.handlePopRoute();
    await settle();
  }

  /// Chờ snackbar tự tắt: nó nằm đè lên chân màn RD-63e.
  Future<void> dismissSnackBar() async {
    await tester.pump(const Duration(seconds: 5));
    await settle();
  }
}

Finder _chooseButtons() => find.text(L10n.optionsChoose);

void main() {
  testWidgets('TC-08 (a): đang tải hiện khung xương; có dữ liệu thì đủ số thẻ thật, thẻ đầu mở', (tester) async {
    final rig = _Rig(tester);
    final gate = Completer<Result<List<PlanOption>>>();
    rig.repo.listReplies.add(() => gate.future);
    await rig.open();

    expect(find.byType(Skeleton), findsOneWidget);
    expect(rig.repo.listIds, [_jobId]);

    gate.complete(Ok([_option(1), _option(2), _option(3)]));
    await rig.settle();

    expect(find.byType(Skeleton), findsNothing);
    expect(find.text('Phương án 1'), findsOneWidget);
    expect(find.text('Phương án 3'), findsOneWidget);
    expect(find.textContaining('${L10n.optionsEstimate} ${money(6237000)} cho 3 người'), findsNWidgets(3));
    expect(find.text('3 phương án cho ${rig.job.trip.title}'), findsOneWidget);
    expect(rig.job.options, hasLength(3), reason: '"Xem chi tiết" và savePlan đọc phương án từ job');
    expect(_chooseButtons(), findsOneWidget, reason: 'chỉ thẻ đầu mở sẵn');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-08 (b): lỗi máy chủ → thông báo + Thử lại gọi lại cùng jobId', (tester) async {
    final rig = _Rig(tester);
    rig.repo.listReplies
      ..add(() => const Err(ServerFailure()))
      ..add(() => Ok([_option(1)]));
    await rig.open();

    expect(find.text(L10n.retry), findsOneWidget);
    await tester.tap(find.text(L10n.retry));
    await rig.settle();

    expect(rig.repo.listIds, [_jobId, _jobId]);
    expect(find.text('Phương án 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-08 (c): mất mạng → câu mất mạng + Thử lại', (tester) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(() => const Err(OfflineFailure()));
    await rig.open();

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.text(L10n.retry), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-09: phương án thay thế 2 vi phạm → nhãn, số chỗ, từng dòng vi phạm, tiêu đề Lịch gần nhất', (
    tester,
  ) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(
      () => Ok([
        _option(
          1,
          alternative: true,
          violations: const [
            PlanViolation(type: PlanViolationType.outsideOpeningHours, dayIndex: 2, placeName: 'Bảo tàng Chăm'),
            PlanViolation(type: PlanViolationType.timeOverlap, dayIndex: 1, placeName: 'Chợ Hàn'),
          ],
        ),
      ]),
    );
    await rig.open();

    expect(find.text(L10n.optionsAlternativeTitle), findsOneWidget);
    expect(find.text(L10n.optionsAlternativeSub), findsOneWidget);
    expect(find.text(L10n.optionsAlternativeLabel), findsOneWidget);
    expect(find.text(L10n.optionsViolationCount(2)), findsOneWidget);
    expect(find.textContaining('Ngày 2: Bảo tàng Chăm'), findsOneWidget);
    expect(find.textContaining('Ngày 1: Chợ Hàn'), findsOneWidget);

    await rig.choose(0);
    expect(find.text(L10n.optionsPickAlternativeBody), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-10: báo không lý do → reason null, có key; cờ tắt, đọc Đã báo phương án này', (tester) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
    await rig.open();

    await tester.tap(find.byTooltip(L10n.optionsFlagTooltip).first);
    await rig.settle();
    await tester.tap(find.text(L10n.optionsFlagSend));
    await rig.settle();

    final sent = rig.repo.reports.single;
    expect(sent.jobId, _jobId);
    expect(sent.optionId, 'o-1');
    expect(sent.reason, isNull);
    expect(sent.key, isNotEmpty);
    expect(find.text(L10n.optionsFlagSent), findsOneWidget);
    expect(find.byTooltip(L10n.optionsFlagDone), findsOneWidget);
    // Sang chốt 23/12: thẻ thu không có cờ (RD-62 theo artboard, journal 2026-12-23-rd-62-so-sanh-theo-artboard.md).
    expect(find.byTooltip(L10n.optionsFlagTooltip), findsNothing, reason: 'phương án 2 đang thu, không hiện cờ');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-11: chọn → lỗi mạng → chọn lại → 201: cùng key, savePlan một lần, mở RD-63, snackbar', (tester) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(() => Ok([_option(1), _option(2), _option(3)]));
    rig.repo.selectReplies
      ..add(() => const Err(OfflineFailure()))
      ..add(() => const Ok(null));
    await rig.open();

    for (var attempt = 0; attempt < 2; attempt++) {
      await tester.tap(_chooseButtons());
      await rig.settle();
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
      await rig.settle();
    }

    expect(rig.repo.selects, hasLength(2));
    expect(rig.repo.selects.map((s) => s.key).toSet(), hasLength(1));
    expect(rig.repo.selects.first.tripId, _tripId);
    expect(rig.repo.selects.first.optionId, 'o-1');
    expect(find.byType(ItineraryScreen), findsOneWidget);
    expect(find.byType(OptionsScreen), findsNothing);
    expect(find.text(L10n.optionsSaved), findsOneWidget);
    expect(rig.job.trip.days.single.stops.single.name, 'Nơi 1', reason: 'chép phương án vào chuyến trên máy (Q3)');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TASK-051 TC-12: chọn → Ok → RD-63 nhánh server đọc đúng tripId; AppState.results về null', (tester) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(() => Ok([_option(1), _option(2), _option(3)]));
    rig.repo.selectReplies.add(() => const Ok(null));
    await rig.open();
    rig.state.results = rig.job;

    await tester.tap(_chooseButtons().first);
    await rig.settle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
    await rig.settle();

    final screen = tester.widget<ItineraryScreen>(find.byType(ItineraryScreen));
    expect(screen.trip, isNull, reason: 'không mở lịch dựng từ AppState');
    expect(screen.serverTripId, _tripId);
    expect(screen.localTrip, same(rig.job.trip), reason: 'chỉ để nút Thông tin chuyến mở RD-31 của chuyến');
    expect(rig.itineraries.loads, [_tripId, _tripId], reason: 'một lần trước hộp hỏi lại, một lần khi mở RD-63');
    expect(rig.state.results, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-12: chọn gặp 410 → messageVi, tắt Chọn và cờ; Mở lại chuyến mở RD-11', (tester) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
    rig.repo.selectReplies.add(
      () => const Err(ApiFailure(code: 'PLANNER_OPTIONS_DISCARDED', messageVi: 'Các phương án này không còn.')),
    );
    await rig.open();

    await tester.tap(_chooseButtons());
    await rig.settle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
    await rig.settle();

    expect(find.text('Các phương án này không còn.'), findsOneWidget);
    expect(_chooseButtons(), findsNothing);
    expect(find.byTooltip(L10n.optionsFlagTooltip), findsNothing);
    expect(rig.state.results, isNull, reason: 'không chép phương án nào');

    await tester.tap(find.text(L10n.optionsReopenTrip));
    await rig.settle();
    expect(find.byType(TripsScreen), findsOneWidget);
    expect(find.byType(OptionsScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-13: 2 phương án → dòng phụ và câu hỏi lại theo số thật', (tester) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
    await rig.open();

    expect(find.text('2 phương án cho ${rig.job.trip.title}'), findsOneWidget);
    await tester.tap(_chooseButtons());
    await rig.settle();
    expect(find.text(L10n.optionsPickBodyFor(2)), findsOneWidget);
    expect(L10n.optionsPickBodyFor(2), contains('Phương án còn lại'));
    expect(L10n.optionsPickBodyFor(1), isNot(contains('còn lại')));
    expect(L10n.optionsPickBodyFor(3), L10n.optionsPickBody);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-05/06 trên màn: vượt ngân sách kèm số tiền, ước tính chưa đủ, chưa gồm liên tỉnh, chưa gồm nhóm, tạm tính 1 người', (
    tester,
  ) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(
      () => Ok([
        PlanOption(
          name: 'Phương án 1',
          summary: '',
          estimatedCost: 6237000,
          who: 'Tạm tính 1 người',
          days: const [],
          overBudget: true,
          missing: const ['vé tham quan'],
          serverId: 'o-1',
          jobId: _jobId,
          rank: 1,
          overBudgetVnd: 500000,
          travelerCountAssumed: true,
          excludesIntercity: true,
          incomplete: true,
        ),
      ]),
    );
    await rig.open();

    expect(find.text('${L10n.optionsEstimate} ${money(6237000)} · Tạm tính 1 người'), findsOneWidget);
    expect(find.text('${L10n.optionsOverBudget} ${money(500000)}'), findsOneWidget);
    expect(find.text(L10n.optionsIncomplete), findsOneWidget);
    expect(find.text(L10n.optionsIntercity), findsOneWidget);
    expect(find.text('${L10n.optionsMissing} vé tham quan'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-12 (b): tải phương án gặp 404 PLANNER_JOB_NOT_FOUND → messageVi + Mở lại chuyến, không thẻ nào', (
    tester,
  ) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(
      () => const Err(ApiFailure(code: 'PLANNER_JOB_NOT_FOUND', messageVi: 'Không tìm thấy lượt lên lịch.')),
    );
    await rig.open();

    expect(find.text('Không tìm thấy lượt lên lịch.'), findsOneWidget);
    expect(find.text(L10n.optionsReopenTrip), findsOneWidget);
    expect(find.text(L10n.retry), findsNothing);
    expect(_chooseButtons(), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-12 (c): báo gặp 410 → đóng tấm, messageVi + Mở lại chuyến, tắt Chọn và cờ', (tester) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
    rig.repo.reportReplies.add(
      () => const Err(ApiFailure(code: 'PLANNER_OPTIONS_DISCARDED', messageVi: 'Các phương án này không còn.')),
    );
    await rig.open();

    await tester.tap(find.byTooltip(L10n.optionsFlagTooltip).first);
    await rig.settle();
    await tester.tap(find.text(L10n.optionsFlagSend));
    await rig.settle();

    expect(find.text(L10n.optionsFlagSend), findsNothing, reason: 'tấm báo đã đóng');
    expect(find.text('Các phương án này không còn.'), findsOneWidget);
    expect(find.text(L10n.optionsReopenTrip), findsOneWidget);
    expect(_chooseButtons(), findsNothing);
    expect(find.byTooltip(L10n.optionsFlagTooltip), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('đang gửi Chọn: X và Lên lịch lại bị khoá, không rời màn giữa chừng', (tester) async {
    final rig = _Rig(tester);
    rig.repo.listReplies.add(() => Ok([_option(1)]));
    rig.repo.selectGate = Completer<void>();
    await rig.open();

    await tester.tap(_chooseButtons());
    await rig.settle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
    await rig.settle();
    expect(rig.repo.selects, hasLength(1));

    await tester.tap(find.byTooltip('Đóng, về Trang chủ'));
    await tester.tap(find.text(L10n.optionsRedo));
    await rig.settle();
    expect(find.byType(OptionsScreen), findsOneWidget);

    rig.repo.selectGate!.complete();
    await rig.settle();
    expect(find.byType(ItineraryScreen), findsOneWidget);
    expect(rig.job.trip.days.single.stops.single.name, 'Nơi 1');
    await tester.pumpWidget(const SizedBox());
  });

  // itinerary-api v0.21 §2.6: báo trước nơi sẽ mất ghi chú, ngân sách, dự phòng (journal 2026-12-31-noi-issue-114-115).
  group('TASK-029 · hộp hỏi lại báo nơi sẽ mất ghi chú, ngân sách, dự phòng', () {
    /// Lịch đang có: mỗi tên một hoạt động mang ghi chú, `placeId` là `p-{tên}`.
    Itinerary current(List<String> names, {ItineraryActivity Function(ItineraryActivity)? change}) => Itinerary(
      tripId: _tripId,
      version: 3,
      days: [
        ItineraryDay(
          date: DateTime(2026, 12, 1),
          dayIndex: 1,
          destinationId: 'd-1',
          activities: [
            for (final (i, name) in names.indexed)
              (change ?? (a) => a.copyWith(note: (value: 'Ghi chú')))(serverActivity(name, name, 480 + i * 60, 540 + i * 60)),
          ],
          legs: const [],
        ),
      ],
    );

    PlanOption option(List<Stop> stops) => PlanOption(
      name: 'Phương án 1',
      summary: '',
      estimatedCost: 1,
      who: '',
      days: [PlanDay(date: DateTime(2026, 12, 1), stops: stops)],
      overBudget: false,
      missing: const [],
      serverId: 'o-1',
      jobId: _jobId,
      rank: 1,
    );

    Stop stop(String name, {String? placeId}) =>
        Stop(id: 1, name: name, time: 480, length: 60, kind: StopKind.spot, address: '', placeId: placeId);

    /// Mở hộp hỏi lại của phương án duy nhất.
    Future<_Rig> ask(WidgetTester tester, PlanOption option, Result<Itinerary> reply) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([option]));
      rig.itineraries.replies.add(reply);
      await rig.open();
      await rig.choose(0);
      return rig;
    }

    testWidgets('nơi không có trong phương án thì nêu tên; vẫn chọn được', (tester) async {
      final rig = await ask(tester, option([stop('A', placeId: 'p-A')]), Ok(current(['A', 'Cầu Rồng'])));

      expect(find.textContaining(L10n.optionsExtrasLost(['Cầu Rồng'])), findsOneWidget);
      expect(find.textContaining(L10n.optionsPickBodyFor(1)), findsOneWidget);
      expect(rig.repo.selects, isEmpty);

      await rig.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
      expect(rig.repo.selects, hasLength(1));
      expect(find.byType(ItineraryScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('ngân sách hoặc dự phòng cũng được báo; không có gì thì không báo', (tester) async {
      for (final (change, warned) in <(ItineraryActivity Function(ItineraryActivity), bool)>[
        ((a) => a.copyWith(budgetVnd: (value: 1000)), true),
        ((a) => a.copyWith(backup: (value: serverActivity('z', 'Z', 0, 60).place)), true),
        ((a) => a, false),
      ]) {
        await ask(tester, option([stop('A', placeId: 'p-A')]), Ok(current(['Cầu Rồng'], change: change)));
        expect(find.textContaining('sẽ mất'), warned ? findsOneWidget : findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('nơi tự thêm không có placeId trong phương án: đối chiếu theo tên, không báo nhầm', (tester) async {
      await ask(tester, option([stop('Nhà cô Ba')]), Ok(current(['Nhà cô Ba'])));
      expect(find.text(L10n.optionsPickBodyFor(1)), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('lịch có một nơi hai lần, phương án có một lần: lần thứ hai được báo', (tester) async {
      await ask(tester, option([stop('A', placeId: 'p-A')]), Ok(current(['A', 'A'])));
      expect(find.textContaining(L10n.optionsExtrasLost(['A'])), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('chuyến chưa có lịch (404): hộp như cũ', (tester) async {
      await ask(tester, option([stop('A', placeId: 'p-A')]), const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')));
      expect(find.text(L10n.optionsPickBodyFor(1)), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('không đọc được lịch: nói chưa kiểm tra được, vẫn chọn được', (tester) async {
      final rig = await ask(tester, option([stop('A', placeId: 'p-A')]), const Err(ServerFailure()));
      expect(find.textContaining(L10n.optionsExtrasUnknown), findsOneWidget);
      await rig.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
      expect(rig.repo.selects, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('đọc lịch quá 5 giây: thôi chờ, nói chưa kiểm tra được, vẫn chọn được', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([option([stop('A', placeId: 'p-A')])]));
      final gate = rig.itineraries.gate = Completer<void>();
      await rig.open();
      await rig.choose(0);
      expect(find.byType(Dialog), findsNothing);

      await tester.pump(const Duration(seconds: 5));
      await rig.settle();
      expect(find.textContaining(L10n.optionsExtrasUnknown), findsOneWidget);

      gate.complete();
      await rig.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
      expect(rig.repo.selects, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    test('câu báo: một nơi, nhiều nơi, quá ba nơi', () {
      expect(
        L10n.optionsExtrasLost(['Cầu Rồng']),
        'Ghi chú, ngân sách và nơi dự phòng của Cầu Rồng sẽ mất vì phương án này không có nơi đó.',
      );
      expect(L10n.optionsExtrasLost(['A', 'B']), contains('của A, B sẽ mất vì phương án này không có những nơi đó.'));
      expect(L10n.optionsExtrasLost(['A', 'B', 'C', 'D', 'E']), contains('của A, B, C và 2 nơi khác sẽ mất'));
    });
  });

  group('BUG-024: "Chọn lịch này" ở RD-63e', () {
    testWidgets('lượt máy chủ: gửi selection một lần, 200 mới báo đã lưu và mở lịch trên máy chủ', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
      await rig.open();
      await rig.openDetail();

      await rig.chooseFromDetail();

      expect(rig.repo.selects, hasLength(1));
      expect(rig.repo.selects.single.tripId, _tripId);
      expect(rig.repo.selects.single.jobId, _jobId);
      expect(rig.repo.selects.single.optionId, 'o-1');
      final screen = tester.widget<ItineraryScreen>(find.byType(ItineraryScreen));
      expect(screen.serverTripId, _tripId);
      expect(rig.itineraries.loads, [_tripId, _tripId], reason: 'một lần trước hộp hỏi lại, một lần khi mở RD-63');
      expect(find.text(L10n.optionsSaved), findsOneWidget);
      await rig.expectPlanRoutesClosedThenBackHome();
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('mất mạng: giữ RD-63e, báo mất mạng, không báo đã lưu; chọn lại cùng Idempotency-Key', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
      rig.repo.selectReplies
        ..add(() => const Err(OfflineFailure()))
        ..add(() => const Ok(null));
      await rig.open();
      await rig.openDetail();

      await rig.chooseFromDetail();

      expect(rig.repo.selects, hasLength(1));
      expect(find.byType(DetailScreen), findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(L10n.optionsSaved), findsNothing);
      expect(rig.job.trip.hasPlan, isFalse, reason: 'máy chủ chưa nhận thì không chép phương án');

      await rig.dismissSnackBar();
      await rig.chooseFromDetail();

      expect(rig.repo.selects, hasLength(2));
      expect(rig.repo.selects.map((s) => s.key).toSet(), hasLength(1));
      expect(find.byType(ItineraryScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('đang gửi: nút Chọn lịch này bị khoá, chạm nữa không gửi thêm, chưa báo đã lưu', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_option(1)]));
      rig.repo.selectGate = Completer<void>();
      await rig.open();
      await rig.openDetail();

      await rig.chooseFromDetail();
      expect(rig.repo.selects, hasLength(1));
      expect(find.text(L10n.optionsSaved), findsNothing);

      await tester.tap(find.text(L10n.chooseThisPlan));
      await rig.settle();
      expect(find.byType(Dialog), findsNothing);
      expect(rig.repo.selects, hasLength(1));

      // Rời RD-63e rồi mở lại trong lúc đang gửi: nút vẫn khoá.
      await tester.tap(find.byTooltip(L10n.back));
      await rig.settle();
      await rig.openDetail();
      await tester.tap(find.text(L10n.chooseThisPlan));
      await rig.settle();
      expect(find.byType(Dialog), findsNothing);

      rig.repo.selectGate!.complete();
      await rig.settle();
      expect(find.byType(ItineraryScreen), findsOneWidget);
      expect(find.text(L10n.optionsSaved), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('410: đóng RD-63e, hiện messageVi + Mở lại chuyến như RD-62', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
      rig.repo.selectReplies.add(
        () => const Err(ApiFailure(code: 'PLANNER_OPTIONS_DISCARDED', messageVi: 'Các phương án này không còn.')),
      );
      await rig.open();
      await rig.openDetail();

      await rig.chooseFromDetail();

      expect(find.byType(DetailScreen), findsNothing);
      expect(find.text('Các phương án này không còn.'), findsOneWidget);
      expect(find.text(L10n.optionsReopenTrip), findsOneWidget);
      expect(find.text(L10n.optionsSaved), findsNothing);
      expect(rig.job.trip.hasPlan, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('404 TRIP_NOT_FOUND: báo messageVi, đóng RD-63e và RD-62, mở RD-11', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
      rig.repo.selectReplies.add(
        () => const Err(ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi.')),
      );
      await rig.open();
      await rig.openDetail();

      await rig.chooseFromDetail();

      expect(find.byType(TripsScreen), findsOneWidget);
      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
      expect(find.text(L10n.optionsSaved), findsNothing);
      expect(rig.job.trip.hasPlan, isFalse);
      await rig.expectPlanRoutesClosedThenBackHome();
      await tester.pumpWidget(const SizedBox());
    });

  });
  group('BUG-051: RD-63e của lượt máy chủ chỉ để xem', () {
    Future<_Rig> openPlan(WidgetTester tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_editableOption()]));
      await rig.open();
      await rig.openDetail();
      return rig;
    }

    testWidgets('AC-1: nút ở thẻ RD-62 ghi "Xem chi tiết"', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_editableOption()]));
      await rig.open();

      expect(find.text('Xem chi tiết'), findsOneWidget);
      expect(find.text('Xem và chỉnh'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('AC-2, 4: không có nút sửa, có dòng "Chọn lịch này rồi chỉnh."', (tester) async {
      final rig = await openPlan(tester);

      expect(find.byTooltip(_vi.itineraryAddToDay(1)), findsNothing);
      expect(find.byTooltip(_vi.itineraryDayOptions('${L10n.dayN} 1')), findsNothing);
      expect(find.text(L10n.addDay), findsNothing);
      expect(find.byTooltip(L10n.swapEatery), findsNothing);
      expect(find.text('Chọn lịch này rồi chỉnh.'), findsOneWidget);

      await rig.tap(find.text('${L10n.dayN} 3'));
      expect(find.text(L10n.emptyDay), findsOneWidget);
      expect(find.text('${L10n.addActivity} 3'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('AC-3: chạm một nơi mở chi tiết địa điểm RD-06, dữ liệu giữ nguyên', (tester) async {
      final rig = await openPlan(tester);
      final before = _snapshot(rig.job.options.single.days);

      await rig.tap(find.text('Nơi A'));
      await rig.tap(find.text('Quán B'));

      expect(rig.navigator.calls, ['place:Nơi A', 'place:Quán B']);
      expect(rig.navigator.placeIds, ['p-a', 'p-b']);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text(L10n.editActivity), findsNothing);
      expect(_snapshot(rig.job.options.single.days), before);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('AC-6: nơi tự thêm không có trang địa điểm thì chạm không mở gì, không báo "bản sau"', (tester) async {
      final rig = await openPlan(tester);

      await rig.tap(find.text('${L10n.dayN} 2'));
      await rig.tap(find.text('Nơi C'));

      expect(rig.navigator.calls, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(DetailScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('AC-7: không còn "Lên lịch lại" dưới lịch, còn "Chọn lịch này"', (tester) async {
      await openPlan(tester);

      expect(find.text(L10n.redo), findsNothing);
      expect(find.text(L10n.chooseThisPlan), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('xem rồi chọn: lịch máy chủ được mở, bản trên máy đúng như phương án đã gửi', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_editableOption()]));
      await rig.open();
      await rig.openDetail();
      final before = _snapshot(rig.job.options.single.days);

      await rig.tap(find.text('Nơi A'));
      await rig.chooseFromDetail();

      expect(rig.repo.selects.single.optionId, 'o-1');
      expect(tester.widget<ItineraryScreen>(find.byType(ItineraryScreen)).serverTripId, _tripId);
      expect(rig.itineraries.loads, [_tripId, _tripId], reason: 'một lần trước hộp hỏi lại, một lần khi mở RD-63');
      expect(_snapshot(rig.job.trip.days), before);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('BUG-026: quay lại của máy trong lúc đang gửi Chọn', () {
    Future<_Rig> sendingFromList(WidgetTester tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
      rig.repo.selectGate = Completer<void>();
      await rig.open();
      await rig.choose(0);
      await rig.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
      expect(rig.repo.selects, hasLength(1));
      return rig;
    }

    testWidgets('RD-62: vẫn ở màn; 200 thì tự đóng, mở lịch và báo đã lưu', (tester) async {
      final rig = await sendingFromList(tester);

      await rig.systemBack();
      expect(find.byType(OptionsScreen), findsOneWidget);

      rig.repo.selectGate!.complete();
      await rig.settle();

      expect(find.byType(ItineraryScreen), findsOneWidget);
      expect(find.text(L10n.optionsSaved), findsOneWidget);
      expect(rig.job.trip.hasPlan, isTrue);
      await rig.expectPlanRoutesClosedThenBackHome();
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('RD-63e: quay lại chỉ về RD-62, không đi xa hơn; 200 thì mở lịch', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_option(1), _option(2)]));
      rig.repo.selectGate = Completer<void>();
      await rig.open();
      await rig.openDetail();
      await rig.chooseFromDetail();
      expect(rig.repo.selects, hasLength(1));

      await rig.systemBack();
      expect(find.byType(DetailScreen), findsNothing);
      expect(find.byType(OptionsScreen), findsOneWidget);
      await rig.systemBack();
      expect(find.byType(OptionsScreen), findsOneWidget);

      rig.repo.selectGate!.complete();
      await rig.settle();

      expect(rig.repo.selects, hasLength(1));
      expect(find.byType(ItineraryScreen), findsOneWidget);
      expect(find.text(L10n.optionsSaved), findsOneWidget);
      await rig.expectPlanRoutesClosedThenBackHome();
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('lỗi mạng: báo mất mạng, mở khoá, quay lại về Trang chủ', (tester) async {
      final rig = await sendingFromList(tester);
      rig.repo.selectReplies.add(() => const Err(OfflineFailure()));

      await rig.systemBack();
      expect(find.byType(OptionsScreen), findsOneWidget);

      rig.repo.selectGate!.complete();
      await rig.settle();
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

      await rig.systemBack();
      expect(find.byType(OptionsScreen), findsNothing);
      expect(find.text('TRANG CHỦ'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('quá 60 giây không có kết quả: báo lỗi, mở khoá, chọn lại cùng Idempotency-Key', (tester) async {
      final rig = await sendingFromList(tester);

      // Kết nối 15 giây + chờ phản hồi 30 giây của client: chưa được cắt sớm hơn.
      await tester.pump(const Duration(seconds: 46));
      await rig.settle();
      await rig.systemBack();
      expect(find.byType(OptionsScreen), findsOneWidget);
      expect(find.text(_vi.stateErrorMessage), findsNothing);

      await tester.pump(const Duration(seconds: 15));
      await rig.settle();
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(find.text(L10n.optionsSaved), findsNothing);
      expect(rig.job.trip.hasPlan, isFalse);

      rig.repo.selectGate = null;
      await rig.choose(0);
      await rig.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));

      expect(rig.repo.selects, hasLength(2));
      expect(rig.repo.selects.map((s) => s.key).toSet(), hasLength(1));
      expect(find.byType(ItineraryScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('đang gửi: nút cờ khoá, không mở tấm báo; lỗi xong thì dùng lại được', (tester) async {
      final rig = await sendingFromList(tester);
      rig.repo.selectReplies.add(() => const Err(OfflineFailure()));

      await rig.tap(find.byTooltip(L10n.optionsFlagTooltip));
      expect(find.text(L10n.optionsFlagSend), findsNothing);

      rig.repo.selectGate!.complete();
      await rig.settle();
      await rig.tap(find.byTooltip(L10n.optionsFlagTooltip));
      expect(find.text(L10n.optionsFlagSend), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('lần gửi ném ngoại lệ: màn mở khoá, quay lại về Trang chủ', (tester) async {
      final rig = _Rig(tester);
      rig.repo.listReplies.add(() => Ok([_option(1)]));
      rig.repo.selectReplies.add(() => throw StateError('hỏng'));
      await rig.open();

      // Ngoại lệ không ai bắt: gom ở zone riêng để còn kiểm được màn sau đó.
      final errors = <Object>[];
      await runZonedGuarded(() async {
        await rig.choose(0);
        await rig.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
      }, (error, _) => errors.add(error));
      expect(errors, [isStateError]);

      await rig.systemBack();
      expect(find.byType(OptionsScreen), findsNothing);
      expect(find.text('TRANG CHỦ'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('quá 60 giây rồi yêu cầu cũ mới thành công: không điều hướng, không báo đã lưu', (tester) async {
      final rig = await sendingFromList(tester);
      await tester.pump(const Duration(seconds: 61));
      await rig.settle();
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);

      rig.repo.selectGate!.complete();
      await rig.settle();

      expect(find.byType(OptionsScreen), findsOneWidget);
      expect(find.byType(ItineraryScreen), findsNothing);
      expect(find.text(L10n.optionsSaved), findsNothing);
      expect(rig.job.trip.hasPlan, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('hết phiên trong lúc đang khoá: popUntil vẫn đóng được màn', (tester) async {
      final rig = await sendingFromList(tester);

      // Như app.dart khi hết phiên.
      rig.navigatorKey.currentState!.popUntil((route) => route.isFirst);
      await rig.settle();
      expect(find.byType(OptionsScreen, skipOffstage: false), findsNothing);
      expect(find.text('TRANG CHỦ'), findsOneWidget);

      rig.repo.selectGate!.complete();
      await rig.settle();
      expect(find.byType(ItineraryScreen), findsNothing);
      expect(find.text(L10n.optionsSaved), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
