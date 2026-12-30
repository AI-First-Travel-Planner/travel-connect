// TASK-123 · TC-08, TC-09: màn RD-65 tối ưu lịch trình: đang tính, kết quả, tắt một ngày, huỷ, các trạng thái rỗng,
// lỗi và mất mạng (design `rd-65-toi-uu-lich-trinh.md`, `itinerary-api.md` v0.13 §2.10).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_optimization.dart';
import 'package:travel_connect/features/itinerary/presentation/optimize_screen.dart';
import 'package:travel_connect/features/itinerary/state/itinerary_optimize_controller.dart';

import '../../../support/fake_server_itinerary.dart';
import '../../../support/optimization_fixture.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

class _Optimizer implements ItineraryOptimizeRepository {
  final versions = <int>[];
  final replies = <FutureOr<Result<ItineraryOptimization>> Function()>[];

  @override
  Future<Result<ItineraryOptimization>> preview(String tripId, int version) async {
    versions.add(version);
    if (replies.isNotEmpty) return replies.removeAt(0)();
    return Ok(sampleOptimization(baseVersion: version));
  }
}

Widget _host(FakeServerItinerary server, _Optimizer optimizer) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    itineraryRepositoryProvider.overrideWithValue(server),
    itinerarySaveRepositoryProvider.overrideWithValue(server),
    itineraryOptimizeRepositoryProvider.overrideWithValue(optimizer),
    itineraryClockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 30, 3)),
  ],
  child: MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<OptimizeApplied>(builder: (_) => const OptimizeScreen(tripId: optimizeTripId))),
            child: const Text('Mở RD-65'),
          ),
        ),
      ),
    ),
  ),
);

