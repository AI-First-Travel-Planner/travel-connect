// TASK-021 · TC-12 → TC-17, TC-22: màn chờ AI RD-61 theo lượt thật (repository giả, hẹn giờ thật của `testWidgets`).
// Mỗi ca kiểm đủ trạng thái liên quan trong bốn trạng thái của rule 04: đang tải, lỗi (có Thử lại), mất mạng; rỗng không áp.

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
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _jobId = '01900000-0000-7000-8000-0000000c0001';

PlanJob _job({
  String id = _jobId,
  PlanJobStatus status = PlanJobStatus.running,
  int? optionCount,
  PlanJobFailure? failure,
  PlanCancelReason? cancelReason,
}) => PlanJob(
  id: id,
  tripId: _tripId,
  kind: PlanJobKind.initial,
  status: status,
  optionCount: optionCount,
  failure: failure,
  cancelReason: cancelReason,
);

class _FakeRepo implements PlannerRepository {
  final startReplies = <Result<PlanJob> Function()>[];
  final getReplies = <Result<PlanJob> Function()>[];
  final startKeys = <String>[];
  final getIds = <String>[];

  /// Hết kịch bản thì lượt vẫn đang chạy.
  Result<PlanJob> Function() getFallback = () => Ok(_job());

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async {
    startKeys.add(idempotencyKey);
    return startReplies.removeAt(0)();
  }

  @override
  Future<Result<PlanJob>> get(String jobId) async {
    getIds.add(jobId);
    return getReplies.isEmpty ? getFallback() : getReplies.removeAt(0)();
  }
}

/// RD-62 đọc phương án từ máy chủ (TASK-022): trả 2 phương án, khớp `optionCount` của TC-12.
class _FakeOptions implements PlanOptionsRepository {
  @override
  Future<Result<List<PlanOption>>> list(String jobId) async => Ok([
    for (var rank = 1; rank <= 2; rank++)
      PlanOption(
        name: 'Phương án $rank',
        summary: '',
        estimatedCost: 1000000,
        who: 'cho 1 người',
        days: const [],
        overBudget: false,
        missing: const [],
        serverId: 'o-$rank',
        jobId: jobId,
        rank: rank,
      ),
  ]);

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

TripDraft _draft() => TripDraft(
  destinations: const [Destination(id: '01900000-0000-7000-8000-000000000002', name: 'Đà Nẵng', province: '')],
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 3),
  budget: 10000000,
);

