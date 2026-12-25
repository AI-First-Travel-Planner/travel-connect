// TASK-082 · TC-01 → TC-19, TC-23, TC-24: khung màn chờ RD-61 (ảnh, tờ trắng, cung đường bốn trạm, mọi trạng thái).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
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

const _title = 'Đợi mình xếp lịch nhé';
const _quick = 'Thường chưa tới một phút. Bạn cứ lướt app, xong mình báo.';
const _failedTitle = 'Chưa lên được lịch trình';
const _offlineTitle = 'Đang mất mạng';
const _inputs = 'Theo thông tin bạn nhập';
const _steps = ['Xem bạn muốn đi thế nào', 'Chọn nơi đáng ghé', 'Xếp lịch cho từng ngày', 'Soát lại và ước tính chi phí'];

PlanJob _job({
  PlanJobStatus status = PlanJobStatus.running,
  PlanJobStage? stage,
  int? optionCount,
  PlanJobFailure? failure,
}) => PlanJob(
  id: _jobId,
  tripId: _tripId,
  kind: PlanJobKind.initial,
  status: status,
  stage: stage,
  optionCount: optionCount,
  failure: failure,
);

typedef _Reply = Result<PlanJob>;

class _FakeRepo implements PlannerRepository {
  final startReplies = <_Reply>[];
  final getReplies = <_Reply>[];
  int posts = 0;
  int gets = 0;

  @override
  Future<_Reply> start(String tripId, {required String idempotencyKey}) async {
    posts++;
    return startReplies.isEmpty ? Ok(_job(status: PlanJobStatus.queued)) : startReplies.removeAt(0);
  }

  /// Hết kịch bản thì lượt vẫn chạy, máy chủ không nói thêm giai đoạn.
  @override
  Future<_Reply> get(String jobId) async {
    gets++;
    return getReplies.isEmpty ? Ok(_job()) : getReplies.removeAt(0);
  }
}

class _NoOptions implements PlanOptionsRepository {
  @override
  Future<Result<List<PlanOption>>> list(String jobId) async => const Ok([]);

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

class _Pushes extends NavigatorObserver {
  int replaced = 0;

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => replaced++;
}

TripDraft _draft(List<String> places, {bool full = true}) => TripDraft(
  destinations: [for (final p in places) Destination(id: p, name: p, province: '')],
  start: full ? DateTime(2027, 1, 15) : null,
  end: full ? DateTime(2027, 1, 17) : null,
  people: full ? 2 : null,
  budget: full ? 7000000 : null,
);

class _Rig {
  _Rig(this.tester);

  final WidgetTester tester;
  final repo = _FakeRepo();
  final state = AppState();
  final navigatorKey = GlobalKey<NavigatorState>();
  final pushes = _Pushes();
  Duration elapsed = Duration.zero;

  Future<void> open(
    TripDraft draft, {
    Size size = const Size(360, 780),
    double textScale = 1,
    Duration deadline = const Duration(seconds: 90),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          plannerRepositoryProvider.overrideWithValue(repo),
          planOptionsRepositoryProvider.overrideWithValue(_NoOptions()),
          planPollConfigProvider.overrideWithValue(
            PlanPollConfig(deadline: deadline, now: () => DateTime(2026, 12, 25).add(elapsed)),
          ),
        ],
        child: AppScope(
          state: state,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            navigatorObservers: [pushes],
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: Text('TRANG CHỦ')),
          ),
        ),
      ),
    );
    await push(PlanningScreen(draft: draft, serverTripId: _tripId));
  }

  Future<void> push(Widget screen) async {
    navigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => screen));
    await settle();
  }

  /// Đủ khung cho hoạt ảnh chuyển màn và đổi tờ trắng, chưa tới lần hỏi sau 2 giây.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Tới lần hỏi kế tiếp.
  Future<void> poll() async {
    elapsed += const Duration(seconds: 2);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  }

  Future<void> close() => tester.pumpWidget(const SizedBox());
}

Finder _asset(String name) =>
    find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == name);

