// TASK-044 · TC-01 → TC-05, TC-12, TC-16, TC-18, TC-21: thông số video, lượt dựng, khung hình.
// TASK-222 · TC-T222-11 → 14, 17: nền nghiêng vẽ lại bằng phối cảnh, sáng tối theo giờ.
// TASK-223 · TC-T223-9, 11: ảnh nơi nằm trong khung dựng ngoài màn.

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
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
import 'package:travel_connect/features/trip_recap/presentation/film_frame.dart';
import 'package:travel_connect/features/trip_recap/presentation/film_vehicle.dart';
import 'package:travel_connect/features/trip_recap/presentation/frame_renderer.dart';
import 'package:travel_connect/features/trip_recap/state/film_photos.dart';
import 'package:travel_connect/features/trip_recap/state/video_export_controller.dart';

import '../../core/design_system/contrast_test.dart' show contrastRatio;
import '../../support/recording_app_map.dart';
import 'film_timeline_test.dart' show sampleFilm;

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

/// Bản đồ giả: nền một màu, một mốc xanh lá đúng chỗ của [mark].
class _MarkedMap extends RecordingMapController {
  _MarkedMap({this.land = _land, this.mark = _mark, this.fails = false});

  final Color land;
  final MapLatLng mark;
  final bool fails;
  final captured = <MapViewport>[];
  Future<void> Function()? onCapture;

  @override
  Future<Result<MapSnapshot>> capture(MapCamera camera) async {
    final viewport = MapViewport(
      center: camera.center,
      zoom: camera.zoom,
      size: VideoShape.portrait.mapSize,
      pitch: camera.pitch,
      bearing: camera.bearing,
    );
    captured.add(viewport);
    await onCapture?.call();
    if (fails) return const Err(UnsupportedFailure());
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(land, BlendMode.src)
      ..drawCircle(viewport.project(mark), 8, Paint()..color = _markColor);
    final image = await recorder.endRecording().toImage(viewport.size.width.round(), viewport.size.height.round());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return Ok(MapSnapshot(image: png!.buffer.asUint8List(), viewport: viewport));
  }
}

const _darkLand = Color(0xFF203040);

/// Phim một nơi, giờ [time].
RecapFilm _oneStop(String time) => RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      stops: [RecapStop(activityId: 'a', order: 1, name: 'Cầu Rồng', position: _a, startTime: time)],
      moves: const [],
    ),
  ],
);

/// Màu đất của khung đầu, lấy ở chỗ không có trời, tuyến, ghim hay thẻ.
Future<(int, int, int)> _landOfFirstFrame(
  WidgetTester tester,
  String time, {
  AppMapController? light,
  Future<AppMapController>? dark,
  int? expectedLength,
}) async {
  final source = _source(tester, light ?? _MarkedMap(), film: _oneStop(time), darkMap: dark);
  await source.prepare();
  final bytes = (await source.frame(0) as Ok<Uint8List>).value;
  if (expectedLength != null) expect(bytes.length, expectedLength);
  source.dispose();
  const p = (640 * 720 + 20) * 4;
  return (bytes[p], bytes[p + 1], bytes[p + 2]);
}

