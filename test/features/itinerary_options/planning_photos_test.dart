// TASK-182 · TC-T182-1 đến 11, 11b, hai ca thêm cho §6.3 và §6.5: ảnh nơi đến từ máy chủ ở màn chờ RD-61.
//
// Ca chỉ cần phần ảnh thì dựng thẳng `PlanningBackdrop`. Ca cần nút ⓘ, tờ trắng hoặc thẻ xoè thì dựng màn thật.
// Ảnh giải mã theo giờ thật, còn hiệu ứng và các bộ đếm chạy theo đồng hồ giả: ảnh chỉ về khi gọi `_loadImages`.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/presentation/destination_photo_loader.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/shared/photos/photo_info_sheet.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/widgets/planning_backdrop.dart';
import 'package:travel_connect/features/itinerary_options/presentation/widgets/planning_hero.dart';
import 'package:travel_connect/features/itinerary_options/presentation/widgets/planning_scenery.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';

import '../../core/shared/destinations/destination_photo_loader_test.dart'
    show destinationPhoto, setImageStatus, testWithPhotos;
import '../../support/destination_photos.dart' show FakeDestinationPhotos, drawnPhoto, photoPlace, shownPhotoAuthor;
import 'planning_backdrop_test.dart' show FakePlanner, backdropImages, job, photo, run, shownLabel;

/// Góc lia của bốn bước khi nơi có 1 đến 3 ảnh, như trước phiếu này.
const _angles = [Alignment(.56, -1), Alignment(-.32, -.2), Alignment(.32, 1), Alignment(.88, 0)];

const _screen = Size(360, 780);

/// Ảnh như màn thật đưa xuống: khung tính cỡ là rộng màn × (cao màn × 1,24).
PlanningServerPhoto _server(DestinationPhoto photo) => (
  photo: photo,
  image: destinationPhotoProvider(photo, frame: Size(_screen.width, _screen.height * 1.24), devicePixelRatio: 1),
);

/// Phần ảnh của chuyến một nơi. Gọi lại với [step] khác là đổi bước.
Future<void> _show(WidgetTester t, Destination place, {int step = 1, bool reduce = false}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = _screen;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: PlanningBackdrop(
          names: [place.name],
          step: step,
          running: true,
          faded: false,
          serverPhotos: {place.name: place.photos.map(_server).toList()},
        ),
      ),
    ),
  );
}

/// Chờ mọi ảnh đang tải về hết. Đồng hồ giả đứng yên, nên không đổi bước, đổi nơi hay chạy hiệu ứng.
/// Ảnh tải lần lượt, mỗi vòng xong một ảnh.
Future<void> _loadImages(WidgetTester t) async {
  await t.pump();
  for (var i = 0; i < 40; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump();
    if (imageCache.pendingImageCount == 0) break;
  }
  // Nút ⓘ nghe giá trị ghi sau khung hình nên có ở khung kế tiếp.
  await t.pump();
}

/// Đưa ảnh vào bộ đệm trước khi mở phần ảnh, như khi RD-31 đã hiện chúng.
Future<void> _preload(WidgetTester t, Destination place) async {
  for (final p in place.photos) {
    _server(p).image
        .resolve(ImageConfiguration.empty)
        .addListener(ImageStreamListener((info, _) => info.dispose()));
  }
  await _loadImages(t);
}

/// Ảnh của [author] đã tải xong và nằm trong bộ đệm, kể cả khi chưa được vẽ.
Future<bool> _loaded(String author) async {
  final status = await _server(destinationPhoto(author)).image.obtainCacheStatus(
    configuration: ImageConfiguration.empty,
  );
  return status!.keepAlive;
}

class _Client extends Fake implements HttpClient {
  _Client(this.route);

  final HttpClient Function(Uri url) route;

  @override
  Future<HttpClientRequest> getUrl(Uri url) => route(url).getUrl(url);
}