void _test(String description, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

/// Dựng và mở RD-65 trên lịch v5.
Future<(FakeServerItinerary, _Optimizer)> _open(WidgetTester tester, {_Optimizer? optimizer}) async {
  final server = FakeServerItinerary(optimizeItinerary());
  final opt = optimizer ?? _Optimizer();
  await tester.pumpWidget(_host(server, opt));
  await tester.tap(find.text('Mở RD-65'));
  await tester.pumpAndSettle();
  return (server, opt);
}

ItineraryOptimization _outcome(OptimizationOutcome outcome, List<OptimizedDay> days) =>
    ItineraryOptimization(baseVersion: 5, outcome: outcome, days: days);

AppButton _button(WidgetTester tester, String label) => tester.widget<AppButton>(find.widgetWithText(AppButton, label));

void main() {
  group('TC-08 · RD-65 kết quả', () {
    _test('(a) đang chờ POST: câu chờ, câu trấn an, nút Huỷ', (tester) async {
      final gate = Completer<Result<ItineraryOptimization>>();
      await _open(tester, optimizer: _Optimizer()..replies.add(() => gate.future));

      expect(find.text(L10n.optimizeThinking), findsOneWidget);
      expect(find.text(L10n.optimizeOnlyOnApply), findsOneWidget);
      expect(find.text(L10n.optimizeCancel), findsOneWidget);
      expect(tester.widget<AppMascot>(find.byType(AppMascot)).motion, MascotMotion.waiting);

      gate.complete(Ok(sampleOptimization()));
      await tester.pumpAndSettle();
    });

    _test('(b) kết quả: thanh trên, một thẻ ngày 2, so sánh, chú thích, nhãn AI, không thanh tab', (tester) async {
      await _open(tester);

      expect(find.text(L10n.optimizeReorder), findsOneWidget);
      expect(find.byKey(const ValueKey('rd65-day-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('rd65-day-1')), findsNothing);
      expect(find.byKey(const ValueKey('rd65-day-3')), findsNothing);
      expect(find.text('60 phút còn 35 phút'), findsOneWidget);
      expect(find.text('Chợ Hội An'), findsOneWidget);
      expect(find.text('Trước ở 13:40'), findsOneWidget);
      expect(find.text('Trước ở 10:20'), findsOneWidget);
      expect(find.text('Trước ở 08:30'), findsNothing);
      expect(find.text('10:15'), findsOneWidget);
      expect(find.text(L10n.optimizeTravelTime), findsOneWidget);
      expect(find.text('Bớt 25 phút'), findsOneWidget);
      expect(find.text('95 phút'), findsOneWidget);
      expect(find.text('70 phút'), findsOneWidget);
      expect(find.text(L10n.optimizeTravelCost), findsOneWidget);
      expect(find.text(L10n.orderAi), findsOneWidget);
      expect(find.text(L10n.optimizeEstimate), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);
      expect(find.text('Ít tiền đi lại'), findsNothing);
      expect(_button(tester, L10n.optimizeApply).onPressed, isNotNull);
      expect(find.bySemanticsLabel('Hiện tại 95 phút'), findsOneWidget);
      expect(find.bySemanticsLabel('Sau khi đổi 70 phút'), findsOneWidget);
    });

    _test('(c) tắt ngày 2: thẻ mờ, "Không đổi", Áp dụng khoá; bật lại thì mở', (tester) async {
      await _open(tester);

      await tester.tap(find.bySemanticsLabel('Áp dụng thay đổi ngày 2'));
      await tester.pumpAndSettle();

      final card = tester.widget<Opacity>(
        find.descendant(of: find.byKey(const ValueKey('rd65-day-2')), matching: find.byType(Opacity)).first,
      );
      expect(card.opacity, lessThan(1));
      expect(find.text(L10n.optimizeNoChange), findsOneWidget);
      expect(find.text('Bớt 25 phút'), findsNothing);
      expect(_button(tester, L10n.optimizeApply).onPressed, isNull);

      await tester.tap(find.bySemanticsLabel('Áp dụng thay đổi ngày 2'));
      await tester.pumpAndSettle();
      expect(_button(tester, L10n.optimizeApply).onPressed, isNotNull);
    });

    _test('(d) chạm Huỷ lúc đang chờ: về màn trước, không gửi PUT', (tester) async {
      final gate = Completer<Result<ItineraryOptimization>>();
      final (server, _) = await _open(tester, optimizer: _Optimizer()..replies.add(() => gate.future));

      await tester.tap(find.text(L10n.optimizeCancel));
      await tester.pumpAndSettle();
      gate.complete(Ok(sampleOptimization()));
      await tester.pumpAndSettle();

      expect(find.text('Mở RD-65'), findsOneWidget);
      expect(find.text(L10n.optimizeThinking), findsNothing);
      expect(server.puts, isEmpty);
    });

    _test('quay lại sau khi xem kết quả: lịch không đổi, không gửi PUT', (tester) async {
      final (server, _) = await _open(tester);

      // `pageBack()` tìm tooltip 'Back'; locale vi ghi "Quay lại".
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Mở RD-65'), findsOneWidget);
      expect(server.puts, isEmpty);
    });
  });

  group('TC-09 · RD-65 rỗng, lỗi', () {
    _test('(a) no_improvement: câu rỗng, lý do ngày 3, Chọn mục tiêu khác, không Áp dụng', (tester) async {
      final optimizer = _Optimizer()
        ..replies.add(
          () => Ok(
            _outcome(OptimizationOutcome.noImprovement, [
              optimizedDay(1, OptimizedDayStatus.skipped, skipReason: OptimizationSkipReason.notUpcoming),
              optimizedDay(2, OptimizedDayStatus.unchanged, travel: const TravelMinutes(before: 40, after: 40)),
              optimizedDay(3, OptimizedDayStatus.skipped, skipReason: OptimizationSkipReason.routeDataMissing),
            ]),
          ),
        );
      await _open(tester, optimizer: optimizer);

      expect(find.text(L10n.optimizeNoBetter), findsOneWidget);
      expect(find.text(L10n.optimizeKept), findsOneWidget);
      expect(find.textContaining('chưa đủ dữ liệu đường đi nên giữ nguyên.'), findsOneWidget);
      expect(find.text(L10n.optimizeOtherGoal), findsOneWidget);
      expect(find.text(L10n.optimizeApply), findsNothing);
    });

    _test('(a) tiếp: "Chọn mục tiêu khác" mở lại tấm, chọn lại thì xem trước lần nữa', (tester) async {
      final optimizer = _Optimizer()
        ..replies.add(
          () => Ok(
            _outcome(OptimizationOutcome.noImprovement, [
              optimizedDay(2, OptimizedDayStatus.unchanged, travel: const TravelMinutes(before: 40, after: 40)),
            ]),
          ),
        );
      await _open(tester, optimizer: optimizer);

      await tester.tap(find.text(L10n.optimizeOtherGoal));
      await tester.pumpAndSettle();
      expect(find.text(L10n.optimizeSheetTitle), findsOneWidget);
      await tester.tap(find.text(L10n.optimizeReorderHint));
      await tester.pumpAndSettle();

      expect(optimizer.versions, [5, 5]);
      expect(find.text('Bớt 25 phút'), findsOneWidget);
    });

    _test('(b) insufficient_data: câu rỗng, mỗi ngày thiếu một dòng', (tester) async {
      final optimizer = _Optimizer()
        ..replies.add(
          () => Ok(
            _outcome(OptimizationOutcome.insufficientData, [
              optimizedDay(1, OptimizedDayStatus.skipped, skipReason: OptimizationSkipReason.notUpcoming),
              optimizedDay(2, OptimizedDayStatus.skipped, skipReason: OptimizationSkipReason.routeDataMissing),
              optimizedDay(3, OptimizedDayStatus.skipped, skipReason: OptimizationSkipReason.routeDataMissing),
            ]),
          ),
        );
      await _open(tester, optimizer: optimizer);

      expect(find.text(L10n.optimizeNoData), findsOneWidget);
      expect(find.text('Ngày 2 chưa đủ dữ liệu đường đi.'), findsOneWidget);
      expect(find.text('Ngày 3 chưa đủ dữ liệu đường đi.'), findsOneWidget);
      expect(find.text('Ngày 1 chưa đủ dữ liệu đường đi.'), findsNothing);
      expect(find.text(L10n.optimizeOtherGoal), findsOneWidget);
      expect(find.text(L10n.optimizeApply), findsNothing);
    });

    _test('(c) no_days_left: "Không còn ngày nào để tối ưu"', (tester) async {
      final optimizer = _Optimizer()
        ..replies.add(
          () => Ok(
            _outcome(OptimizationOutcome.noDaysLeft, [
              optimizedDay(1, OptimizedDayStatus.skipped, skipReason: OptimizationSkipReason.notUpcoming),
            ]),
          ),
        );
      await _open(tester, optimizer: optimizer);

      expect(find.text(L10n.optimizeNoDays), findsOneWidget);
      expect(find.text(L10n.optimizeOtherGoal), findsOneWidget);
      expect(find.text(L10n.optimizeApply), findsNothing);
    });

    _test('(d) improved có ngày intercity_travel_day: câu "có chuyến đi lại đã đặt giờ"', (tester) async {
      final optimizer = _Optimizer()
        ..replies.add(
          () => Ok(
            _outcome(OptimizationOutcome.improved, [
              optimizedDay(1, OptimizedDayStatus.skipped, skipReason: OptimizationSkipReason.intercityTravelDay),
              optimizedDay(
                2,
                OptimizedDayStatus.changed,
                travel: const TravelMinutes(before: 60, after: 35),
                activities: day2Optimized,
              ),
            ]),
          ),
        );
      await _open(tester, optimizer: optimizer);

      expect(find.textContaining('có chuyến đi lại đã đặt giờ nên giữ nguyên.'), findsOneWidget);
      expect(find.text(L10n.optimizeEstimate), findsOneWidget);
    });

    _test('(e) lỗi 5xx: StateView.failure có Thử lại, chạm thì preview lần hai', (tester) async {
      final optimizer = _Optimizer()..replies.add(() => const Err(ServerFailure()));
      await _open(tester, optimizer: optimizer);

      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      await tester.tap(find.text(_vi.stateRetry));
      await tester.pumpAndSettle();

      expect(optimizer.versions, [5, 5]);
      expect(find.text('Bớt 25 phút'), findsOneWidget);
    });

    _test('(f) mất mạng: câu mất mạng có Thử lại', (tester) async {
      final optimizer = _Optimizer()..replies.add(() => const Err(OfflineFailure()));
      await _open(tester, optimizer: optimizer);

      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      await tester.tap(find.text(_vi.stateRetry));
      await tester.pumpAndSettle();

      expect(optimizer.versions, [5, 5]);
    });

    _test('xem trước 404: đóng RD-65 và báo câu máy chủ', (tester) async {
      final optimizer = _Optimizer()
        ..replies.add(
          () => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND', messageVi: 'Chuyến đi chưa có lịch trình.')),
        );
      await _open(tester, optimizer: optimizer);

      expect(find.text('Mở RD-65'), findsOneWidget);
      expect(find.text('Chuyến đi chưa có lịch trình.'), findsOneWidget);
    });
  });

  group('Review TASK-123 · rời RD-65', () {
    _test('(A3) đang áp dụng: nút quay lại không rời RD-65; lưu xong thì đóng', (tester) async {
      final (server, _) = await _open(tester);
      server.gate = Completer<void>();

      await tester.tap(find.widgetWithText(AppButton, L10n.optimizeApply));
      await tester.pump();
      await tester.tap(find.byType(BackButton));
      // Nút đang quay vòng chờ: không đợi được tới lúc yên.
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Mở RD-65'), findsNothing);

      server.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Mở RD-65'), findsOneWidget);
      expect(server.puts, hasLength(1));
    });

    _test('(A1) áp dụng mất mạng rồi rời RD-65: snackbar Thử lại đóng, lịch được đọc lại', (tester) async {
      final (server, _) = await _open(tester);
      server.failures.add(const OfflineFailure());

      await tester.tap(find.widgetWithText(AppButton, L10n.optimizeApply));
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateRetry), findsOneWidget);
      final loads = server.loads;

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Mở RD-65'), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsNothing);
      expect(server.loads, loads + 1);
      expect(server.puts, hasLength(1));
    });

    _test('(R2-2) áp dụng mất mạng, đóng snackbar Thử lại rồi rời RD-65: lịch vẫn được đọc lại', (tester) async {
      final (server, _) = await _open(tester);
      server.failures.add(const OfflineFailure());

      await tester.tap(find.widgetWithText(AppButton, L10n.optimizeApply));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.byType(OptimizeScreen))).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateRetry), findsNothing);
      final loads = server.loads;

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Mở RD-65'), findsOneWidget);
      expect(server.loads, loads + 1);
    });
  });
}