Finder get _anyPhoto => find.byWidgetPredicate(
  (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName.startsWith('assets/photos/'),
);

Finder _mascot(String name) => _asset('assets/mascot/la_ca_$name.png');

final _minimize = find.byTooltip('Thu nhỏ, AI vẫn làm tiếp');
final _handle = find.byKey(const ValueKey('planning-handle'));
final _fan = find.byKey(const ValueKey('planning-fan'));
final _route = find.byKey(const ValueKey('planning-route'));

Finder _card(int n) => find.descendant(of: _fan, matching: find.text('$n'));

void main() {
  setUpAll(() async {
    // Phông thật: cỡ và số dòng của tên nơi phụ thuộc bề rộng chữ.
    final loader = FontLoader('Phudu')..addFont(rootBundle.load('assets/fonts/phudu/Phudu-Bold.ttf'));
    await loader.load();
  });

  testWidgets('TC-01 · đang tải: ảnh, tên nơi, bước 1, không có AppBar và phần trăm', (tester) async {
    final rig = _Rig(tester);
    await rig.open(_draft(['Đà Lạt']));

    expect(find.byType(AppBar), findsNothing);
    expect(_asset('assets/photos/dalat.jpg'), findsOneWidget);
    final name = tester.widget<Text>(find.text('Đà Lạt'));
    expect(name.style!.fontFamily, 'Phudu');
    expect(name.style!.fontSize, 64);
    expect(find.text('3 ngày, 2 người'), findsOneWidget);
    expect(find.text(_title), findsOneWidget);
    expect(find.text('Bước 1/4'), findsOneWidget);
    expect(find.text(_steps[0]), findsOneWidget);
    expect(_mascot('hi'), findsOneWidget);
    expect(_minimize, findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    await rig.close();
  });

  for (final (places, size) in [
    (['Hội An'], 64.0),
    (['Đà Nẵng'], 52.0),
    (['Phong Nha - Kẻ Bàng'], 38.0),
    (['Đà Lạt', 'Hội An', 'Huế'], 34.0),
  ]) {
    testWidgets('TC-02 · cỡ tên ${places.join(', ')} là $size', (tester) async {
      final rig = _Rig(tester);
      final draft = _draft(places);
      await rig.open(draft);

      final title = places.length == 1 ? places.single : 'Đà Lạt, Hội An và 1 nơi';
      expect(tester.widget<Text>(find.text(title)).style!.fontSize, size);
      await rig.close();
    });
  }

  testWidgets('icon thanh trạng thái màu sáng, không đụng thanh điều hướng của máy', (tester) async {
    final rig = _Rig(tester);
    await rig.open(_draft(['Đà Lạt']));

    final style = tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.descendant(of: find.byType(PlanningScreen), matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>)),
        )
        .value;
    expect(style.statusBarIconBrightness, Brightness.light);
    expect(style.systemNavigationBarColor, isNull, reason: 'đặt màu ở đây thì màn sau còn giữ màu đó');
    expect(style.systemNavigationBarIconBrightness, isNull);
    await rig.close();
  });

  testWidgets('viền và phần tô của tên cùng đường gốc chữ', (tester) async {
    final rig = _Rig(tester);
    await rig.open(_draft(['Đà Lạt']));

    final name = find.text('Đà Lạt');
    final fill = tester.renderObject<RenderParagraph>(find.descendant(of: name, matching: find.byType(RichText)));
    // Viền vẽ bằng `TextPainter` với đúng kiểu này, không qua `DefaultTextStyle`.
    final outline = TextPainter(
      text: TextSpan(text: 'Đà Lạt', style: tester.widget<Text>(name).style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: fill.constraints.maxWidth);
    addTearDown(outline.dispose);
    expect(
      fill.getDryBaseline(fill.constraints, TextBaseline.alphabetic),
      moreOrLessEquals(outline.computeDistanceToActualBaseline(TextBaseline.alphabetic), epsilon: 0.01),
    );
    await rig.close();
  });

  testWidgets('TC-03 · nơi không có ảnh: nền xanh đêm, không mượn ảnh nơi khác', (tester) async {
    final rig = _Rig(tester);
    await rig.open(_draft(['Côn Đảo']));

    expect(find.text('Côn Đảo'), findsOneWidget);
    expect(_anyPhoto, findsNothing);
    await rig.close();
  });

  testWidgets('TC-05 · bước theo giai đoạn máy chủ, nhảy bước thì các bước trước đã xong', (tester) async {
    final rig = _Rig(tester);
    rig.repo.getReplies.addAll([
      Ok(_job(stage: PlanJobStage.loadingPlaceData)),
      Ok(_job(stage: PlanJobStage.validatingAndCosting)),
      Ok(_job()),
    ]);
    await rig.open(_draft(['Đà Lạt']));

    await rig.poll();
    expect(find.text('Bước 2/4'), findsOneWidget);
    expect(find.text(_steps[1]), findsOneWidget);
    expect(_mascot('bando'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);

    await rig.poll();
    expect(find.text('Bước 4/4'), findsOneWidget);
    expect(find.text(_steps[3]), findsOneWidget);
    expect(_mascot('think'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNWidgets(3));

    await rig.poll();
    expect(find.text('Bước 4/4'), findsOneWidget, reason: 'giai đoạn trống thì giữ bước');
    expect(find.textContaining('%'), findsNothing);
    await rig.close();
  });

  testWidgets('TC-06 · thu nhỏ rồi mở lại: đúng bước ngay, không POST', (tester) async {
    final rig = _Rig(tester);
    rig.repo.getReplies.add(Ok(_job(stage: PlanJobStage.generatingCandidates)));
    await rig.open(_draft(['Đà Lạt']));
    await rig.poll();
    expect(find.text('Bước 3/4'), findsOneWidget);
    expect(_mascot('vali'), findsOneWidget);

    await tester.tap(_minimize);
    await rig.settle();
    expect(find.text('TRANG CHỦ'), findsOneWidget);
    expect(find.byType(PlanningScreen), findsNothing);

    final job = rig.state.running!;
    rig.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => PlanningScreen(draft: job.draft, existingJob: job)),
    );
    await tester.pump();
    // Khung đầu của route mới còn offstage (Navigator đo cho Hero).
    expect(find.text('Bước 3/4', skipOffstage: false), findsOneWidget, reason: 'đúng bước ngay khung đầu');
    await rig.settle();
    expect(find.text('Bước 3/4'), findsOneWidget);
    expect(rig.repo.posts, 1);
    await rig.close();
  });

  testWidgets('TC-07 · Thử lại sau failed: lượt mới bắt đầu từ bước 1', (tester) async {
    final rig = _Rig(tester);
    rig.repo.getReplies.addAll([
      Ok(_job(stage: PlanJobStage.generatingCandidates)),
      Ok(_job(status: PlanJobStatus.failed, stage: PlanJobStage.generatingCandidates)),
    ]);
    await rig.open(_draft(['Đà Lạt']));
    await rig.poll();
    await rig.poll();
    expect(find.text(_failedTitle), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, L10n.retry));
    await rig.settle();

    expect(find.text('Bước 1/4'), findsOneWidget);
    expect(rig.repo.posts, 2);
    await rig.close();
  });

  testWidgets('TC-08 · mở chi tiết: bốn bước và thông tin đã nhập; chạm lại thì thu gọn', (tester) async {
    final rig = _Rig(tester);
    await rig.open(_draft(['Đà Lạt']));
    const rows = ['15/01/2027 đến 17/01/2027', '2 người', '7.000.000 đ'];
    expect(find.text(_inputs), findsNothing);

    await tester.tap(find.byTooltip('Xem chi tiết'));
    await rig.settle();

    for (final line in [..._steps, _inputs, ...rows]) {
      expect(find.text(line), findsOneWidget, reason: line);
    }
    expect(_route, findsNothing);
    expect(find.byTooltip('Xem chi tiết'), findsNothing);

    await tester.tap(find.byTooltip('Thu gọn'));
    await rig.settle();
    for (final line in [_steps[1], _steps[2], _steps[3], _inputs, ...rows]) {
      expect(find.text(line), findsNothing, reason: line);
    }
    expect(_route, findsOneWidget);

    await tester.tap(_handle);
    await rig.settle();
    expect(find.text(_inputs), findsOneWidget, reason: 'tay nắm cũng mở');
    await rig.close();
  });

  testWidgets('TC-09 · chỉ có số người: một dòng', (tester) async {
    final rig = _Rig(tester);
    await rig.open(_draft(['Đà Lạt'], full: false)..people = 4);
    await tester.tap(_handle);
    await rig.settle();

    expect(find.text(_inputs), findsOneWidget);
    // Một ở dưới tên nơi, một ở chi tiết.
    expect(find.text('4 người'), findsNWidgets(2));
    expect(find.textContaining(' đến '), findsNothing);
    expect(find.textContaining(RegExp(r'\d đ$')), findsNothing);
    await rig.close();
  });

  testWidgets('TC-09 · không có trường nào: bỏ cả mục', (tester) async {
    final rig = _Rig(tester);
    await rig.open(_draft(['Đà Lạt'], full: false));
    await tester.tap(_handle);
    await rig.settle();

    expect(find.text(_steps[3]), findsOneWidget);
    expect(find.text(_inputs), findsNothing);
    await rig.close();
  });

  for (final (count, place, sub) in [
    (1, 'Đà Lạt', 'Bạn xem có hợp ý không nhé.'),
    (2, 'Đà Lạt', 'Bạn xem rồi chọn phương án ưng ý nhé.'),
    (3, 'Đà Lạt', 'Bạn xem rồi chọn phương án ưng ý nhé.'),
    (3, 'Côn Đảo', 'Bạn xem rồi chọn phương án ưng ý nhé.'),
  ]) {
    testWidgets('TC-10 · xong với $count phương án, $place', (tester) async {
      final rig = _Rig(tester);
      rig.repo.getReplies.add(Ok(_job(status: PlanJobStatus.succeeded, optionCount: count)));
      await rig.open(_draft([place]));
      await rig.poll();

      expect(find.text('Có $count phương án cho bạn'), findsOneWidget);
      expect(find.text(sub), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Xem $count phương án'), findsOneWidget);
      for (var n = 1; n <= 3; n++) {
        expect(_card(n), n <= count ? findsOneWidget : findsNothing);
      }
      expect(_mascot('happy'), findsOneWidget);
      expect(_minimize, findsNothing);
      expect(_route, findsNothing);
      // Ảnh nền và mỗi thẻ một ảnh; nơi không có ảnh thì không ảnh nào.
      expect(_anyPhoto, place == 'Côn Đảo' ? findsNothing : findsNWidgets(count + 1));
      await rig.close();
    });
  }

  testWidgets('TC-11 · tự mở RD-62 sau đúng 2,6 giây', (tester) async {
    final rig = _Rig(tester);
    rig.repo.getReplies.add(Ok(_job(status: PlanJobStatus.succeeded, optionCount: 2)));
    await rig.open(_draft(['Đà Lạt']));
    // `open` đã đi 600 ms, lượt gửi ở mốc 100 ms: lần hỏi đầu rơi đúng sau 1500 ms nữa.
    await tester.pump(const Duration(milliseconds: 1499));
    expect(rig.repo.gets, 0);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('Có 2 phương án cho bạn'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump();
    expect(find.byType(OptionsScreen, skipOffstage: false), findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(find.byType(OptionsScreen, skipOffstage: false), findsOneWidget);
    await rig.close();
  });

  testWidgets('TC-12 · bấm cụm thẻ: mở RD-62 ngay, đúng một lần', (tester) async {
    final rig = _Rig(tester);
    rig.repo.getReplies.add(Ok(_job(status: PlanJobStatus.succeeded, optionCount: 3)));
    await rig.open(_draft(['Đà Lạt']));
    await rig.poll();
    await tester.pump(const Duration(milliseconds: 500));

    final at = tester.getCenter(_fan);
    await tester.tapAt(at);
    await tester.tapAt(at);
    await tester.pump();
    expect(find.byType(OptionsScreen, skipOffstage: false), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    expect(rig.pushes.replaced, 1);
    await rig.close();
  });

  for (final count in [null, 0, 4]) {
    testWidgets('TC-13 · optionCount $count: câu và nút không có số, không có thẻ', (tester) async {
      final rig = _Rig(tester);
      rig.repo.getReplies.add(Ok(_job(status: PlanJobStatus.succeeded, optionCount: count)));
      await rig.open(_draft(['Đà Lạt']));
      await rig.poll();

      expect(find.text('Đã có phương án cho bạn'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Xem phương án'), findsOneWidget);
      expect(_fan, findsNothing);
      expect(find.textContaining('Bạn xem'), findsNothing);

      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pump();
      expect(find.byType(OptionsScreen), findsOneWidget, reason: 'vẫn tự mở');
      await rig.close();
    });
  }

  group('TC-14 · lỗi', () {
    void expectFailed(String message, {required bool retry}) {
      expect(find.text(_failedTitle), findsOneWidget);
      expect(find.text(message), findsOneWidget);
      expect(find.widgetWithText(AppButton, L10n.retry), retry ? findsOneWidget : findsNothing);
      expect(find.widgetWithText(AppButton, L10n.planningHome), findsOneWidget);
      expect(_mascot('oops'), findsOneWidget);
      expect(_route, findsNothing);
      expect(_minimize, findsNothing);
      expect(find.byType(ColorFiltered), findsOneWidget, reason: 'ảnh nhạt màu');
    }

    testWidgets('failed: câu của máy chủ', (tester) async {
      final rig = _Rig(tester);
      rig.repo.getReplies.add(
        Ok(
          _job(
            status: PlanJobStatus.failed,
            failure: const PlanJobFailure(code: 'PLANNER_NO_OPTION', messageVi: 'Chưa tạo được phương án nào.'),
          ),
        ),
      );
      await rig.open(_draft(['Đà Lạt']));
      await rig.poll();
      expectFailed('Chưa tạo được phương án nào.', retry: true);
      await rig.close();
    });

    testWidgets('hết giờ phía app', (tester) async {
      final rig = _Rig(tester);
      await rig.open(_draft(['Đà Lạt']), deadline: const Duration(seconds: 4));
      for (var i = 0; i < 3; i++) {
        await rig.poll();
      }
      expectFailed(_vi.stateErrorMessage, retry: true);
      await rig.close();
    });

    testWidgets('404 khi hỏi', (tester) async {
      final rig = _Rig(tester);
      rig.repo.getReplies.add(const Err(ApiFailure(code: 'PLANNER_JOB_NOT_FOUND')));
      await rig.open(_draft(['Đà Lạt']));
      await rig.poll();
      expectFailed(_vi.stateErrorMessage, retry: false);
      await rig.close();
    });

    testWidgets('bị huỷ', (tester) async {
      final rig = _Rig(tester);
      rig.repo.getReplies.add(Ok(_job(status: PlanJobStatus.cancelled)));
      await rig.open(_draft(['Đà Lạt']));
      await rig.poll();
      expectFailed('Lượt lên lịch đã dừng vì chuyến đi vừa thay đổi.', retry: false);
      await rig.close();
    });

    testWidgets('gửi lỗi 5xx', (tester) async {
      final rig = _Rig(tester);
      rig.repo.startReplies.add(const Err(ServerFailure()));
      await rig.open(_draft(['Đà Lạt']));
      expectFailed(_vi.stateErrorMessage, retry: true);
      await rig.close();
    });
  });

  testWidgets('TC-15 · mất mạng khi hỏi: ẩn cung đường, vẫn thu nhỏ được; có mạng lại thì về đúng bước', (tester) async {
    final rig = _Rig(tester);
    rig.repo.getReplies.addAll([
      Ok(_job(stage: PlanJobStage.loadingPlaceData)),
      const Err(OfflineFailure()),
      Ok(_job()),
    ]);
    await rig.open(_draft(['Đà Lạt']));
    await rig.poll();
    await rig.poll();

    expect(find.text(_offlineTitle), findsOneWidget);
    expect(find.descendant(of: find.byType(AppBanner), matching: find.text(_vi.stateOfflineMessage)), findsOneWidget);
    expect(_mascot('sleep'), findsOneWidget);
    expect(_route, findsNothing);
    expect(find.text(_quick), findsNothing);
    expect(_handle, findsNothing);
    expect(_minimize, findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, L10n.retry));
    await tester.pump();
    await tester.pump();
    expect(find.text('Bước 2/4'), findsOneWidget);
    expect(_route, findsOneWidget);
    expect(find.byType(AppBanner), findsNothing);
    expect(rig.repo.posts, 1);
    await rig.close();
  });

  testWidgets('TC-16 · mất mạng khi gửi: Thử lại, Về Trang chủ, không có thu nhỏ', (tester) async {
    final rig = _Rig(tester);
    rig.repo.startReplies.add(const Err(OfflineFailure()));
    await rig.open(_draft(['Đà Lạt']));

    expect(find.text(_offlineTitle), findsOneWidget);
    expect(find.descendant(of: find.byType(AppBanner), matching: find.text(_vi.stateOfflineMessage)), findsOneWidget);
    expect(find.widgetWithText(AppButton, L10n.retry), findsOneWidget);
    expect(find.widgetWithText(AppButton, L10n.planningHome), findsOneWidget);
    expect(_mascot('sleep'), findsOneWidget);
    expect(_minimize, findsNothing);
    await rig.close();
  });

  for (final done in [false, true]) {
    testWidgets('TC-17 · tắt hiệu ứng, ${done ? 'xong' : 'đang chạy'}: không khung nào được hẹn', (tester) async {
      final rig = _Rig(tester);
      rig.repo.getReplies.add(
        done
            ? Ok(_job(status: PlanJobStatus.succeeded, optionCount: 3))
            : Ok(_job(stage: PlanJobStage.generatingCandidates)),
      );
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      await rig.open(_draft(['Đà Lạt']));
      expect(tester.binding.hasScheduledFrame, isFalse);

      await rig.poll();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(find.text(done ? 'Có 3 phương án cho bạn' : 'Bước 3/4'), findsOneWidget);

      if (!done) {
        await tester.tap(_handle);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text(_inputs), findsOneWidget);
        expect(tester.binding.hasScheduledFrame, isFalse);
      }
      await rig.close();
    });
  }

  testWidgets('đang chạy thì có hiệu ứng; màn bị che thì dừng', (tester) async {
    final rig = _Rig(tester);
    await rig.open(_draft(['Đà Lạt']));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await rig.push(const Scaffold(body: Text('MÀN KHÁC')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.binding.hasScheduledFrame, isFalse);
    await rig.close();
  });

  const longTrip = ['Phong Nha - Kẻ Bàng', 'Buôn Ma Thuột', 'Phan Rang - Tháp Chàm', 'Côn Đảo', 'Hà Tiên'];
  for (final size in const [Size(360, 640), Size(412, 915)]) {
    for (final scale in const [1.0, 1.3]) {
      final at = '${size.width.toInt()}×${size.height.toInt()}, chữ $scale';

      testWidgets('TC-18 · $at: thu gọn, mở chi tiết', (tester) async {
        final rig = _Rig(tester);
        await rig.open(_draft(longTrip), size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        expect(_minimize.hitTestable(), findsOneWidget);
        await tester.ensureVisible(find.byTooltip('Xem chi tiết'));
        await tester.pump();
        await tester.tap(find.byTooltip('Xem chi tiết'));
        await rig.settle();
        expect(tester.takeException(), isNull);
        expect(_minimize.hitTestable(), findsOneWidget);
        await tester.ensureVisible(find.text('7.000.000 đ'));
        await tester.pump();
        expect(find.text('7.000.000 đ').hitTestable(), findsOneWidget);
        await rig.close();
      });

      testWidgets('TC-18 · $at: xong', (tester) async {
        final rig = _Rig(tester);
        rig.repo.getReplies.add(Ok(_job(status: PlanJobStatus.succeeded, optionCount: 3)));
        await rig.open(_draft(longTrip), size: size, textScale: scale);
        await rig.poll();
        await rig.settle();
        expect(tester.takeException(), isNull);
        final button = find.widgetWithText(AppButton, 'Xem 3 phương án');
        await tester.ensureVisible(button);
        await tester.pump();
        await tester.tap(button);
        await rig.settle();
        expect(find.byType(OptionsScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        await rig.close();
      });

      testWidgets('TC-18 · $at: lỗi', (tester) async {
        final rig = _Rig(tester);
        rig.repo.getReplies.add(
          Ok(
            _job(
              status: PlanJobStatus.failed,
              failure: const PlanJobFailure(
                code: 'X',
                messageVi:
                    'Chưa tạo được lịch trình do dịch vụ AI đang lỗi. Lịch trình đã lưu (nếu có) được giữ nguyên. '
                    'Bạn thử đổi ngày đi, bớt nơi đến hoặc tăng ngân sách rồi lên lịch lại nhé.',
              ),
            ),
          ),
        );
        await rig.open(_draft(longTrip), size: size, textScale: scale);
        await rig.poll();
        await rig.settle();
        expect(tester.takeException(), isNull);
        final home = find.widgetWithText(AppButton, L10n.planningHome);
        await tester.ensureVisible(home);
        await tester.pump();
        await tester.tap(home);
        await rig.settle();
        expect(find.text('TRANG CHỦ'), findsOneWidget);
        await rig.close();
      });

      testWidgets('TC-18 · $at: mất mạng', (tester) async {
        final rig = _Rig(tester);
        rig.repo.getReplies.add(const Err(OfflineFailure()));
        await rig.open(_draft(longTrip), size: size, textScale: scale);
        await rig.poll();
        await rig.settle();
        expect(tester.takeException(), isNull);
        final gets = rig.repo.gets;
        await tester.ensureVisible(find.text(L10n.retry));
        await tester.pump();
        await tester.tap(find.text(L10n.retry));
        await tester.pump();
        expect(rig.repo.gets, gets + 1);
        await rig.close();
      });
    }
  }

  test('TC-19 · giấy phép phông Phudu có ở trang Giấy phép', () async {
    AppTypography.registerLicense();
    final phudu = (await LicenseRegistry.licenses.toList()).where((e) => e.packages.contains('Phudu'));
    expect(phudu, hasLength(1));
    expect(phudu.single.paragraphs.map((p) => p.text).join('\n'), contains('SIL OPEN FONT LICENSE'));
  });

  testWidgets('TC-23 · hỏi lỗi 5xx: còn cung đường, có băng báo; Thử lại hỏi ngay, không POST', (tester) async {
    final rig = _Rig(tester);
    rig.repo.getReplies.addAll([Ok(_job(stage: PlanJobStage.loadingPlaceData)), const Err(ServerFailure())]);
    await rig.open(_draft(['Đà Lạt']));
    await rig.poll();
    await rig.poll();

    expect(_route, findsOneWidget);
    expect(find.text('Bước 2/4'), findsOneWidget);
    expect(find.text(_quick), findsOneWidget);
    expect(find.descendant(of: find.byType(AppBanner), matching: find.text(_vi.stateErrorMessage)), findsOneWidget);

    final gets = rig.repo.gets;
    await tester.tap(find.widgetWithText(TextButton, L10n.retry));
    await tester.pump();
    await tester.pump();
    expect(rig.repo.gets, gets + 1);
    expect(rig.repo.posts, 1);
    expect(find.byType(AppBanner), findsNothing);
    await rig.close();
  });

  testWidgets('TC-24 · vùng chạm từ 48dp, có nhãn bước cho trình đọc màn hình', (tester) async {
    final semantics = tester.ensureSemantics();
    final rig = _Rig(tester);
    rig.repo.getReplies.addAll([
      Ok(_job(stage: PlanJobStage.loadingPlaceData)),
      Ok(_job(status: PlanJobStatus.succeeded, optionCount: 2)),
    ]);
    await rig.open(_draft(['Đà Lạt']));
    await rig.poll();

    void expectBig(Finder f) {
      final size = tester.getSize(f);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }

    expectBig(_minimize);
    expectBig(_handle);
    expectBig(find.byTooltip('Xem chi tiết'));
    expect(find.bySemanticsLabel('Bước 2/4, Chọn nơi đáng ghé'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    await rig.poll();
    expectBig(_fan);
    expect(find.bySemanticsLabel(RegExp(r'^[123]$')), findsNothing, reason: 'cụm thẻ trùng nút nên ẩn');
    await rig.close();
    semantics.dispose();
  });
}
