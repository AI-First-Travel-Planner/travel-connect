import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_illustration.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/widgets/planning_backdrop.dart';
import 'package:travel_connect/features/itinerary_options/presentation/widgets/planning_scenery.dart';
import 'package:travel_connect/features/itinerary_options/presentation/widgets/planning_sheet.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';

const tick = Duration(milliseconds: 3600);
Finder photo(String key) => find.image(AssetImage('assets/photos/$key.jpg'));
Future<void> show(
  WidgetTester t,
  List<String> names, {
  int step = 1,
  bool running = true,
  bool reduce = false,
  bool faded = false,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 780);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: PlanningBackdrop(names: names, step: step, running: running, faded: faded),
      ),
    ),
  );
}

PlanJob job([PlanJobStatus status = PlanJobStatus.running]) => PlanJob(
  id: '01900000-0000-7000-8000-0000000c0001',
  tripId: '01900000-0000-7000-8000-0000000b0001',
  kind: PlanJobKind.initial,
  status: status,
  optionCount: status == PlanJobStatus.succeeded ? 3 : null,
);

/// Máy chủ giả: mỗi lần hỏi trả [reply] hiện tại.
class FakePlanner implements PlannerRepository {
  Result<PlanJob> reply = Ok(job());
  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async => Ok(job());
  @override
  Future<Result<PlanJob>> get(String jobId) async => reply;
}

/// Màn RD-61 thật với chuyến gồm [names].
Future<FakePlanner> openScreen(
  WidgetTester t,
  List<String> names, {
  Size size = const Size(360, 780),
  double text = 1,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  final planner = FakePlanner();
  await t.pumpWidget(
    ProviderScope(
      overrides: [plannerRepositoryProvider.overrideWithValue(planner)],
      child: AppScope(
        state: AppState(),
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlanningScreen(
            serverTripId: job().tripId,
            draft: TripDraft(
              destinations: [for (final n in names) Destination(id: n, name: n, province: '')],
            ),
          ),
        ),
      ),
    ),
  );
  return planner;
}

