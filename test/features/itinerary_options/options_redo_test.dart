// TASK-085 · TC-01 → TC-09, TC-11 → TC-13, TC-16 → TC-18: RD-62, RD-63e chỉ chạy lượt máy chủ; "Lên lịch lại"
// hỏi lại rồi gửi lượt mới, phương án cũ chỉ bỏ khi máy chủ nhận (202).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../support/profile_scope.dart' show legacyTripOverride;
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

const _tripA = '01900000-0000-7000-8000-0000000b000a';
const _tripB = '01900000-0000-7000-8000-0000000b000b';
const _jobA = '01900000-0000-7000-8000-0000000c000a';
const _jobA2 = '01900000-0000-7000-8000-0000000c00a2';
const _jobB = '01900000-0000-7000-8000-0000000c000b';

// Đúng nguyên văn FR-T085-3.
const _title = 'Lên lịch lại?';
String _body(int count) => count > 1
    ? 'AI sẽ làm kết quả mới thay $count phương án này. Khi AI bắt đầu, các phương án cũ không xem lại được.'
    : 'AI sẽ làm kết quả mới thay phương án này. Khi AI bắt đầu, phương án cũ không xem lại được.';

const _waitingPick = 'Có 3 phương án, chọn một';
const _close = 'Đóng, về Trang chủ';
const _gone = 'Các phương án này không còn. Vui lòng mở lại chuyến đi.';

PlanJob _planJob(String id, {String tripId = _tripA, PlanJobStatus status = PlanJobStatus.running}) => PlanJob(
  id: id,
  tripId: tripId,
  kind: PlanJobKind.initial,
  status: status,
  optionCount: status == PlanJobStatus.succeeded ? 3 : null,
);

PlanOption _option(int rank, {String? name}) => PlanOption(
  name: name ?? 'Phương án $rank',
  summary: '',
  estimatedCost: 6237000,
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
  jobId: _jobA,
  rank: rank,
);

class _Planner implements PlannerRepository {
  final starts = <({String tripId, String key})>[];
  final startReplies = <FutureOr<Result<PlanJob>> Function()>[];
  final getReplies = <Result<PlanJob> Function()>[];

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async {
    starts.add((tripId: tripId, key: idempotencyKey));
    return startReplies.isEmpty ? Ok(_planJob(_jobA2, tripId: tripId)) : await startReplies.removeAt(0)();
  }

  /// Hết kịch bản thì lượt vẫn đang chạy.
  @override
  Future<Result<PlanJob>> get(String jobId) async =>
      getReplies.isEmpty ? Ok(_planJob(jobId)) : getReplies.removeAt(0)();
}

class _Options implements PlanOptionsRepository {
  int count = 3;
  final lists = <String>[];
  final listReplies = <Result<List<PlanOption>> Function()>[];
  int selects = 0;
  Completer<void>? selectGate;

  @override
  Future<Result<List<PlanOption>>> list(String jobId) async {
    lists.add(jobId);
    return listReplies.isEmpty ? Ok([for (var i = 1; i <= count; i++) _option(i)]) : listReplies.removeAt(0)();
  }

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
  }) async {
    selects++;
    await selectGate?.future;
    return const Ok(null);
  }
}

class _Itineraries implements ItineraryRepository {
  @override
  Future<Result<Itinerary>> load(String tripId) async => Ok(Itinerary(tripId: tripId, version: 1, days: const []));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

TripDraft _draft(String city) => TripDraft(
  destinations: [Destination(id: 'd-$city', name: city, province: '')],
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 3),
);

class _Rig {
  _Rig(this.tester);

  final WidgetTester tester;
  final planner = _Planner();
  final options = _Options();
  final state = AppState();
  final navigatorKey = GlobalKey<NavigatorState>();

  /// Lượt đã xong của chuyến A, đang chờ chọn.
  late final PlanningJob ready =
      PlanningJob(draft: _draft('Đà Nẵng'), trip: state.previewTrip(_draft('Đà Nẵng')), serverTripId: _tripA, jobId: _jobA)
        ..done = true
        ..optionCount = 3;