/// Ghi địa chỉ của từng lượt tải ảnh. Riêng ảnh của [broken] trả mã 400.
List<Uri> _traceLoads({String? broken}) {
  setImageStatus(400);
  final bad = debugNetworkImageHttpClientProvider!();
  setImageStatus(200);
  final good = debugNetworkImageHttpClientProvider!();
  final brokenUrl = broken == null ? null : destinationPhoto(broken).url;
  final loads = <Uri>[];
  debugNetworkImageHttpClientProvider = () => _Client((url) {
    loads.add(url);
    return url == brokenUrl ? bad : good;
  });
  return loads;
}

List<Uri> _urls(List<String> authors) => [for (final a in authors) destinationPhoto(a).url];

/// Máy chủ lên lịch giả, đếm số lần app hỏi trạng thái.
class _Planner extends FakePlanner {
  int polls = 0;

  @override
  Future<Result<PlanJob>> get(String jobId) {
    polls++;
    return super.get(jobId);
  }
}

/// Màn RD-61 thật của chuyến gồm [places]. Danh mục ảnh trả [catalog], mặc định là chính [places].
Future<_Planner> _open(
  WidgetTester t,
  List<Destination> places, {
  Result<List<Destination>>? catalog,
  Size size = _screen,
  double text = 1,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  t.view.padding = const FakeViewPadding(top: 24, bottom: 16);
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  final planner = _Planner();
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        plannerRepositoryProvider.overrideWithValue(planner),
        destinationPhotosRepositoryProvider.overrideWithValue(FakeDestinationPhotos(catalog ?? Ok(places))),
      ],
      child: AppScope(
        state: AppState(),
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlanningScreen(
            serverTripId: job().tripId,
            draft: TripDraft(
              destinations: [for (final p in places) Destination(id: p.id, name: p.name, province: '')],
              start: DateTime(2027, 1, 15),
              end: DateTime(2027, 1, 17),
              people: 2,
              budget: 7000000,
            ),
          ),
        ),
      ),
    ),
  );
  return planner;
}