FilmFrameSource _source(
  WidgetTester tester,
  AppMapController map, {
  VideoSpec? spec,
  RecapFilm film = _film,
  Future<AppMapController>? darkMap,
  VideoPhotoLoader? photos,
}) {
  final timeline = buildFilmTimeline(film);
  return FilmFrameSource(
    photos: photos,
    darkMap: darkMap,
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
    expect(fast.frameCount, 480);
    expect((fast.width, fast.height), (720, 1280));
    const square = VideoSpec(shape: VideoShape.square, speed: FilmSpeed.fast, filmSeconds: 30);
    expect(square.frameCount, 480);
    expect((square.width, square.height), (720, 720));
    expect(fast.seconds, 20);
    expect(fast.filmTimeOf(24), closeTo(1.5, 1e-9));
  });

  test('TC-T222-17 · phim 30 giây: 1.5x ra 480 khung, 0.5x ra 1.440 khung', () {
    int count(FilmSpeed speed) => VideoSpec(shape: VideoShape.portrait, speed: speed, filmSeconds: 30).frameCount;
    expect((count(FilmSpeed.slow), count(FilmSpeed.normal), count(FilmSpeed.fast)), (1440, 720, 480));
    expect([for (final s in FilmSpeed.values) s.factor], [0.5, 1, 1.5]);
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
      final timeline = buildFilmTimeline(_film);
      // 6,5 giây: giữa đoạn đi, camera khác lúc chụp nền.
      const index = 156;
      final frame = timeline.frameAt(index / 24);
      const spec = VideoSpec(shape: VideoShape.portrait, speed: FilmSpeed.normal, filmSeconds: 10);
      final view = frameViewport(timeline, spec, index);
      // Mốc đặt ở góc trái giữa khung, xa tuyến, ghim và thẻ.
      final mark = view.unproject(const Offset(80, 300));
      final map = _MarkedMap(mark: mark);
      final source = _source(tester, map);
      await source.prepare();
      final bytes = (await source.frame(index) as Ok<Uint8List>).value;
      expect(bytes.length, 720 * 1280 * 4);

      expect(map.captured.single.center, isNot(frame.position));
      final at = view.project(mark) * videoPixelRatio;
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
      // Đứng ở nơi đầu, sau bìa.
      for (var i = 72; i < 105; i++) {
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

  group('TC-T222-11 · vẽ lại ảnh chụp bằng phối cảnh', () {
    const center = MapLatLng(16.0611, 108.2272);
    const zoom = 15.5;

    /// Điểm cách [center] [east], [north] dp ở mức phóng [zoom].
    MapLatLng ground(double east, double north) =>
        MapViewport.latLng(MapViewport.world(center) + Offset(east, -north) / MapViewport.worldSize(zoom));

    for (final shape in VideoShape.values) {
      test('$shape · lệch 10 độ, 100 dp, 0,4 mức phóng: điểm trên ảnh rơi đúng chỗ, lệch dưới 1 dp', () {
        final backdrop = MapViewport(
          center: ground(60, 80),
          zoom: zoom - 0.4,
          size: shape.mapSize,
          pitch: 60,
          bearing: 40,
        );
        final frame = MapViewport(center: center, zoom: zoom, size: shape.size, pitch: 60, bearing: 30);
        expect(covers(backdrop, frame), isTrue);
        final transform = backdropTransform(backdrop, frame);
        for (final p in [center, ground(100, 0), ground(0, 300), ground(-80, -60), ground(150, 500)]) {
          final drawn = transform.map(backdrop.project(p))!;
          expect((drawn - frame.project(p)).distance, lessThan(1), reason: '$p');
        }
      });
    }

    test('phần ảnh sau mắt của khung bị cắt trước khi vẽ', () {
      final backdrop = MapViewport(center: center, zoom: zoom - 0.4, size: const Size(640, 640), pitch: 60);
      // Khung vuông phóng gần hơn ảnh: mép dưới ảnh đã ra sau mắt.
      final frame = MapViewport(center: center, zoom: zoom + 0.5, size: const Size(360, 360), pitch: 60);
      final transform = backdropTransform(backdrop, frame);
      expect(transform.weightAt(const Offset(0, 640)), lessThan(0));
      final clip = backdropClip(backdrop, frame);
      expect(clip.length, greaterThanOrEqualTo(3));
      expect(clip, isNot(contains(const Offset(0, 640))));
      for (final corner in clip) {
        expect(transform.weightAt(corner), greaterThan(0), reason: '$corner');
        expect(transform.map(corner), isNotNull);
      }
      expect(clip, contains(Offset.zero));
    });

    test('không dùng lại ảnh khi khác độ nghiêng, lệch quá 0,5 mức phóng hoặc quá 15 độ', () {
      final backdrop = MapViewport(center: center, zoom: zoom - 0.4, size: const Size(640, 640), pitch: 60);
      MapViewport frame({double z = zoom, double pitch = 60, double bearing = 0}) =>
          MapViewport(center: center, zoom: z, size: const Size(360, 360), pitch: pitch, bearing: bearing);
      expect(covers(backdrop, frame()), isTrue);
      expect(covers(backdrop, frame(bearing: 350)), isTrue);
      expect(covers(backdrop, frame(pitch: 0)), isFalse);
      expect(covers(backdrop, frame(z: zoom + 0.6)), isFalse);
      expect(covers(backdrop, frame(bearing: 16)), isFalse);
    });
  });

  test('TC-T222-12 · mọi khung, ba tốc độ: nền phủ kín, mỗi kiểu chụp dưới một phần tư số khung', () {
    final timeline = buildFilmTimeline(sampleFilm);
    for (final shape in VideoShape.values) {
      for (final speed in FilmSpeed.values) {
        final spec = VideoSpec(shape: shape, speed: speed, filmSeconds: timeline.total);
        for (final dark in [false, true]) {
          MapViewport? base;
          var captures = 0;
          for (var i = 0; i < spec.frameCount; i++) {
            final darkness = timeline.frameAt(spec.filmTimeOf(i)).darkness;
            if (!(dark ? usesDarkMap(darkness) : usesLightMap(darkness))) continue;
            final next = backdropFor(timeline, spec, i, base);
            if (!identical(next, base)) captures++;
            base = next;
            final frame = frameViewport(timeline, spec, i);
            // Bốn góc khung đi ngược về ảnh đều nằm trong ảnh.
            final back = backdropTransform(base, frame).inverse;
            for (final corner in [
              Offset.zero,
              Offset(frame.size.width, 0),
              Offset(0, frame.size.height),
              Offset(frame.size.width, frame.size.height),
            ]) {
              final onImage = back.map(corner);
              expect(onImage, isNotNull, reason: '$shape $speed khung $i');
              expect((Offset.zero & base.size).inflate(0.5).contains(onImage!), isTrue,
                  reason: '$shape $speed khung $i: $onImage');
            }
          }
          expect(captures, greaterThan(0), reason: '$shape $speed $dark');
          expect(captures, lessThan(spec.frameCount / 4), reason: '$shape $speed $dark: $captures/${spec.frameCount}');
        }
      }
    }
  });

  testWidgets('TC-T222-13 · 12:00 nền sáng, 18:30 nền tối, 17:40 trộn cả hai', (tester) async {
    await tester.runAsync(() async {
      Future<(int, int, int)> at(String time) => _landOfFirstFrame(
        tester,
        time,
        dark: Future.value(_MarkedMap(land: _darkLand)),
        expectedLength: 720 * 1280 * 4,
      );
      void near((int, int, int) actual, (int, int, int) expected) {
        expect(actual.$1, closeTo(expected.$1, 4), reason: '$actual');
        expect(actual.$2, closeTo(expected.$2, 4), reason: '$actual');
        expect(actual.$3, closeTo(expected.$3, 4), reason: '$actual');
      }

      near(await at('12:00'), (0xC0, 0xE0, 0xFF));
      near(await at('18:30'), (0x20, 0x30, 0x40));
      near(await at('17:40'), (0x70, 0x88, 0xA0));
    });
  });

  testWidgets('TC-T222-14 · bản đồ tối lỗi khi xuất: vẫn dựng, có lớp phủ tối', (tester) async {
    await tester.runAsync(() async {
      // Lỗi khi nạp và lỗi khi chụp.
      for (final dark in [
        () => Future<AppMapController>.error(const UnsupportedFailure()),
        () => Future<AppMapController>.value(_MarkedMap(fails: true)),
      ]) {
        final (r, g, b) = await _landOfFirstFrame(tester, '18:30', dark: dark());
        expect(r, lessThan(0xA0), reason: 'đất tối đi: ($r, $g, $b)');
        expect(g, lessThan(0xB0));
        expect(b, greaterThan(0x30), reason: 'vẫn còn thấy nền, không đen kịt');
      }
    });
  });

  testWidgets('TC-T223-9 · khung dựng ngoài màn có ảnh nơi và nền tối lại', (tester) async {
    await tester.runAsync(() async {
      const red = Color(0xFFD00000);
      final url = Uri.parse('https://media.test/a.jpg');
      final film = RecapFilm(
        days: [
          RecapDay(
            dayNumber: 1,
            stops: [
              RecapStop(
                activityId: 'a',
                order: 1,
                name: 'Cầu Rồng',
                position: _a,
                startTime: '08:00',
                coverPhoto: RecapPhoto(url: url, width: 320, height: 320, author: 'Balou46'),
              ),
            ],
            moves: const [],
          ),
        ],
      );
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(red, BlendMode.src);
      final image = await recorder.endRecording().toImage(32, 32);
      final source = _source(
        tester,
        _MarkedMap(),
        film: film,
        photos: (_) async => FilmPictures(photos: FilmPhotos(videoReady: {url}), images: {url: image}),
      );
      await source.prepare();
      // Khung 100: 4,17 giây, ảnh đang hiện hẳn.
      final bytes = (await source.frame(100) as Ok<Uint8List>).value;
      var reds = 0;
      for (var p = 0; p < bytes.length; p += 4) {
        if (bytes[p] > 180 && bytes[p + 1] < 40 && bytes[p + 2] < 40) reds++;
      }
      expect(reds, greaterThan(50000), reason: 'polaroid có ảnh');
      const land = (640 * 720 + 20) * 4;
      expect(bytes[land], lessThan(0xA0), reason: 'nền tối lại sau polaroid');
      source.dispose();
    });
  });

  testWidgets('TC-T223-11 · chờ tải ảnh mới chuẩn bị xong; bỏ nguồn khung thì báo dừng tải', (tester) async {
    var stopped = false;
    final pictures = Completer<FilmPictures?>();
    final source = _source(
      tester,
      RecordingMapController(),
      photos: (cancelled) {
        unawaited(cancelled.then((_) => stopped = true));
        return pictures.future;
      },
    );
    var ready = false;
    unawaited(source.prepare().then((_) => ready = true));
    await tester.pump();
    expect((ready, stopped), (false, false));

    source.dispose();
    await tester.pump();
    expect(stopped, isTrue);
    pictures.complete(null);
    await tester.pump();
  });

  /// Khung video dựng thẳng trong cây test, cỡ [shape].
  Future<void> pumpFrame(WidgetTester tester, VideoShape shape, RecapFilm film) {
    final timeline = buildFilmTimeline(film);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Center(
          child: SizedBox.fromSize(
            size: shape.size,
            child: videoFrameScope(
              theme: AppTheme.light(),
              size: shape.size,
              // Giây 3: nơi đầu, sau bìa.
              child: VideoFrameView(timeline: timeline, frame: timeline.frameAt(3), city: 'Đà Nẵng'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('TASK-222 · khung vuông: thẻ nơi còn chỗ cho tên, không che La Cà', (tester) async {
    const film = RecapFilm(
      days: [
        RecapDay(
          dayNumber: 1,
          stops: [
            RecapStop(activityId: 'a', order: 1, name: 'Cầu Rồng', position: _a, startTime: '08:00'),
            RecapStop(activityId: 'b', order: 2, name: 'Mỹ Khê', position: _b, startTime: '10:00'),
          ],
          moves: [RecapMove(fromActivityId: 'a', toActivityId: 'b', mode: StopTravel.motorbike, meters: 2000)],
        ),
      ],
    );
    await pumpFrame(tester, VideoShape.square, film);
    // Cột chữ cạnh ảnh nhỏ: trước đây chỉ còn 16dp.
    final column = find.ancestor(of: find.text('Cầu Rồng'), matching: find.byType(Column)).first;
    expect(tester.getSize(column).width, greaterThan(150));
    expect(tester.getTopLeft(find.text('Đã đến')).dy, greaterThan(tester.getBottomLeft(find.byType(FilmVehicle)).dy));
  });

  testWidgets('TASK-222 · giữa lúc chạng vạng, chữ màu nhấn vẫn đọc được trên thẻ', (tester) async {
    await pumpFrame(tester, VideoShape.portrait, _oneStop('17:40'));
    final surface = Color.lerp(AppColorPalette.light.surface, AppColorPalette.dark.surface, 0.5)!;
    for (final text in ['Đã đến', 'Ngày 1']) {
      for (final label in tester.widgetList<Text>(find.text(text))) {
        expect(contrastRatio(label.style!.color!, surface), greaterThan(2.5), reason: text);
      }
    }
  });

  testWidgets('TC-12 · khung video có ghi công, địa chỉ, phương tiện; không điều khiển, tiền', (tester) async {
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
    await show(3);
    expect(find.text('© Vietmap · © OpenStreetMap contributors'), findsOneWidget);
    expect(find.text('Cầu Rồng'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('Hải Châu, Đà Nẵng'), findsOneWidget);
    expect(find.textContaining('Địa chỉ'), findsNothing);
    expect(find.textContaining(RegExp(r'\d đ')), findsNothing);
    expect(find.byType(Slider), findsNothing);
    expect(find.byType(IconButton), findsNothing);

    // Đang đi: cùng nội dung với phim trên màn (TASK-223 đổi AC-8).
    await show(5.4);
    expect(find.text('Đang đến'), findsOneWidget);
    expect(find.text('Mỹ Khê'), findsOneWidget);
    expect(find.text('Taxi, xe công nghệ · 5.0 km'), findsOneWidget);
    expect(find.textContaining(RegExp(r'\d đ')), findsNothing);
    // Dưới chân La Cà và ở hàng nhãn của thẻ.
    expect(find.byIcon(AppIcons.travelTaxi), findsNWidgets(2));
    expect(find.byIcon(AppIcons.mapPinFill), findsNothing);
    expect(find.text('© Vietmap · © OpenStreetMap contributors'), findsOneWidget);
  });
}