  Future<void> pumpApp({Widget home = const HomeScreen(), Size size = const Size(2400, 3200), double textScale = 1}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          legacyTripOverride,
          plannerRepositoryProvider.overrideWithValue(planner),
          planOptionsRepositoryProvider.overrideWithValue(options),
          itineraryRepositoryProvider.overrideWithValue(_Itineraries()),
        ],
        child: AppScope(
          state: state,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: home,
          ),
        ),
      ),
    );
    await settle();
  }

  /// Trang chủ có dòng chờ chọn của chuyến A; chạm để mở RD-62.
  Future<void> openFromHome() async {
    state.results = ready;
    await pumpApp();
    await tap(find.text(_waitingPick));
    expect(find.byType(OptionsScreen), findsOneWidget);
  }

  /// Không dùng `pumpAndSettle`: khung xương và linh vật chạy mãi.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> push(Widget screen) async {
    navigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => screen));
    await settle();
  }

  Future<void> tap(Finder finder) async {
    await tester.tap(finder);
    await settle();
  }

  Finder get confirm => find.descendant(of: find.byType(Dialog), matching: find.widgetWithText(AppButton, L10n.redo));

  Future<void> redo() => tap(find.text(L10n.optionsRedo));

  Future<void> redoAndConfirm() async {
    await redo();
    await tap(confirm);
  }

  Future<void> close() => tester.pumpWidget(const SizedBox());
}