/// Chờ hết hoạt ảnh chuyển màn (không dùng `pumpAndSettle`: snackbar tự tắt sau 4 giây sẽ xoá câu cần kiểm).
Future<void> _settleRoutes(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class _Rig {
  _Rig(this.tester, {this._custom});

  final WidgetTester tester;
  final PlannerRepository? _custom;
  final repo = _FakeRepo();
  final state = AppState();
  final navigatorKey = GlobalKey<NavigatorState>();

  /// Giờ giả cho mốc hết giờ: `testWidgets` không giả `DateTime.now`, nên đẩy tay cùng với `pump`.
  Duration elapsed = Duration.zero;

  Future<void> pumpApp({Duration? deadline}) async {
    tester.view.physicalSize = const Size(2400, 3200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          plannerRepositoryProvider.overrideWithValue(_custom ?? repo),
          planOptionsRepositoryProvider.overrideWithValue(_FakeOptions()),
          planPollConfigProvider.overrideWithValue(
            PlanPollConfig(deadline: deadline ?? const Duration(seconds: 90), now: () => DateTime(2026, 12, 22).add(elapsed)),
          ),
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
  }

  /// Mở RD-31 giả rồi RD-61 trên đó, như luồng thật (RD-31 → `push` RD-61).
  Future<void> openPlanning({String? serverTripId = _tripId, PlanningJob? existing}) async {
    navigatorKey.currentState!.push(MaterialPageRoute(builder: (_) => const Scaffold(body: Text('RD-31'))));
    await tester.pumpAndSettle();
    navigatorKey.currentState!.push(
      MaterialPageRoute(
        builder: (_) => PlanningScreen(draft: _draft(), serverTripId: serverTripId, existingJob: existing),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> wait(Duration d) async {
    elapsed += d;
    await tester.pump(d);
    await tester.pump();
  }

  PlanningJob? get running => state.running;
}

void main() {
  testWidgets('TC-12 · 202 → running → succeeded (optionCount 2): màn chờ, rồi "Lịch trình đã sẵn sàng", tự mở RD-62 sau 1,8 giây', (tester) async {
    final rig = _Rig(tester);
    rig.repo
      ..startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)))
      ..getReplies.addAll([() => Ok(_job()), () => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 2))]);
    await rig.pumpApp();

    await rig.openPlanning();

    // Đang tải / đang lên lịch.
    expect(rig.repo.startKeys, hasLength(1));
    expect(find.text(L10n.planning), findsWidgets);
    for (final line in ['Mình chọn nơi đáng ghé', 'Xếp giờ cho thong thả', 'Tính đường đi lại', 'Tìm quán ăn gần đó']) {
      expect(find.text(line), findsOneWidget);
    }
    expect(find.text(L10n.planningQuick), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(rig.state.isPlanning, isTrue);
    expect(rig.state.trips, isEmpty);

    await rig.wait(const Duration(seconds: 2));
    expect(rig.repo.getIds, [_jobId]);
    expect(find.text(L10n.planning), findsWidgets);

    await rig.wait(const Duration(seconds: 2));
    expect(find.text(L10n.planningReady), findsWidgets);
    expect(find.text('Mình có 2 phương án cho bạn!'), findsOneWidget);
    expect(find.text('Xem 2 phương án'), findsOneWidget);
    expect(rig.state.isPlanning, isFalse);
    expect(rig.state.results!.optionCount, 2);

    await rig.wait(const Duration(milliseconds: 1800));
    await _settleRoutes(tester);

    expect(find.byType(OptionsScreen), findsOneWidget);
    expect(find.byType(PlanningScreen), findsNothing);
    expect(rig.state.results!.options, hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('succeeded mà optionCount null: câu và nút không có số (A4)', (tester) async {
    final rig = _Rig(tester);
    rig.repo
      ..startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)))
      ..getReplies.add(() => Ok(_job(status: PlanJobStatus.succeeded)));
    await rig.pumpApp();
    await rig.openPlanning();

    await rig.wait(const Duration(seconds: 2));

    expect(find.text(L10n.planningChoicesNoCount), findsOneWidget);
    expect(find.textContaining('Mình có'), findsNothing);
    await rig.wait(const Duration(milliseconds: 1800));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-13 · lượt failed PLANNER_NO_OPTION: câu của máy chủ, Thử lại (key mới) và Về Trang chủ', (tester) async {
    const messageVi = 'Chưa tạo được phương án nào cho chuyến đi này. Bạn thử đổi ngày hoặc điểm đến.';
    final rig = _Rig(tester);
    rig.repo
      ..startReplies.addAll([() => Ok(_job(status: PlanJobStatus.queued)), () => Ok(_job(id: 'job-2', status: PlanJobStatus.queued))])
      ..getReplies.add(
        () => Ok(
          _job(
            status: PlanJobStatus.failed,
            failure: const PlanJobFailure(code: 'PLANNER_NO_OPTION', messageVi: messageVi, messageEn: 'No option.'),
          ),
        ),
      );
    await rig.pumpApp();
    await rig.openPlanning();

    await rig.wait(const Duration(seconds: 2));

    expect(find.text(L10n.planningFailedTitle), findsWidgets);
    expect(find.text(messageVi), findsOneWidget);
    expect(find.widgetWithText(AppButton, L10n.retry), findsOneWidget);
    expect(find.widgetWithText(AppButton, L10n.planningHome), findsOneWidget);
    expect(rig.state.isPlanning, isFalse, reason: 'lượt lỗi không chặn lên lịch chuyến khác');

    await tester.tap(find.widgetWithText(AppButton, L10n.retry));
    await tester.pump();
    await tester.pump();

    expect(rig.repo.startKeys, hasLength(2));
    expect(rig.repo.startKeys[1], isNot(rig.repo.startKeys[0]));
    expect(find.text(L10n.planning), findsWidgets);
    expect(find.text(messageVi), findsNothing);
    expect(rig.state.isPlanning, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('lỗi failed không có câu của máy chủ: hiện câu chung, không chuỗi trống', (tester) async {
    final rig = _Rig(tester);
    rig.repo
      ..startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)))
      ..getReplies.add(() => Ok(_job(status: PlanJobStatus.failed, failure: const PlanJobFailure(code: 'PLANNER_MOI', messageVi: '')))); 
    await rig.pumpApp();
    await rig.openPlanning();

    await rig.wait(const Duration(seconds: 2));

    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-14 · POST mất mạng → Thử lại → 202; rồi hỏi mất mạng: dải mất mạng, Thử lại hỏi ngay, không POST', (tester) async {
    final rig = _Rig(tester);
    rig.repo
      ..startReplies.addAll([() => const Err(OfflineFailure()), () => Ok(_job(status: PlanJobStatus.queued))])
      ..getReplies.addAll([() => const Err(OfflineFailure()), () => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 3))]);
    await rig.pumpApp();
    await rig.openPlanning();

    // Mất mạng khi gửi: chưa có lượt.
    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.widgetWithText(AppButton, L10n.retry), findsOneWidget);
    expect(rig.repo.getIds, isEmpty);
    expect(rig.state.isPlanning, isFalse);

    await tester.tap(find.widgetWithText(AppButton, L10n.retry));
    await tester.pump();
    await tester.pump();
    expect(rig.repo.startKeys, hasLength(2));
    expect(rig.repo.startKeys.toSet(), hasLength(1), reason: 'cùng Idempotency-Key');
    expect(find.text(L10n.planningQuick), findsOneWidget);

    // Mất mạng khi hỏi: màn chờ vẫn hiện, có dải.
    await rig.wait(const Duration(seconds: 2));
    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.text(L10n.planningQuick), findsOneWidget);
    expect(find.byType(AppBanner), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(AppBanner), matching: find.text(L10n.retry)));
    await tester.pump();
    await tester.pump();

    expect(rig.repo.getIds, hasLength(2), reason: '"Thử lại" gọi GET ngay');
    expect(rig.repo.startKeys, hasLength(2), reason: 'không POST lại');
    expect(find.byType(AppBanner), findsNothing);
    expect(find.text('Xem 3 phương án'), findsOneWidget);
    await rig.wait(const Duration(milliseconds: 1800));
    await tester.pumpWidget(const SizedBox());
  });

  for (final (code, status, text) in [
    ('COMMON_RATE_LIMITED', 429, 'Bạn thao tác quá nhanh, vui lòng thử lại sau.'),
    ('PLANNER_JOB_ALREADY_RUNNING', 409, 'Chuyến đi đang được tạo lịch trình, vui lòng chờ.'),
  ]) {
    testWidgets('TC-15 · POST trả $status $code: messageVi của máy chủ + Về Trang chủ, không có Thử lại', (tester) async {
      final rig = _Rig(tester);
      rig.repo.startReplies.add(() => Err(ApiFailure(code: code, messageVi: text)));
      await rig.pumpApp();
      await rig.openPlanning();

      expect(find.text(text), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.planningHome), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.retry), findsNothing);
      await rig.wait(const Duration(seconds: 10));
      expect(rig.repo.startKeys, hasLength(1), reason: 'không gửi lại');
      expect(rig.repo.getIds, isEmpty);

      await tester.tap(find.widgetWithText(AppButton, L10n.planningHome));
      await tester.pumpAndSettle();
      expect(find.text('TRANG CHỦ'), findsOneWidget);
    });
  }

  group('TC-16 · thu nhỏ', () {
    Future<_Rig> minimized(WidgetTester tester, Future<void> Function(_Rig) act) async {
      final rig = _Rig(tester);
      rig.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      await rig.pumpApp();
      await rig.openPlanning();
      await act(rig);
      await _settleRoutes(tester);
      return rig;
    }

    void expectHome(_Rig rig) {
      expect(find.text('TRANG CHỦ'), findsOneWidget);
      expect(find.text('RD-31'), findsNothing, reason: 'RD-31 rời khỏi ngăn');
      expect(find.byType(PlanningScreen), findsNothing);
      expect(find.text(L10n.planningMinimizedToast), findsOneWidget);
      expect(rig.state.isPlanning, isTrue);
      expect(rig.state.running!.serverTripId, _tripId);
    }

    testWidgets('chạm nút thu nhỏ', (tester) async {
      final rig = await minimized(tester, (r) => tester.tap(find.widgetWithText(AppButton, L10n.planningMinimize)));

      expectHome(rig);
      await rig.wait(const Duration(seconds: 2));
      expect(rig.repo.getIds, [_jobId], reason: 'bộ hỏi vẫn chạy khi màn chờ đã đóng');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('nút quay lại của hệ thống', (tester) async {
      final rig = await minimized(tester, (r) => tester.binding.handlePopRoute());

      expectHome(rig);
      await rig.wait(const Duration(seconds: 2));
      expect(rig.repo.getIds, [_jobId]);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('thu nhỏ khi còn đang gửi POST vẫn được, không khoá app', (tester) async {
      final pending = Completer<Result<PlanJob>>();
      final repo = _SlowStartRepo(pending.future);
      final rig = _Rig(tester, custom: repo);
      await rig.pumpApp();
      await rig.openPlanning();

      await tester.tap(find.widgetWithText(AppButton, L10n.planningMinimize));
      await tester.pumpAndSettle();
      expect(find.text('TRANG CHỦ'), findsOneWidget);
      expect(rig.state.isPlanning, isTrue);

      pending.complete(Ok(_job(status: PlanJobStatus.queued)));
      await tester.pump();
      expect(repo.getCalls, 0);
      await rig.wait(const Duration(seconds: 2));
      expect(repo.getCalls, 1);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('TC-17 · báo khi màn chờ đã đóng', () {
    testWidgets('succeeded optionCount 3: không chuyển màn, snackbar "{tên chuyến}: đã có 3 phương án"', (tester) async {
      final rig = _Rig(tester);
      rig.repo
        ..startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)))
        ..getReplies.add(() => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 3)));
      await rig.pumpApp();
      await rig.openPlanning();
      await tester.tap(find.widgetWithText(AppButton, L10n.planningMinimize));
      await _settleRoutes(tester);

      await rig.wait(const Duration(seconds: 2));
      // Snackbar "AI vẫn đang lên lịch trình" còn trên màn: câu báo xếp hàng sau nó.
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('TRANG CHỦ'), findsOneWidget);
      expect(find.byType(OptionsScreen), findsNothing);
      expect(find.byType(PlanningScreen), findsNothing);
      expect(find.text('Đà Nẵng: đã có 3 phương án'), findsOneWidget);
      expect(rig.state.results, isNotNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('failed: snackbar "{tên chuyến}: Chưa lên được lịch trình", dòng lỗi không chặn lượt khác', (tester) async {
      final rig = _Rig(tester);
      rig.repo
        ..startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)))
        ..getReplies.add(() => Ok(_job(status: PlanJobStatus.failed, failure: const PlanJobFailure(code: 'X', messageVi: 'Lỗi.'))));
      await rig.pumpApp();
      await rig.openPlanning();
      await tester.tap(find.widgetWithText(AppButton, L10n.planningMinimize));
      await _settleRoutes(tester);

      await rig.wait(const Duration(seconds: 2));
      // Snackbar "AI vẫn đang lên lịch trình" còn trên màn: câu báo xếp hàng sau nó.
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Đà Nẵng: Chưa lên được lịch trình'), findsOneWidget);
      expect(rig.state.running!.failed, isTrue);
      expect(rig.state.isPlanning, isFalse);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('TC-22 · kết thúc khác', () {
    testWidgets('(a) hỏi mãi running quá deadline: câu lỗi chung, Thử lại hỏi tiếp cùng jobId, không POST', (tester) async {
      final rig = _Rig(tester);
      rig.repo.startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)));
      await rig.pumpApp(deadline: const Duration(seconds: 6));
      await rig.openPlanning();

      for (var i = 0; i < 4; i++) {
        await rig.wait(const Duration(seconds: 2));
      }

      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.retry), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.planningHome), findsOneWidget);
      final calls = rig.repo.getIds.length;
      await rig.wait(const Duration(seconds: 10));
      expect(rig.repo.getIds, hasLength(calls), reason: 'quá giờ thì ngừng gọi GET');

      rig.repo.getReplies.add(() => Ok(_job(status: PlanJobStatus.succeeded, optionCount: 1)));
      await tester.tap(find.widgetWithText(AppButton, L10n.retry));
      await tester.pump();
      await tester.pump();

      expect(rig.repo.getIds, hasLength(calls + 1));
      expect(rig.repo.getIds.toSet(), {_jobId});
      expect(rig.repo.startKeys, hasLength(1));
      expect(find.text('Xem 1 phương án'), findsOneWidget);
      await rig.wait(const Duration(milliseconds: 1800));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('(b) lượt cancelled: câu đã dừng + Về Trang chủ, không mở OptionsScreen', (tester) async {
      final rig = _Rig(tester);
      rig.repo
        ..startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)))
        ..getReplies.add(() => Ok(_job(status: PlanJobStatus.cancelled, cancelReason: PlanCancelReason.tripChanged)));
      await rig.pumpApp();
      await rig.openPlanning();

      await rig.wait(const Duration(seconds: 2));
      await rig.wait(const Duration(seconds: 6));

      expect(find.text(L10n.planningCancelled), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.planningHome), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.retry), findsNothing);
      expect(find.byType(OptionsScreen), findsNothing);
      expect(rig.repo.getIds, hasLength(1));
      expect(rig.state.running, isNull);
      expect(rig.state.results, isNull);
    });

    testWidgets('(c) hỏi trả 404 PLANNER_JOB_NOT_FOUND: câu lỗi chung + Về Trang chủ, ngừng gọi GET', (tester) async {
      final rig = _Rig(tester);
      rig.repo
        ..startReplies.add(() => Ok(_job(status: PlanJobStatus.queued)))
        ..getReplies.add(() => const Err(ApiFailure(code: 'PLANNER_JOB_NOT_FOUND')));
      await rig.pumpApp();
      await rig.openPlanning();

      await rig.wait(const Duration(seconds: 2));
      await rig.wait(const Duration(seconds: 6));

      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.planningHome), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.retry), findsNothing);
      expect(rig.repo.getIds, hasLength(1));
      expect(rig.state.running, isNull);
    });
  });

  testWidgets('TASK-084 TC-11 · POST lượt mất mạng: khối lỗi, Thử lại cùng key, không có phương án giả', (tester) async {
    final rig = _Rig(tester);
    rig.repo.startReplies.addAll([() => const Err(NetworkFailure()), () => const Err(NetworkFailure())]);
    await rig.pumpApp();
    await rig.openPlanning();

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    await rig.wait(const Duration(seconds: 10));
    expect(find.text(L10n.planningReady), findsNothing);
    expect(rig.state.results, isNull);
    expect(rig.state.trips, isEmpty);

    await tester.tap(find.widgetWithText(AppButton, L10n.retry));
    await _settleRoutes(tester);

    expect(rig.repo.startKeys, hasLength(2));
    expect(rig.repo.startKeys[0], rig.repo.startKeys[1]);
    expect(find.byType(OptionsScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-11/AC-11 · mở lại bằng existingJob là lượt thật: gắn vào lượt, không POST', (tester) async {
    final rig = _Rig(tester);
    await rig.pumpApp();
    final draft = _draft();
    final job = PlanningJob(draft: draft, trip: rig.state.previewTrip(draft), serverTripId: _tripId, jobId: _jobId);
    rig.state.running = job;

    await rig.openPlanning(serverTripId: null, existing: job);
    await rig.wait(const Duration(seconds: 2));

    expect(rig.repo.startKeys, isEmpty);
    expect(rig.repo.getIds, [_jobId]);
    expect(find.text(L10n.planningQuick), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('mở lại lượt thật đã failed: hiện trạng thái lỗi với câu của máy chủ, không POST, không GET', (tester) async {
    final rig = _Rig(tester);
    await rig.pumpApp();
    final draft = _draft();
    final job = PlanningJob(draft: draft, trip: rig.state.previewTrip(draft), serverTripId: _tripId, jobId: _jobId)
      ..failed = true
      ..failureMessage = 'Tạo lịch trình quá lâu, vui lòng thử lại.';
    rig.state.running = job;

    await rig.openPlanning(serverTripId: null, existing: job);
    await rig.wait(const Duration(seconds: 4));

    expect(find.text('Tạo lịch trình quá lâu, vui lòng thử lại.'), findsOneWidget);
    expect(find.widgetWithText(AppButton, L10n.retry), findsOneWidget);
    expect(rig.repo.startKeys, isEmpty);
    expect(rig.repo.getIds, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });
}

class _SlowStartRepo implements PlannerRepository {
  _SlowStartRepo(this._start);
  final Future<Result<PlanJob>> _start;
  int getCalls = 0;

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) => _start;

  @override
  Future<Result<PlanJob>> get(String jobId) async {
    getCalls++;
    return Ok(_job());
  }
}
