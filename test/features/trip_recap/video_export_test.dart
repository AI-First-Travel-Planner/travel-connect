// TASK-044 · TC-01 → TC-05, TC-12, TC-16, TC-18, TC-21: thông số video, lượt dựng, khung hình.

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/map/app_map.dart';
import 'package:travel_connect/core/map/map_viewport.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/video/video_exporter.dart';
import 'package:travel_connect/features/trip_recap/domain/film_timeline.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';
import 'package:travel_connect/features/trip_recap/domain/video_export.dart';
import 'package:travel_connect/features/trip_recap/presentation/frame_renderer.dart';
import 'package:travel_connect/features/trip_recap/state/video_export_controller.dart';

import '../../support/recording_app_map.dart';

class FakeExporter implements VideoExporter {
  bool saveAllowed = true;
  bool grants = true;
  int failAtFrame = -1;
  Completer<void>? finishing;
  final calls = <String>[];
  int frames = 0;

  int count(String name) => calls.where((c) => c == name).length;

  @override
  Future<bool> canSave() async => saveAllowed;

  @override
  Future<bool> requestSavePermission() async {
    calls.add('request');
    return grants;
  }

  @override
  Future<Result<void>> start({required int width, required int height, required int fps}) async {
    calls.add('start ${width}x$height@$fps');
    return const Ok(null);
  }

  @override
  Future<Result<void>> addFrame(Uint8List rgba) async =>
      frames++ == failAtFrame ? const Err(UnsupportedFailure()) : const Ok(null);

  @override
  Future<Result<String>> finish(String fileName) async {
    calls.add('finish');
    await finishing?.future;
    return Ok('/tam/$fileName');
  }

  @override
  Future<void> cancel() async => calls.add('cancel');
}

class _Frames implements VideoFrameSource {
  _Frames({this.ready = const Ok(null), this.onFrame});

  final Result<void> ready;
  final FutureOr<void> Function(int index)? onFrame;
  bool disposed = false;

  @override
  Future<Result<void>> prepare() async => ready;

  @override
  Future<Result<Uint8List>> frame(int index) async {
    await onFrame?.call(index);
    return Ok(Uint8List(4));
  }

  @override
  void dispose() => disposed = true;
}

class _NeverReady extends _Frames {
  @override
  Future<Result<void>> prepare() => Completer<Result<void>>().future;
}

const _short = VideoSpec(shape: VideoShape.portrait, speed: FilmSpeed.normal, filmSeconds: 1);

(ProviderContainer, VideoExportController, List<VideoExportState>) _controller(FakeExporter exporter) {
  final container = ProviderContainer(overrides: [videoExporterProvider.overrideWithValue(exporter)]);
  final states = <VideoExportState>[];
  container.listen(videoExportControllerProvider, (_, next) => states.add(next));
  addTearDown(container.dispose);
  return (container, container.read(videoExportControllerProvider.notifier), states);
}

const _a = MapLatLng(16.0611, 108.2272);
const _b = MapLatLng(16.0617, 108.2469);

const _film = RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      stops: [
        RecapStop(activityId: 'a', order: 1, name: 'Cầu Rồng', position: _a, address: 'Hải Châu, Đà Nẵng', startTime: '08:00'),
        RecapStop(activityId: 'b', order: 2, name: 'Mỹ Khê', position: _b, address: 'Sơn Trà, Đà Nẵng', startTime: '10:00'),
      ],
      moves: [
        RecapMove(fromActivityId: 'a', toActivityId: 'b', path: [_a, _b], mode: StopTravel.taxi, meters: 5000, minutes: 9),
      ],
    ),
  ],
);

/// Chỗ không có ghim, tuyến hay thẻ nào của khung thử.
const _mark = MapLatLng(16.0660, 108.2300);
const _land = Color(0xFFC0E0FF);
const _markColor = Color(0xFF00C000);

/// Bản đồ giả: nền một màu, một mốc xanh lá đúng chỗ của [_mark].
class _MarkedMap extends RecordingMapController {
  final captured = <MapViewport>[];
  Future<void> Function()? onCapture;

  @override
  Future<Result<MapSnapshot>> capture(MapLatLng center, double zoom) async {
    final viewport = MapViewport(center: center, zoom: zoom, size: VideoShape.portrait.mapSize);
    captured.add(viewport);
    await onCapture?.call();
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(_land, BlendMode.src)
      ..drawCircle(viewport.project(_mark), 8, Paint()..color = _markColor);
    final image = await recorder.endRecording().toImage(viewport.size.width.round(), viewport.size.height.round());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return Ok(MapSnapshot(image: png!.buffer.asUint8List(), viewport: viewport));
  }
}