void main() {
  test('TC-01 · OptionsScreen với job thiếu jobId hoặc serverTripId: AssertionError', () {
    final draft = _draft('Huế');
    final trip = AppState().previewTrip(draft);
    for (final job in [
      PlanningJob(draft: draft, trip: trip, serverTripId: _tripA),
      PlanningJob(draft: draft, trip: trip, jobId: _jobA),
    ]) {
      expect(() => OptionsScreen(job: job), throwsA(isA<AssertionError>()));
    }
  });

  testWidgets('TC-02 · phương án có sẵn trong bộ nhớ không hiện; chỉ hiện phương án của máy chủ', (tester) async {
    final rig = _Rig(tester);
    rig.options.count = 2;
    rig.ready.options = [_option(9, name: 'Phương án lạ')];
    await rig.openFromHome();

    expect(find.text('Phương án lạ'), findsNothing);
    expect(find.text('Phương án 1'), findsOneWidget);
    expect(find.text('Phương án 2'), findsOneWidget);
    expect(rig.options.lists, [_jobA]);
    await rig.close();
  });

  for (final fromDetail in [false, true]) {
    final where = fromDetail ? 'RD-63e' : 'RD-62';
    testWidgets('TC-03 · chọn ở $where: chỉ báo "Đã thêm vào Chuyến đi của tôi." sau khi máy chủ nhận', (tester) async {
      final rig = _Rig(tester);
      rig.options.selectGate = Completer<void>();
      await rig.openFromHome();

      if (fromDetail) await rig.tap(find.text(L10n.optionsViewDay));
      await rig.tap(find.text(fromDetail ? L10n.chooseThisPlan : L10n.optionsChoose));
      await rig.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));
      expect(rig.options.selects, 1);
      expect(find.text(L10n.optionsSaved), findsNothing);

      rig.options.selectGate!.complete();
      await rig.settle();
      expect(find.text(L10n.optionsSaved), findsOneWidget);
      await rig.close();
    });
  }

  for (final count in [3, 2, 1]) {
    testWidgets('TC-04 · "Chưa ưng? Lên lịch lại" với $count phương án: hộp đúng chữ, không mục chọn', (tester) async {
      final rig = _Rig(tester);
      rig.options.count = count;
      await rig.openFromHome();

      await rig.redo();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text(_title), findsOneWidget);
      expect(find.text(_body(count)), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.optionsReview), findsOneWidget);
      expect(rig.confirm, findsOneWidget);
      expect(find.text('Bạn muốn đổi gì?'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(AppChip), findsNothing);
      await rig.close();
    });
  }

  testWidgets('TC-05 · "Lên lịch lại" ở RD-63e: về RD-62 và hộp mở', (tester) async {
    final rig = _Rig(tester);
    await rig.openFromHome();
    await rig.tap(find.text(L10n.optionsViewDay));
    expect(find.byType(DetailScreen), findsOneWidget);

    // RD-63e có hai nút: cuối danh sách và thanh chân màn.
    await rig.tap(find.widgetWithText(AppButton, L10n.redo).last);

    expect(find.byType(DetailScreen), findsNothing);
    expect(find.byType(OptionsScreen), findsOneWidget);
    expect(find.text(_title), findsOneWidget);
    expect(rig.planner.starts, isEmpty);
    await rig.close();
  });

  testWidgets('§4 · đang gửi Chọn mà bấm "Lên lịch lại" ở RD-63e: không mở hộp, không POST', (tester) async {
    final rig = _Rig(tester);
    rig.options.selectGate = Completer<void>();
    await rig.openFromHome();
    await rig.tap(find.text(L10n.optionsViewDay));
    await rig.tap(find.text(L10n.chooseThisPlan));
    await rig.tap(find.descendant(of: find.byType(Dialog), matching: find.text(L10n.optionsChoose)));

    await rig.tap(find.widgetWithText(AppButton, L10n.redo).last);

    expect(find.byType(DetailScreen), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(rig.planner.starts, isEmpty);

    rig.options.selectGate!.complete();
    await rig.settle();
    expect(find.text(L10n.optionsSaved), findsOneWidget);
    await rig.close();
  });

  testWidgets('TC-06 · "Xem lại": đóng hộp, còn đủ thẻ, không POST', (tester) async {
    final rig = _Rig(tester);
    await rig.openFromHome();
    await rig.redo();

    await rig.tap(find.widgetWithText(AppButton, L10n.optionsReview));

    expect(find.byType(Dialog), findsNothing);
    for (var i = 1; i <= 3; i++) {
      expect(find.text('Phương án $i'), findsOneWidget);
    }
    expect(rig.planner.starts, isEmpty);
    expect(rig.state.results, same(rig.ready));
    await rig.close();
  });

  testWidgets('TC-07 · đồng ý: đúng một POST mới với key mới, mở RD-61 "AI đang lên lịch trình"', (tester) async {
    final rig = _Rig(tester);
    rig.planner.startReplies.add(() => Ok(_planJob(_jobA, status: PlanJobStatus.succeeded)));
    await rig.pumpApp();
    await rig.push(PlanningScreen(draft: _draft('Đà Nẵng'), serverTripId: _tripA));
    await tester.pump(const Duration(milliseconds: 2600));
    await rig.settle();
    expect(find.byType(OptionsScreen), findsOneWidget);

    await rig.redoAndConfirm();

    expect(rig.planner.starts.map((s) => s.tripId), [_tripA, _tripA]);
    expect(rig.planner.starts.last.key, isNot(rig.planner.starts.first.key));
    expect(find.byType(PlanningScreen), findsOneWidget);
    expect(find.byType(OptionsScreen, skipOffstage: false), findsNothing);
    expect(find.text(L10n.planning), findsWidgets);
    expect(rig.state.running?.serverTripId, _tripA);
    await rig.close();
  });

  testWidgets('TC-08 · vừa chạy lượt chuyến B: lên lịch lại A vẫn POST mới, không mở lại phương án cũ', (tester) async {
    final rig = _Rig(tester);
    rig.planner.startReplies.add(() => Ok(_planJob(_jobB, tripId: _tripB, status: PlanJobStatus.cancelled)));
    // Lượt cũ của A hỏi lại thì vẫn "đã xong": đúng thứ làm mở lại phương án cũ nếu app chỉ gắn lại lượt cũ.
    rig.planner.getReplies.add(() => Ok(_planJob(_jobA, status: PlanJobStatus.succeeded)));
    rig.state.results = rig.ready;
    await rig.pumpApp();
    await rig.push(PlanningScreen(draft: _draft('Huế'), serverTripId: _tripB));
    await rig.tap(find.text(L10n.planningHome));

    await rig.tap(find.text(_waitingPick));
    await rig.redoAndConfirm();
    await tester.pump(const Duration(seconds: 2));
    await rig.settle();

    expect(rig.planner.starts.map((s) => s.tripId), [_tripB, _tripA]);
    expect(find.byType(PlanningScreen), findsOneWidget);
    expect(find.byType(OptionsScreen), findsNothing);
    expect(rig.options.lists, [_jobA], reason: 'chỉ lần mở đầu từ Trang chủ');
    await rig.close();
  });

  testWidgets('TC-09 · POST mất mạng: dòng chờ chọn còn, mở lại đủ phương án cũ', (tester) async {
    final rig = _Rig(tester);
    rig.planner.startReplies.add(() => const Err(OfflineFailure()));
    await rig.openFromHome();
    await rig.redoAndConfirm();

    await rig.tap(find.text(L10n.planningHome));
    expect(find.text(_waitingPick), findsOneWidget);
    await rig.tap(find.text(_waitingPick));

    for (var i = 1; i <= 3; i++) {
      expect(find.text('Phương án $i'), findsOneWidget);
    }
    await rig.close();
  });

  testWidgets('TC-11 · lượt chuyến khác đang chạy: snackbar đợi, không hộp', (tester) async {
    final rig = _Rig(tester);
    rig.state.running = PlanningJob(
      draft: _draft('Huế'),
      trip: rig.state.previewTrip(_draft('Huế')),
      serverTripId: _tripB,
      jobId: _jobB,
    );
    await rig.openFromHome();

    await rig.redo();

    expect(find.text(L10n.planningOtherTrip), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    await rig.close();
  });

  testWidgets('TC-11 · lượt chuyến khác đã failed: vẫn mở hộp', (tester) async {
    final rig = _Rig(tester);
    rig.state.running = PlanningJob(
      draft: _draft('Huế'),
      trip: rig.state.previewTrip(_draft('Huế')),
      serverTripId: _tripB,
      jobId: _jobB,
    )..failed = true;
    await rig.openFromHome();

    await rig.redo();

    expect(find.text(L10n.planningOtherTrip), findsNothing);
    expect(find.text(_title), findsOneWidget);
    await rig.close();
  });

  testWidgets('TC-12 · 202 rồi lượt mới failed: RD-61 báo lỗi, Thử lại được; Trang chủ hết dòng phương án cũ', (tester) async {
    final rig = _Rig(tester);
    rig.planner.getReplies.add(() => Ok(_planJob(_jobA2, status: PlanJobStatus.failed)));
    await rig.openFromHome();
    await rig.redoAndConfirm();

    await tester.pump(const Duration(seconds: 2));
    await rig.settle();
    expect(find.text(L10n.planningFailedTitle), findsWidgets);
    expect(find.text(L10n.retry), findsOneWidget);

    await rig.tap(find.text(L10n.planningHome));
    expect(find.text(_waitingPick), findsNothing);
    expect(find.text(L10n.planningFailedTitle), findsOneWidget);
    await rig.close();
  });

  testWidgets('TC-13 · hộp ở 360dp, chữ 130%: không tràn, nút ≥48dp', (tester) async {
    final rig = _Rig(tester);
    await rig.pumpApp(home: OptionsScreen(job: rig.ready), size: const Size(1080, 1920), textScale: 1.3);
    await tester.scrollUntilVisible(find.text(L10n.optionsRedo), 200, scrollable: find.byType(Scrollable).first);
    await rig.settle();

    await rig.redo();

    expect(find.text(_body(3)), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (final button in [find.widgetWithText(AppButton, L10n.optionsReview), rig.confirm]) {
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    await rig.close();
  });

  testWidgets('TC-16 · chạm nhanh hai lần nút trong hộp: đúng 1 POST, một RD-61', (tester) async {
    final rig = _Rig(tester);
    await rig.openFromHome();
    await rig.redo();

    final at = tester.getCenter(rig.confirm);
    await tester.tapAt(at);
    await tester.tapAt(at);
    await rig.settle();

    expect(rig.planner.starts, hasLength(1));
    expect(find.byType(PlanningScreen, skipOffstage: false), findsOneWidget);
    expect(find.byType(PlanningScreen), findsOneWidget);
    await rig.close();
  });

  for (final accepted in [false, true]) {
    final outcome = accepted ? '202 thì 1 dòng đang lên lịch' : 'lỗi thì 1 dòng chờ chọn';
    testWidgets('TC-17 · POST treo, thu nhỏ: 1 dòng "AI đang lên lịch trình"; $outcome', (tester) async {
      final rig = _Rig(tester);
      final reply = Completer<Result<PlanJob>>();
      rig.planner.startReplies.add(() => reply.future);
      await rig.openFromHome();
      await rig.redoAndConfirm();

      await rig.tap(find.byTooltip(L10n.planningMinimize));
      expect(find.byType(PlanningScreen), findsNothing);
      expect(find.text(L10n.tripWaitingAi), findsOneWidget);
      expect(find.text(_waitingPick), findsNothing);

      reply.complete(accepted ? Ok(_planJob(_jobA2)) : const Err(OfflineFailure()));
      await rig.settle();

      expect(find.text(L10n.tripWaitingAi), accepted ? findsOneWidget : findsNothing);
      expect(find.text(_waitingPick), accepted ? findsNothing : findsOneWidget);
      await rig.close();
    });
  }

  testWidgets('TC-18 · mất phản hồi, bấm Thử lại: cùng Idempotency-Key', (tester) async {
    final rig = _Rig(tester);
    rig.planner.startReplies.add(() => const Err(NetworkFailure()));
    await rig.openFromHome();
    await rig.redoAndConfirm();

    await rig.tap(find.text(L10n.retry));

    expect(rig.planner.starts, hasLength(2));
    expect(rig.planner.starts.map((s) => s.key).toSet(), hasLength(1));
    expect(rig.state.results, isNull, reason: '202 thì bỏ phương án cũ');
    await rig.close();
  });

  testWidgets('TC-18 · mất phản hồi, mở dòng cũ gặp 410: câu của máy chủ và "Mở lại chuyến"', (tester) async {
    final rig = _Rig(tester);
    rig.planner.startReplies.add(() => const Err(NetworkFailure()));
    await rig.openFromHome();
    rig.options.listReplies.add(() => const Err(ApiFailure(code: 'PLANNER_OPTIONS_DISCARDED', messageVi: _gone)));
    await rig.redoAndConfirm();
    await rig.tap(find.text(L10n.planningHome));

    await rig.tap(find.text(_waitingPick));

    expect(find.text(_gone), findsOneWidget);
    expect(find.text(L10n.optionsReopenTrip), findsOneWidget);
    expect(find.byTooltip(_close), findsOneWidget);
    await rig.close();
  });
}