/// Chạy đồng hồ giả tới khi có [text] (một nhịp hỏi trạng thái là 2 giây), thêm một khung cho nút ⓘ.
Future<void> _until(WidgetTester t, String text) async {
  for (var i = 0; i < 25 && find.text(text).evaluate().isEmpty; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.pump(const Duration(milliseconds: 100));
  expect(find.text(text), findsOneWidget);
}

/// Máy chủ báo giai đoạn của bước 2, chờ màn sang bước đó.
Future<void> _toStep2(WidgetTester t, _Planner planner) {
  planner.reply = Ok(
    PlanJob(
      id: job().id,
      tripId: job().tripId,
      kind: PlanJobKind.initial,
      status: PlanJobStatus.running,
      stage: PlanJobStage.loadingPlaceData,
    ),
  );
  return _until(t, 'Bước 2/4');
}

Finder _inBackdrop(Finder f) => find.descendant(of: find.byType(PlanningBackdrop), matching: f);

Finder _inFan(Finder f) => find.descendant(of: find.byKey(const ValueKey('planning-fan')), matching: f);

Finder _inSheet(Finder f) => find.descendant(of: find.byType(BottomSheet), matching: f);

final _minimize = find.byTooltip('Thu nhỏ, AI vẫn làm tiếp');

/// Tay nắm tờ trắng: chạm để mở hoặc thu gọn chi tiết.
final _handle = find.byKey(const ValueKey('planning-handle'));

double _opacity(WidgetTester t, Finder image) =>
    t.widget<Opacity>(find.ancestor(of: image, matching: find.byType(Opacity)).first).opacity;

List<double> _fanCrops(WidgetTester t) => [
  for (final image in t.widgetList<Image>(_inFan(find.byType(Image)))) (image.alignment as Alignment).x,
];

/// Bấm nút ⓘ của [place]: tấm ghi đúng nơi và tác giả.
Future<void> _openInfo(WidgetTester t, {required String place, required String author}) async {
  await t.tap(find.byTooltip('Thông tin ảnh $place'));
  await run(t, 600);
  for (final text in ['Thông tin ảnh', place, author]) {
    expect(_inSheet(find.text(text)), findsOneWidget, reason: text);
  }
}

Future<void> _closeInfo(WidgetTester t) async {
  await t.tap(_inSheet(find.byIcon(AppIcons.x)));
  await run(t, 600);
  expect(find.byType(BottomSheet), findsNothing);
}

/// Khung bao của [f] trên màn, tính cả góc nghiêng của tên chuyến.
Rect _bounds(WidgetTester t, Finder f) {
  final box = t.renderObject<RenderBox>(f);
  return MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
}

/// Thứ tự vẽ của lớp chứa [f] trong khung màn: số lớn hơn thì nằm trên.
int _layer(WidgetTester t, Finder f) {
  final layers = t.widget<CustomMultiChildLayout>(
    find.ancestor(of: f, matching: find.byType(CustomMultiChildLayout)).first,
  );
  return layers.children.indexOf(t.widget<LayoutId>(find.ancestor(of: f, matching: find.byType(LayoutId)).first));
}

/// Gỡ cây để huỷ các bộ đếm.
Future<void> _close(WidgetTester t) => t.pumpWidget(const SizedBox());

void main() {
  setUpAll(() async {
    // Phông thật: chỗ tên chuyến chiếm phụ thuộc bề rộng chữ.
    final loader = FontLoader('Phudu')..addFont(rootBundle.load('assets/fonts/phudu/Phudu-Bold.ttf'));
    await loader.load();
  });

  group('Phần ảnh, chuyến một nơi', () {
    /// Đi bước 1 đến 4, mỗi bước chờ hết hiệu ứng: đúng ảnh của [authors], góc lia theo bước.
    Future<void> walk(WidgetTester t, Destination place, List<String> authors) async {
      for (final (i, author) in authors.indexed) {
        await _show(t, place, step: i + 1);
        await t.pumpAndSettle();
        expect(find.byType(Image), findsOneWidget, reason: 'bước ${i + 1}');
        expect(drawnPhoto(author), findsOneWidget, reason: 'bước ${i + 1}');
        expect(t.widget<Image>(drawnPhoto(author)).alignment, _angles[i], reason: 'bước ${i + 1}');
      }
    }

    testWithPhotos('TC-T182-1 · AC-T182-1 · bốn ảnh đã tải: mỗi bước một ảnh, cắt giữa, mờ dần sang nhau', (t) async {
      final place = photoPlace('dl', 'Đà Lạt', ['A1', 'A2', 'A3', 'A4']);
      await _preload(t, place);

      for (var step = 1; step <= 4; step++) {
        await _show(t, place, step: step);
        // Ảnh đã trong bộ đệm nên có từ khung hình đầu, không nháy ảnh đóng gói.
        expect(drawnPhoto('A$step'), findsOneWidget);
        expect(photo('dalat'), findsNothing);
        if (step > 1) {
          await t.pump(const Duration(milliseconds: 700));
          expect(drawnPhoto('A${step - 1}'), findsOneWidget, reason: 'ảnh cũ còn ở dưới khi đang mờ');
          expect(_opacity(t, drawnPhoto('A$step')), inExclusiveRange(0, 1));
        }
        await t.pumpAndSettle();
        expect(find.byType(Image), findsOneWidget);
        expect(t.widget<Image>(drawnPhoto('A$step')).alignment, Alignment.center);
      }
      await _close(t);
    });

    testWithPhotos('TC-T182-2 · hai ảnh: lần lượt 1, 2, 1, 2, góc lia theo bước', (t) async {
      final place = photoPlace('dl', 'Đà Lạt', ['A1', 'A2']);
      await _preload(t, place);

      await walk(t, place, ['A1', 'A2', 'A1', 'A2']);
      await _close(t);
    });

    testWithPhotos('TC-T182-5 · ảnh thứ hai lỗi 400: dùng ba ảnh còn lại, không thử lại, không văng lỗi', (t) async {
      final loads = _traceLoads(broken: 'A2');
      final place = photoPlace('cd', 'Côn Đảo', ['A1', 'A2', 'A3', 'A4']);
      await _show(t, place);
      await _loadImages(t);

      await walk(t, place, ['A1', 'A3', 'A4', 'A1']);
      expect(loads, _urls(['A1', 'A2', 'A3', 'A4']));
      expect(t.takeException(), isNull);
      await _close(t);
    });

    testWithPhotos('TC-T182-9 · tắt hiệu ứng: ảnh máy chủ hiện ở lần đổi bước, đổi ngay, không lia', (t) async {
      final place = photoPlace('dl', 'Đà Lạt', ['A1', 'A2']);
      await _show(t, place, reduce: true);
      await _loadImages(t);
      expect(photo('dalat'), findsOneWidget, reason: 'chưa đổi bước thì giữ ảnh đóng gói');

      await _show(t, place, step: 2, reduce: true);
      void expectStill() {
        expect(find.byType(Image), findsOneWidget);
        expect(t.widget<Image>(drawnPhoto('A2')).alignment, _angles[1]);
        expect(_opacity(t, drawnPhoto('A2')), 1);
      }

      expectStill();
      await t.pump(const Duration(seconds: 2));
      expectStill();
      expect(t.binding.hasScheduledFrame, isFalse);
      await _close(t);
    });
  });

  group('Màn RD-61 thật', () {
    testWithPhotos('TC-T182-3 · AC-T182-2, 3 · ảnh về giữa bước 1: giữ ảnh đóng gói tới bước 2', (t) async {
      final planner = await _open(t, [
        photoPlace('dl', 'Đà Lạt', ['A1', 'A2']),
      ]);
      void expectBundled() {
        expect(find.text('Bước 1/4'), findsOneWidget);
        expect(backdropImages, findsOneWidget);
        expect(_inBackdrop(photo('dalat')), findsOneWidget);
        expect(find.byType(PhotoInfoButton), findsNothing);
      }

      await run(t, 500);
      expectBundled();
      await _loadImages(t);
      expect(await _loaded('A1') && await _loaded('A2'), isTrue);
      await run(t, 500);
      expectBundled();

      await _toStep2(t, planner);
      expect(_inBackdrop(drawnPhoto('A2')), findsOneWidget);
      expect(_inBackdrop(photo('dalat')), findsOneWidget, reason: 'đang mờ từ ảnh đóng gói sang');
      expect(shownPhotoAuthor(t), 'A2', reason: 'đang mờ thì tính là ảnh mới');
      await _close(t);
    });

    testWithPhotos('TC-T182-4 · AC-T182-3 · nơi chỉ có cảnh vẽ: ảnh về giữa bước 1 thì thay ngay', (t) async {
      await _open(t, [
        photoPlace('cd', 'Côn Đảo', ['A1', 'A2']),
      ]);
      await run(t, 500);
      expect(find.byType(PlanningScenery), findsOneWidget);
      expect(find.byType(PhotoInfoButton), findsNothing);

      await _loadImages(t);
      expect(find.text('Bước 1/4'), findsOneWidget);
      expect(find.byType(PlanningScenery), findsNothing);
      expect(backdropImages, findsOneWidget);
      expect(_opacity(t, _inBackdrop(drawnPhoto('A1'))), 1, reason: 'khung trước không có ảnh nên không mờ dần');
      expect(shownPhotoAuthor(t), 'A1');
      expect(t.takeException(), isNull);
      await _close(t);
    });

    testWithPhotos('TC-T182-6 · AC-T182-4 · mở tấm khi AI đang chạy: đúng tác giả, lượt vẫn được hỏi', (t) async {
      final planner = await _open(t, [
        photoPlace('cd', 'Côn Đảo', ['A1', 'A2']),
      ]);
      await _loadImages(t);
      expect(shownPhotoAuthor(t), 'A1');

      await _openInfo(t, place: 'Côn Đảo', author: 'A1');
      final afterOpen = planner.polls;
      await _toStep2(t, planner);
      expect(planner.polls, greaterThan(afterOpen));
      expect(_inBackdrop(drawnPhoto('A1')), findsOneWidget, reason: 'bị tấm che thì ảnh đứng yên');
      expect(_inBackdrop(drawnPhoto('A2')), findsNothing);
      expect(_inSheet(find.text('A1')), findsOneWidget);

      final beforeClose = planner.polls;
      await _closeInfo(t);
      expect(_inBackdrop(drawnPhoto('A2')), findsOneWidget);
      expect(shownPhotoAuthor(t), 'A2');
      await run(t, 2000);
      expect(planner.polls, greaterThan(beforeClose));
      await _close(t);
    });

    testWithPhotos('TC-T182-7 (a) · AC-T182-5 · xong khi đang hiện ảnh máy chủ: ba thẻ cùng ảnh đó', (t) async {
      final planner = await _open(t, [
        photoPlace('cd', 'Côn Đảo', ['A1', 'A2']),
      ]);
      await _loadImages(t);
      planner.reply = Ok(job(PlanJobStatus.succeeded));
      await _until(t, 'Có 3 phương án cho bạn');
      // Thẻ xoè xong, chưa tới lúc tự mở RD-62.
      await run(t, 1000);

      expect(_inBackdrop(drawnPhoto('A1')), findsOneWidget);
      expect(shownPhotoAuthor(t), 'A1');
      expect(_inFan(find.byType(Image)), findsNWidgets(3));
      expect(_inFan(drawnPhoto('A1')), findsNWidgets(3));
      expect(_fanCrops(t), [-.76, .04, .84]);
      expect(t.takeException(), isNull);
      await _close(t);
    });

    testWithPhotos('TC-T182-7 (b) · xong khi đang hiện ảnh đóng gói: thẻ như trước, ảnh về sau không thay', (t) async {
      final planner = await _open(t, [
        photoPlace('dl', 'Đà Lạt', ['A1', 'A2']),
      ]);
      await t.pump();
      planner.reply = Ok(job(PlanJobStatus.succeeded));
      await _until(t, 'Có 3 phương án cho bạn');
      await _loadImages(t);
      expect(await _loaded('A1'), isTrue);
      await run(t, 1000);

      expect(_inBackdrop(photo('dalat')), findsOneWidget);
      expect(find.byType(PhotoInfoButton), findsNothing);
      expect(_inFan(find.byType(Image)), findsNWidgets(3));
      expect(_inFan(photo('dalat')), findsNWidgets(3));
      expect(_fanCrops(t), [-.76, .04, .84]);
      expect(t.takeException(), isNull);
      await _close(t);
    });

    testWithPhotos('TC-T182-7 (c) · §6.5 · xong khi còn là cảnh vẽ: ảnh về sau không thay cảnh và thẻ', (t) async {
      final planner = await _open(t, [
        photoPlace('cd', 'Côn Đảo', ['A1']),
      ]);
      await t.pump();
      planner.reply = Ok(job(PlanJobStatus.succeeded));
      await _until(t, 'Có 3 phương án cho bạn');
      await _loadImages(t);
      expect(await _loaded('A1'), isTrue);
      await run(t, 1000);

      expect(_inBackdrop(find.byType(PlanningScenery)), findsOneWidget);
      expect(find.byType(PhotoInfoButton), findsNothing);
      expect(_inFan(find.byType(Image)), findsNothing);
      expect(t.takeException(), isNull);
      await _close(t);
    });

    testWithPhotos('TC-T182-8 · AC-T182-6 · hai nơi: tên, ảnh và tấm đổi cùng nhau, nhãn không chồng nút', (t) async {
      final loads = _traceLoads();
      await _open(t, [
        photoPlace('cd', 'Côn Đảo', ['C1', 'C2']),
        photoPlace('pq', 'Phú Quốc', ['P1', 'P2']),
      ]);
      await _loadImages(t);

      for (final (place, author) in [('Côn Đảo', 'C1'), ('Phú Quốc', 'P1')]) {
        expect(shownLabel(t), place);
        expect(_inBackdrop(drawnPhoto(author)), findsOneWidget);
        expect(shownPhotoAuthor(t), author);
        final label = t.getRect(find.descendant(of: find.byType(PlanningLabel), matching: find.byType(DecoratedBox)));
        expect(label.right, lessThanOrEqualTo(t.getRect(find.byType(PhotoInfoButton)).left));

        await _openInfo(t, place: place, author: author);
        // Màn bị che thì bộ đếm 3,6 giây dừng, đóng tấm thì đếm lại từ đầu.
        await _closeInfo(t);
        await run(t, 3600);
      }
      expect(shownLabel(t), 'Côn Đảo', reason: 'hết vòng thì quay lại nơi đầu');
      expect(shownPhotoAuthor(t), 'C1');
      expect(loads, _urls(['C1', 'P1']), reason: 'nhiều nơi thì mỗi nơi chỉ tải ảnh đầu');
      await _close(t);
    });

    testWithPhotos('TC-T182-8 (b) · §6.3 · nơi đứng trước vừa có ảnh: giữ nơi đang hiện, lượt sau mới tới', (t) async {
      await _open(t, [
        photoPlace('cd', 'Côn Đảo', ['C1']),
        photoPlace('hue', 'Huế', const []),
      ]);
      await _loadImages(t);
      void expectHue() {
        expect(shownLabel(t), 'Huế');
        expect(_inBackdrop(photo('hue')), findsOneWidget);
        expect(find.byType(PhotoInfoButton), findsNothing);
      }

      expect(await _loaded('C1'), isTrue);
      expectHue();
      await run(t, 3700);
      expect(shownLabel(t), 'Côn Đảo');
      expect(shownPhotoAuthor(t), 'C1');
      await run(t, 3600);
      expectHue();
      await _close(t);
    });

    testWithPhotos('TC-T182-10 (a) · lượt thất bại khi đang hiện ảnh máy chủ: ảnh nhạt màu, còn nút ⓘ', (t) async {
      final planner = await _open(t, [
        photoPlace('cd', 'Côn Đảo', ['A1']),
      ]);
      await _loadImages(t);
      planner.reply = Ok(job(PlanJobStatus.failed));
      await _until(t, 'Chưa lên được lịch trình');

      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.descendant(of: find.byType(ColorFiltered), matching: drawnPhoto('A1')), findsOneWidget);
      expect(shownPhotoAuthor(t), 'A1');
      await _close(t);
    });

    testWithPhotos('TC-T182-10 (b) · mất mạng giữa lượt khi đang hiện ảnh máy chủ: còn ảnh và nút ⓘ', (t) async {
      final planner = await _open(t, [
        photoPlace('cd', 'Côn Đảo', ['A1']),
      ]);
      await _loadImages(t);
      planner.reply = const Err(OfflineFailure());
      await _until(t, 'Đang mất mạng');

      expect(_inBackdrop(drawnPhoto('A1')), findsOneWidget);
      expect(shownPhotoAuthor(t), 'A1');
      await _close(t);
    });

    for (final (name, failure) in <(String, Failure)>[
      ('danh mục 500', const ServerFailure()),
      ('mất mạng', const OfflineFailure()),
    ]) {
      testWithPhotos('TC-T182-10 (c) · AC-T182-2 · $name: ảnh đóng gói, không nút ⓘ, lượt vẫn chạy', (t) async {
        final planner = await _open(t, [photoPlace('dl', 'Đà Lạt', const [])], catalog: Err(failure));
        void expectBundled() {
          expect(_inBackdrop(photo('dalat')), findsOneWidget);
          expect(find.byType(PhotoInfoButton), findsNothing);
          expect(find.byType(SnackBar), findsNothing);
        }

        await _loadImages(t);
        expectBundled();
        await _toStep2(t, planner);
        expectBundled();

        planner.reply = Ok(job(PlanJobStatus.failed));
        await _until(t, 'Chưa lên được lịch trình');
        expectBundled();
        expect(find.descendant(of: find.byType(ColorFiltered), matching: photo('dalat')), findsOneWidget);
        expect(t.takeException(), isNull);
        await _close(t);
      });
    }

    testWithPhotos('TC-T182-11 · 360×640, chữ 130%, tên dài: không tràn, nút ⓘ đủ lớn, không bị che', (t) async {
      const first = 'Vườn quốc gia Phong Nha - Kẻ Bàng, Quảng Trị';
      const second = 'Khu dự trữ sinh quyển Cần Giờ, Hồ Chí Minh';
      await _open(
        t,
        [
          photoPlace('pn', first, ['A1']),
          photoPlace('cg', second, ['B1']),
        ],
        size: const Size(360, 640),
        text: 1.3,
      );
      await _loadImages(t);
      await run(t, 600);

      final info = find.byType(PhotoInfoButton);
      void expectClear() {
        final button = t.getRect(info);
        expect(button.width, greaterThanOrEqualTo(48));
        expect(button.height, greaterThanOrEqualTo(48));
        expect(button.overlaps(t.getRect(_minimize)), isFalse);
        final title = find.descendant(of: find.byType(PlanningHero), matching: find.text('$first, $second'));
        expect(button.overlaps(_bounds(t, title)), isFalse);
        final label = t.getRect(find.descendant(of: find.byType(PlanningLabel), matching: find.byType(DecoratedBox)));
        expect(label.left, greaterThanOrEqualTo(t.getRect(_minimize).right));
        expect(label.right, lessThanOrEqualTo(button.left));
        expect(t.takeException(), isNull);
      }

      expectClear();
      await t.tap(_handle);
      await run(t, 600);
      expect(find.text('Theo thông tin bạn nhập'), findsOneWidget);
      expectClear();

      // Mở chi tiết trên máy nhỏ thì phần ảnh thấp nhất, nón La Cà lên tới chỗ nút.
      final pet = find.descendant(of: find.byType(PlanningHero), matching: find.byType(Image));
      expect(t.getRect(pet).overlaps(t.getRect(info)), isTrue);
      expect(_layer(t, info), greaterThan(_layer(t, pet)));
      await _openInfo(t, place: first, author: 'A1');
      expect(t.takeException(), isNull);
      await _close(t);
    });

    testWithPhotos('TC-T182-11b · mở rồi đóng chi tiết ba lần: không tải lại ảnh', (t) async {
      final loads = _traceLoads();
      await _open(t, [
        photoPlace('cd', 'Côn Đảo', ['A1', 'A2']),
      ]);
      await _loadImages(t);
      expect(loads, _urls(['A1', 'A2']));

      double height() => t.getSize(find.byType(PlanningBackdrop)).height;
      for (var i = 0; i < 3; i++) {
        final closed = height();
        await t.tap(_handle);
        await run(t, 600);
        await _loadImages(t);
        expect(height(), lessThan(closed), reason: 'phần ảnh phải đổi chiều cao thì ca này mới có nghĩa');
        await t.tap(_handle);
        await run(t, 600);
        await _loadImages(t);
        expect(height(), closed);
      }
      expect(loads, _urls(['A1', 'A2']));
      await _close(t);
    });
  });
}