FilmFrameSource _source(WidgetTester tester, AppMapController map, {VideoSpec? spec}) {
  final timeline = buildFilmTimeline(_film);
  return FilmFrameSource(
    view: tester.view,
    theme: AppTheme.light(),
    timeline: timeline,
    spec: spec ?? VideoSpec(shape: VideoShape.portrait, speed: FilmSpeed.normal, filmSeconds: timeline.total),
    cityOf: (_) => 'Đà Nẵng',
    map: Future.value(map),
  );
}

void main() {
  test('TC-01 · tên tệp bỏ dấu, gộp gạch nối', () {
    expect(videoFileName('Vũng Tàu'), 'Nhin-lai-Vung-Tau.mp4');
    expect(videoFileName('Đà Lạt'), 'Nhin-lai-Da-Lat.mp4');
    expect(videoFileName('Huế / Hội An'), 'Nhin-lai-Hue-Hoi-An.mp4');
    expect(videoFileName('Phượng Hoàng, Ỷ Tý'), 'Nhin-lai-Phuong-Hoang-Y-Ty.mp4');
    expect(videoFileName(null), 'Nhin-lai.mp4');
    expect(videoFileName(' /// '), 'Nhin-lai.mp4');
  });

  test('TC-02 · số khung và kích thước theo tuỳ chọn', () {
    const fast = VideoSpec(shape: VideoShape.portrait, speed: FilmSpeed.fast, filmSeconds: 30);
    expect(fast.frameCount, 450);
    expect((fast.width, fast.height), (720, 1280));
    const square = VideoSpec(shape: VideoShape.square, speed: FilmSpeed.fast, filmSeconds: 30);
    expect(square.frameCount, 450);
    expect((square.width, square.height), (720, 720));
    expect(fast.seconds, 18.75);
    expect(fast.filmTimeOf(24), closeTo(1.6, 1e-9));
  });

  group('Lượt dựng', () {
    test('TC-03 · chạy hết: đủ khung, tiến độ tăng tới 100, finish một lần', () async {
      final exporter = FakeExporter();
      final (_, controller, states) = _controller(exporter);
      final frames = _Frames();
      final outcome = await controller.make(spec: _short, fileName: 'Nhin-lai-Hue.mp4', frames: frames);

      expect(outcome, VideoExportOutcome.made);
      expect(exporter.frames, 24);
      expect(exporter.calls, ['start 720x1280@24', 'finish']);
      expect(frames.disposed, isTrue);
      final progress = [for (final s in states) if (s is VideoMaking) s.percent];
      expect(progress.first, 0);
      expect(progress.last, 100);
      expect(progress, [...progress]..sort());
      final made = states.last as VideoMade;
      expect((made.fileName, made.path), ('Nhin-lai-Hue.mp4', '/tam/Nhin-lai-Hue.mp4'));
    });

    test('TC-04 · huỷ giữa lượt: không gửi thêm khung, không finish, dọn một lần', () async {
      final exporter = FakeExporter();
      final (container, controller, _) = _controller(exporter);
      final frames = _Frames(
        onFrame: (i) {
          if (i == 5) controller.cancel();
        },
      );
      final outcome = await controller.make(spec: _short, fileName: 'a.mp4', frames: frames);

      expect(outcome, VideoExportOutcome.cancelled);
      expect(exporter.frames, 5);
      expect(exporter.count('finish'), 0);
      expect(exporter.count('cancel'), 1);
      expect(container.read(videoExportControllerProvider), isA<VideoIdle>());
      expect(frames.disposed, isTrue);
    });

    test('TC-05 · bộ mã hoá lỗi', () async {
      final exporter = FakeExporter()..failAtFrame = 3;
      final (container, controller, _) = _controller(exporter);
      expect(
        await controller.make(spec: _short, fileName: 'a.mp4', frames: _Frames()),
        VideoExportOutcome.failed,
      );
      expect(exporter.count('cancel'), 1);
      expect(exporter.count('finish'), 0);
      expect(container.read(videoExportControllerProvider), isA<VideoIdle>());
    });

    test('TC-05 · khung hình ném lỗi cũng về trạng thái chờ', () async {
      final exporter = FakeExporter();
      final (container, controller, _) = _controller(exporter);
      final frames = _Frames(onFrame: (_) => throw StateError('hỏng'));
      expect(await controller.make(spec: _short, fileName: 'a.mp4', frames: frames), VideoExportOutcome.failed);
      expect(exporter.count('cancel'), 1);
      expect(container.read(videoExportControllerProvider), isA<VideoIdle>());
    });

    test('TC-21 · bản đồ riêng không sẵn sàng thì báo lỗi, dọn một lần', () async {
      final exporter = FakeExporter();
      final (_, controller, _) = _controller(exporter);
      final outcome = await controller.make(
        spec: _short,
        fileName: 'a.mp4',
        frames: _Frames(ready: const Err(UnsupportedFailure())),
      );
      expect(outcome, VideoExportOutcome.failed);
      expect(exporter.frames, 0);
      expect(exporter.count('cancel'), 1);
    });

    test('TC-04 · huỷ lúc còn chờ bản đồ riêng: dừng ngay', () async {
      final exporter = FakeExporter();
      final (container, controller, _) = _controller(exporter);
      final run = controller.make(spec: _short, fileName: 'a.mp4', frames: _NeverReady());
      await Future<void>.delayed(Duration.zero);
      controller.cancel();
      expect(await run, VideoExportOutcome.cancelled);
      expect(exporter.calls, ['cancel']);
      expect(container.read(videoExportControllerProvider), isA<VideoIdle>());
    });

    test('đang lưu thì không huỷ được nữa: video đã vào Thư viện ảnh', () async {
      final exporter = FakeExporter()..finishing = Completer<void>();
      final (container, controller, _) = _controller(exporter);
      final run = controller.make(spec: _short, fileName: 'a.mp4', frames: _Frames());
      while (exporter.count('finish') == 0) {
        await Future<void>.delayed(Duration.zero);
      }
      expect((container.read(videoExportControllerProvider) as VideoMaking).saving, isTrue);
      controller.cancel();
      exporter.finishing!.complete();
      expect(await run, VideoExportOutcome.made);
      expect(container.read(videoExportControllerProvider), isA<VideoMade>());
      expect(exporter.count('cancel'), 0);
    });

    test('đang dựng thì không mở lượt thứ hai', () async {
      final exporter = FakeExporter();
      final (_, controller, _) = _controller(exporter);
      final gate = Completer<void>();
      final first = controller.make(spec: _short, fileName: 'a.mp4', frames: _Frames(onFrame: (_) => gate.future));
      final second = _Frames();
      expect(await controller.make(spec: _short, fileName: 'b.mp4', frames: second), VideoExportOutcome.cancelled);
      expect(second.disposed, isTrue);
      gate.complete();
      expect(await first, VideoExportOutcome.made);
      expect(exporter.count('finish'), 1);
    });

    test('rời màn khi đang dựng thì dọn tệp tạm', () async {
      final exporter = FakeExporter();
      final (container, controller, _) = _controller(exporter);
      final gate = Completer<void>();
      final run = controller.make(spec: _short, fileName: 'a.mp4', frames: _Frames(onFrame: (_) => gate.future));
      await Future<void>.delayed(Duration.zero);
      container.dispose();
      gate.complete();
      await run;
      expect(exporter.count('finish'), 0);
      expect(exporter.count('cancel'), greaterThanOrEqualTo(1));
    });
  });

  testWidgets('TC-21 · quá giờ chờ bản đồ riêng', (tester) async {
    final source = FilmFrameSource(
      view: tester.view,
      theme: AppTheme.light(),
      timeline: buildFilmTimeline(_film),
      spec: _short,
      cityOf: (_) => '',
      map: Completer<AppMapController>().future,
    );
    Result<void>? result;
    unawaited(source.prepare().then((r) => result = r));
    await tester.pump(const Duration(seconds: 19));
    expect(result, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(result, isA<Err<void>>());
    source.dispose();
  });

  testWidgets('TC-12, TC-18 · khung 720×1280, mốc trên nền rơi đúng chỗ của toạ độ', (tester) async {
    await tester.runAsync(() async {
      final map = _MarkedMap();
      final timeline = buildFilmTimeline(_film);
      final source = _source(tester, map);
      await source.prepare();
      // 1,6 giây: đã rời nơi đầu, camera khác lúc chụp nền.
      const index = 38;
      final bytes = (await source.frame(index) as Ok<Uint8List>).value;
      expect(bytes.length, 720 * 1280 * 4);

      final frame = timeline.frameAt(index / 24);
      expect(map.captured.single.center, isNot(frame.position));
      final at =
          MapViewport(center: frame.position, zoom: frame.zoom, size: VideoShape.portrait.size).project(_mark) *
          videoPixelRatio;
      var count = 0;
      var sum = Offset.zero;
      var land = 0;
      for (var y = 0; y < 1280; y++) {
        for (var x = 0; x < 720; x++) {
          final p = (y * 720 + x) * 4;
          final (r, g, b) = (bytes[p], bytes[p + 1], bytes[p + 2]);
          if (r < 40 && g > 150 && b < 40) {
            count++;
            sum += Offset(x + 0.5, y + 0.5);
          }
          if ((r - 0xC0).abs() < 4 && (g - 0xE0).abs() < 4 && b > 250) land++;
        }
      }
      expect(count, greaterThan(100), reason: 'thấy mốc trên nền');
      expect((sum / count.toDouble() - at).distance, lessThan(videoPixelRatio), reason: 'lệch dưới 1 dp');
      expect(land, greaterThan(720 * 1280 ~/ 3), reason: 'nền bản đồ phủ phần lớn khung');
      source.dispose();
    });
  });

  testWidgets('app về nền đúng lúc đang chụp: bỏ ảnh đó, quay lại thì chụp lại', (tester) async {
    await tester.runAsync(() async {
      final map = _MarkedMap();
      final source = _source(tester, map);
      await source.prepare();
      void to(List<AppLifecycleState> states) => states.forEach(tester.binding.handleAppLifecycleStateChanged);
      map.onCapture = () async {
        if (map.captured.length == 1) {
          to([AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);
        }
      };
      var done = false;
      final frame = source.frame(0).whenComplete(() => done = true);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(done, isFalse);
      expect(map.captured, hasLength(1));

      to([AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
      expect(await frame, isA<Ok<Uint8List>>());
      expect(map.captured, hasLength(2));
      source.dispose();
    });
  });

  testWidgets('TC-16 · đứng yên chụp một lần; cả phim chụp dưới một phần tư số khung', (tester) async {
    await tester.runAsync(() async {
      final map = _MarkedMap();
      final source = _source(tester, map);
      await source.prepare();
      for (var i = 0; i < 33; i++) {
        await source.frame(i);
      }
      expect(map.captured, hasLength(1));
      source.dispose();
    });
  });

  test('TC-16 · mọi khung đều được ảnh nền phủ kín', () {
    final timeline = buildFilmTimeline(_film);
    for (final shape in VideoShape.values) {
      final spec = VideoSpec(shape: shape, speed: FilmSpeed.normal, filmSeconds: timeline.total);
      MapViewport? base;
      var captures = 0;
      for (var i = 0; i < spec.frameCount; i++) {
        final next = backdropFor(timeline, spec, i, base);
        if (!identical(next, base)) captures++;
        base = next;
        expect(covers(base, frameViewport(timeline, spec, i)), isTrue, reason: '$shape khung $i');
      }
      expect(captures, lessThan(spec.frameCount / 4), reason: '$shape');
    }
  });

  test('TC-18 · điểm trên ảnh nền trùng chỗ của toạ độ trong khung, lệch dưới 1 dp', () {
    const backdrop = MapViewport(center: MapLatLng(16.0611, 108.2272), zoom: 14.6, size: Size(540, 960));
    const frame = MapViewport(center: MapLatLng(16.0630, 108.2300), zoom: 14.9, size: Size(360, 640));
    final rect = backdropRect(backdrop, frame);
    for (final p in const [_a, _b, MapLatLng(16.07, 108.22)]) {
      final onImage = backdrop.project(p);
      final drawn = Offset(
        rect.left + onImage.dx / backdrop.size.width * rect.width,
        rect.top + onImage.dy / backdrop.size.height * rect.height,
      );
      expect((drawn - frame.project(p)).distance, lessThan(1));
    }
  });

  testWidgets('TC-12 · khung video có ghi công, không có địa chỉ, điều khiển, tiền', (tester) async {
    final timeline = buildFilmTimeline(_film);
    Future<void> show(double t) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Center(
          child: SizedBox.fromSize(
            size: VideoShape.portrait.size,
            child: videoFrameScope(
              theme: AppTheme.light(),
              size: VideoShape.portrait.size,
              child: VideoFrameView(timeline: timeline, frame: timeline.frameAt(t), city: 'Đà Nẵng'),
            ),
          ),
        ),
      ),
    );
    await show(0);
    expect(find.text('© Vietmap · © OpenStreetMap contributors'), findsOneWidget);
    expect(find.text('Cầu Rồng'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.textContaining('Hải Châu'), findsNothing);
    expect(find.textContaining('Địa chỉ'), findsNothing);
    expect(find.textContaining(RegExp(r'\d đ')), findsNothing);
    expect(find.byType(Slider), findsNothing);
    expect(find.byType(IconButton), findsNothing);

    // Đang đi: có "Đang đến", không có phương tiện, quãng đường (AC-8).
    await show(2.4);
    expect(find.text('Đang đến'), findsOneWidget);
    expect(find.text('Mỹ Khê'), findsOneWidget);
    expect(find.textContaining('km'), findsNothing);
    expect(find.textContaining('Taxi'), findsNothing);
    expect(find.byIcon(AppIcons.travelTaxi), findsNothing);
    expect(find.byIcon(AppIcons.mapPinFill), findsOneWidget);
    expect(find.text('© Vietmap · © OpenStreetMap contributors'), findsOneWidget);
  });
}