/// Chạy từng khung như máy thật.
Future<void> run(WidgetTester t, int ms) async {
  for (var i = 0; i < ms; i += 100) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

String shownLabel(WidgetTester t) => t.widget<PlanningLabel>(find.byType(PlanningLabel)).name;
Finder get backdropImages => find.descendant(of: find.byType(PlanningBackdrop), matching: find.byType(Image));

void main() {
  for (final entry in const {
    'Vũng Tàu': ['nhinhaidang', 'haidang', 'baisau', 'tuongchua'],
    'Hội An': ['hoianst', 'hoian', 'hoianst'],
  }.entries) {
    testWidgets('TC-03/05 ${entry.key}', (t) async {
      for (final (i, key) in entry.value.indexed) {
        await show(t, [entry.key], step: i + 1);
        await t.pumpAndSettle();
        expect(photo(key), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
      }
    });
  }
  testWidgets('TC-04 lia theo bước khi nhảy thẳng đến bước 3', (t) async {
    await show(t, ['Đà Lạt']);
    Alignment angle() => t.widget<Image>(photo('dalat')).alignment as Alignment;
    expect(angle(), const Alignment(.56, -1));
    await show(t, ['Đà Lạt'], step: 3);
    await t.pump(const Duration(milliseconds: 1200));
    expect(angle().x, inExclusiveRange(.32, .56));
    await t.pump(const Duration(milliseconds: 1200));
    expect(angle(), const Alignment(.32, 1));
  });
  const places = ['Đà Nẵng', 'Côn Đảo', 'Huế'];
  testWidgets('TC-06 xoay vòng, bỏ nơi chưa có ảnh', (t) async {
    await show(t, places);
    expect(t.widget<Image>(photo('danang')).alignment, const Alignment(.76, 0));
    expect(find.text('Đà Nẵng'), findsOneWidget);
    await show(t, places, step: 4);
    await t.pump(tick);
    expect(photo('hue'), findsOneWidget);
    expect(find.text('Huế'), findsOneWidget);
    await t.pump(tick);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(photo('danang'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('TC-07 một nơi có ảnh vẫn có nhãn', (t) async {
    await show(t, ['Côn Đảo', 'Huế']);
    await t.pump(tick);
    expect(photo('hue'), findsOneWidget);
    expect(find.text('Huế'), findsOneWidget);
  });
  for (final steps in [
    [1, 2, 3, 4],
    [1, 4],
  ]) {
    testWidgets('TC-08/09 cảnh theo bước $steps', (t) async {
      for (final step in steps) {
        await show(t, ['Côn Đảo'], step: step);
        await t.pump(const Duration(milliseconds: 800));
        final moving = t.widget<PlanningScenery>(find.byType(PlanningScenery));
        expect((moving.from, moving.step), (step == 1 ? 1 : steps[steps.indexOf(step) - 1], step));
        await t.pumpAndSettle();
        expect(find.byType(Image), findsNothing);
        expect(t.widget<PlanningScenery>(find.byType(PlanningScenery)).step, step);
      }
    });
  }
  for (final name in ['Vũng Tàu', 'Đà Lạt', 'Côn Đảo']) {
    testWidgets('TC-10 thẻ $name', (t) async {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlanningDoneContent(count: 3, photos: PlaceImage.photosOf(name), onOpen: () {}),
          ),
        ),
      );
      await t.pumpAndSettle();
      if (name == 'Vũng Tàu') {
        for (final key in ['nhinhaidang', 'haidang', 'baisau']) {
          expect(photo(key), findsOneWidget);
        }
      } else if (name == 'Đà Lạt') {
        expect(t.widgetList<Image>(photo('dalat')).map((e) => (e.alignment as Alignment).x), [-.76, .04, .84]);
      } else {
        expect(find.byType(Image), findsNothing);
        final skies = t
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((w) => w.decoration)
            .whereType<BoxDecoration>()
            .map((d) => d.gradient)
            .whereType<LinearGradient>()
            .map((g) => g.colors);
        for (final colors in AppIllustration.planCards) {
          expect(skies, contains(colors));
        }
      }
    });
  }
  testWidgets('TC-11 tắt hiệu ứng', (t) async {
    await show(t, places, reduce: true);
    await t.pump(const Duration(seconds: 10));
    expect(photo('danang'), findsOneWidget);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
    await show(t, ['Vũng Tàu'], reduce: true);
    await show(t, ['Vũng Tàu'], step: 2, reduce: true);
    expect(photo('haidang'), findsOneWidget);
    expect(photo('nhinhaidang'), findsNothing);
  });
  for (final state in ['lỗi', 'mất mạng', 'xong']) {
    testWidgets('TC-12 dừng khi $state', (t) async {
      await show(t, places);
      await t.pump(const Duration(seconds: 2));
      await show(t, places, running: false, faded: state == 'lỗi');
      await t.pump(Duration(milliseconds: state == 'xong' ? 2500 : 10000));
      expect(photo('danang'), findsOneWidget);
      expect(find.text('Đà Nẵng'), findsOneWidget);
      if (state == 'mất mạng') {
        await show(t, places);
        await t.pump(tick);
        expect(find.text('Huế'), findsOneWidget);
      }
      await t.pumpWidget(const SizedBox());
    });
  }
  testWidgets('TC-13 lỗi tệp dùng cảnh vẽ', (t) async {
    await t.pumpWidget(const MaterialApp(home: PlanningImage(photo: 'missing', step: 4)));
    await t.pumpAndSettle();
    expect(find.byType(PlanningScenery), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('TC-14 nhãn dài chừa chỗ nút thu nhỏ', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 640);
    addTearDown(t.view.reset);
    final name = 'Địa danh rất dài ' * 8;
    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: PlanningLabel(name),
        ),
      ),
    );
    expect(t.getTopLeft(find.text(name)).dx, greaterThanOrEqualTo(60));
    expect(t.widget<Text>(find.text(name)).overflow, TextOverflow.ellipsis);
    expect(t.takeException(), isNull);
  });

  testWidgets('Màn khác che RD-61 thì dừng bộ đếm', (t) async {
    await show(t, places);
    final navigator = Navigator.of(t.element(find.byType(PlanningBackdrop)));
    navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await t.pumpAndSettle();
    await t.pump(tick);
    expect(find.text('Đà Nẵng', skipOffstage: false), findsOneWidget);
    navigator.pop();
    await t.pumpAndSettle();
    await t.pump(tick);
    expect(find.text('Huế'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('Mất mạng giữa lúc lia rồi chạy tiếp', (t) async {
    await show(t, ['Đà Lạt']);
    await show(t, ['Đà Lạt'], step: 3);
    await t.pump(const Duration(milliseconds: 600));
    AlignmentGeometry angle() => t.widget<Image>(photo('dalat')).alignment;
    final paused = angle();
    await show(t, ['Đà Lạt'], step: 3, running: false);
    await t.pump(tick);
    expect(angle(), paused);
    await show(t, ['Đà Lạt'], step: 3);
    await t.pumpAndSettle();
    expect(angle(), const Alignment(.32, 1));
  });

  testWidgets('Dừng giữa lúc mờ ảnh: hiện nốt đúng ảnh của nơi trên nhãn', (t) async {
    await show(t, places);
    await t.pump(tick);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(Image), findsNWidgets(2), reason: 'đang mờ từ Đà Nẵng sang Huế');
    await show(t, places, running: false, faded: true);
    await run(t, 2500);
    expect(find.byType(Image), findsOneWidget);
    expect(photo('hue'), findsOneWidget);
    await t.pump(const Duration(seconds: 10));
    expect(find.text('Huế'), findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('Đổi bước khi khung hình đang lia: đi tiếp từ góc đang hiện', (t) async {
    await show(t, ['Đà Lạt']);
    await show(t, ['Đà Lạt'], step: 2);
    await t.pump(const Duration(milliseconds: 1000));
    double x() => (t.widget<Image>(photo('dalat')).alignment as Alignment).x;
    final before = x();
    await show(t, ['Đà Lạt'], step: 3);
    expect(x(), moreOrLessEquals(before, epsilon: .001));
    await t.pumpAndSettle();
    expect(x(), .32);
  });

  group('Màn RD-61 thật', () {
    for (final status in [PlanJobStatus.succeeded, PlanJobStatus.failed]) {
      testWidgets('TC-12 ${status.name} giữa lúc đổi nơi: ảnh khớp nhãn', (t) async {
        final planner = await openScreen(t, ['Đà Nẵng', 'Huế']);
        await run(t, 2500);
        expect(shownLabel(t), 'Đà Nẵng');
        planner.reply = Ok(job(status));
        // Đổi nơi ở giây 3,6, lần hỏi ở giây 4 báo kết quả, tự mở RD-62 ở giây 6,6.
        await run(t, 3700);
        expect(shownLabel(t), 'Huế');
        expect(backdropImages, findsOneWidget);
        expect(find.descendant(of: find.byType(PlanningBackdrop), matching: photo('hue')), findsOneWidget);
        await t.pumpWidget(const SizedBox());
      });
    }

    testWidgets('TC-12 mất mạng thì đứng, có mạng lại thì đổi tiếp', (t) async {
      final planner = await openScreen(t, ['Đà Nẵng', 'Huế']);
      planner.reply = const Err(OfflineFailure());
      await run(t, 12000);
      expect(shownLabel(t), 'Đà Nẵng');
      planner.reply = Ok(job());
      await run(t, 6000);
      expect(shownLabel(t), 'Huế');
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('TC-10 nơi đầu chưa có ảnh: thẻ dùng ảnh của nơi đầu tiên có ảnh', (t) async {
      final planner = await openScreen(t, ['Côn Đảo', 'Huế']);
      planner.reply = Ok(job(PlanJobStatus.succeeded));
      await run(t, 3500);
      final fan = find.byKey(const ValueKey('planning-fan'));
      expect(find.descendant(of: fan, matching: photo('hue')), findsNWidgets(3));
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('TC-14 nhãn dài không đè nút thu nhỏ', (t) async {
      final name = 'Địa danh rất dài ' * 4;
      await openScreen(t, [name, 'Huế'], size: const Size(360, 640), text: 1.3);
      await run(t, 600);
      // Chỉ nơi có ảnh mới lên nhãn, nên đo vùng tối đa của nhãn.
      final button = t.getRect(find.byTooltip('Thu nhỏ, AI vẫn làm tiếp'));
      final label = t.getRect(find.descendant(of: find.byType(PlanningLabel), matching: find.byType(Align)).first);
      expect(label.left, greaterThanOrEqualTo(button.right));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  });
}
