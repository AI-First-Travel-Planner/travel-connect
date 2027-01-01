// TASK-044 · TC-06 → TC-11, TC-15, TC-19, TC-20: tuỳ chọn phim và xuất video ở RD-15.
// TASK-222 · TC-T222-16, 22: tốc độ 0.5x 1x 1.5x và câu ở tấm Xuất video.
// TASK-223 · TC-T223-11, 12: tải ảnh trước khi dựng, câu nói đúng video gồm gì.

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/export/file_export_service.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/app_map.dart';
import 'package:travel_connect/core/map/map_viewport.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/video/video_exporter.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';
import 'package:travel_connect/features/trip_recap/domain/video_export.dart';
import 'package:travel_connect/features/trip_recap/presentation/film_frame.dart';
import 'package:travel_connect/features/trip_recap/presentation/frame_renderer.dart';
import 'package:travel_connect/features/trip_recap/presentation/recap_screen.dart';
import 'package:travel_connect/features/trip_recap/state/recap_controller.dart';
import 'package:travel_connect/features/trip_recap/state/video_export_controller.dart';

import '../../support/recording_app_map.dart';

const _p = MapLatLng(10.33, 107.09);
const _q = MapLatLng(10.35, 107.10);

RecapStop _stop(String id, MapLatLng at) =>
    RecapStop(activityId: id, order: 1, name: 'Nơi $id', position: at, startTime: '08:00', endTime: '10:00');

/// Ngày 1: 2,3 + 2,78 + 2,3 giây; sang ngày 1,6; ngày 2: 2,3 giây. Tổng 11,28.
final _film = RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      destinationId: 'vt',
      stops: [_stop('a', _p), _stop('b', _q)],
      moves: const [RecapMove(fromActivityId: 'a', toActivityId: 'b', meters: 5000)],
    ),
    RecapDay(dayNumber: 2, destinationId: 'vt', stops: [_stop('c', _p)], moves: const []),
  ],
);

const _trip = TripSummary(
  id: 'trip-1',
  title: 'Vũng Tàu cuối tuần',
  destinations: [TripDestinationRef(destinationId: 'vt', name: 'Vũng Tàu', order: 1)],
  membership: TripMembership(status: MembershipStatus.active),
);

class _Repo implements RecapRepository {
  _Repo(this.film);
  final RecapFilm film;
  @override
  Future<Result<RecapFilm>> load(String tripId) async => Ok(film);
  @override
  Future<Result<RecapPhoto?>> placePhoto(String placeId) async => const Ok(null);
}

/// Ảnh không bao giờ tải xong.
class _Hanging extends ImageProvider<_Hanging> {
  @override
  Future<_Hanging> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Hanging key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
}

/// Bản đồ riêng chụp lỗi: lượt dựng qua được bước chuẩn bị rồi dừng ở khung đầu.
class _BrokenMap extends RecordingMapController {
  @override
  Future<Result<MapSnapshot>> capture(MapCamera camera) async => const Err(UnsupportedFailure());
}

final _photoFilm = RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      stops: [
        RecapStop(
          activityId: 'a',
          order: 1,
          name: 'Nơi a',
          position: _p,
          startTime: '08:00',
          placeId: 'p1',
          origin: RecapPlaceOrigin.catalog,
          coverPhoto: RecapPhoto(
            url: Uri.parse('https://media.test/a.jpg'),
            width: 320,
            height: 320,
            author: 'Balou46',
          ),
        ),
      ],
      moves: const [],
    ),
  ],
);

/// Bấm "Tạo video" với khung thật và ảnh treo, cho bản đồ riêng sẵn sàng: chỉ còn chờ ảnh.
Future<_Rig> _makeWhilePhotosHang(WidgetTester tester) async {
  final rig = await _open(tester, film: _photoFilm, realFrames: true, images: (_) => _Hanging());
  await _make(tester);
  // Bản đồ của phim, hai bản đồ chụp nền sáng và tối (thẻ kết của TASK-224 luôn cần bản tối).
  expect(rig.map.mounted, hasLength(3));
  for (final capture in rig.map.mounted.skip(1)) {
    capture.onStyleLoaded(_BrokenMap());
  }
  await tester.pump();
  return rig;
}

class _Exporter implements VideoExporter {
  bool saveAllowed = true;
  bool grants = true;
  bool failsToStart = false;
  Completer<Result<String>>? finishing;
  final calls = <String>[];

  @override
  Future<bool> canSave() async => saveAllowed;
  @override
  Future<bool> requestSavePermission() async {
    calls.add('request');
    return grants;
  }

  @override
  Future<Result<void>> start({required int width, required int height, required int fps}) async {
    calls.add('start ${width}x$height');
    return failsToStart ? const Err(UnsupportedFailure()) : const Ok(null);
  }

  @override
  Future<Result<void>> addFrame(Uint8List rgba) async => const Ok(null);
  @override
  Future<Result<String>> finish(String fileName) async {
    calls.add('finish');
    return finishing?.future ?? Future.value(Ok('/tam/$fileName'));
  }

  @override
  Future<void> cancel() async => calls.add('cancel');
}

/// Mỗi khung chờ [step] để thấy được tiến độ giữa lượt.
class _Frames implements VideoFrameSource {
  static const step = Duration(milliseconds: 10);
  @override
  Future<Result<void>> prepare() async => const Ok(null);
  @override
  Future<Result<Uint8List>> frame(int index) => Future.delayed(step, () => Ok(Uint8List(4)));
  @override
  void dispose() {}
}

class _Files extends FileExportService {
  final shared = <(String, String)>[];
  bool fails = false;

  @override
  Future<Result<void>> shareFile(String path, String mimeType) async {
    shared.add((path, mimeType));
    return fails ? const Err(UnsupportedFailure()) : const Ok(null);
  }
}

class _Rig {
  final exporter = _Exporter();
  final files = _Files();
  final map = RecordingAppMap();
}

Future<_Rig> _open(
  WidgetTester tester, {
  RecapFilm? film,
  bool mapReady = true,
  bool realFrames = false,
  double textScale = 1,
  void Function(_Rig rig)? setUp,
  ImageProvider Function(RecapPhoto photo)? images,
}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(720, 1600);
  addTearDown(tester.view.reset);
  final rig = _Rig();
  setUp?.call(rig);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        recapRepositoryProvider.overrideWithValue(_Repo(film ?? _film)),
        videoExporterProvider.overrideWithValue(rig.exporter),
        fileExportServiceProvider.overrideWithValue(rig.files),
        if (images != null) filmImageProvider.overrideWithValue(images),
        if (!realFrames) videoFrameSourceProvider.overrideWithValue((_) => _Frames()),
        ...rig.map.overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const RecapScreen(trip: _trip),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (mapReady && rig.map.args != null) {
    rig.map.styleLoaded();
    await tester.pump();
  }
  return rig;
}

Finder _label(String label) => find.bySemanticsLabel(label);

/// Nút của màn, thấy được cả khi một tấm đang mở (tấm loại màn dưới khỏi cây ngữ nghĩa).
Finder _button(String label) => find.byWidgetPredicate((w) => w is AppIconButton && w.label == label);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

bool _selected(WidgetTester tester, String chip) => tester.widget<AppChip>(find.widgetWithText(AppChip, chip)).selected;

/// Bấm "Tạo video" rồi dừng khi tấm "Đang tạo video" vừa hiện.
Future<void> _make(WidgetTester tester) async {
  await _tap(tester, find.text('Xuất video'));
  await tester.tap(find.text('Tạo video'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Đủ để [_Frames] trả hết khung của phim 18 giây, 24 khung mỗi giây.
const _rendering = Duration(seconds: 5);

const _making = 'Đang tạo video';
const _made = 'Đã tạo video';
const _cancelled = 'Đã huỷ tạo video.';

void main() {
  testWidgets('TC-06 · Tuỳ chọn phim: dừng phim, đổi tốc độ, chỉ xem ngày 2', (tester) async {
    await _open(tester);
    expect(_label('Tạm dừng'), findsOneWidget);
    await _tap(tester, _label('Tuỳ chọn phim'));
    expect(_button('Phát'), findsOneWidget);
    expect(find.text('Tốc độ'), findsOneWidget);
    expect((_selected(tester, '0.5x'), _selected(tester, '1x'), _selected(tester, '1.5x')), (false, true, false));
    expect(_selected(tester, 'Cả chuyến'), isTrue);
    expect(tester.getSize(find.widgetWithText(AppChip, '0.5x')).height, greaterThanOrEqualTo(48));
    expect(tester.getSemantics(find.text('1x')), isSemantics(label: '1x', isButton: true, isSelected: true));

    await _tap(tester, find.text('1.5x'));
    expect(_selected(tester, '1.5x'), isTrue);

    await _tap(tester, find.widgetWithText(AppChip, 'Ngày 2'));
    expect(find.text('Tốc độ'), findsNothing);
    expect(find.text('0:00 / 0:09'), findsOneWidget);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(3);
    await tester.pump();
    expect(find.text('Nơi c'), findsOneWidget);
    expect(_button('Phát'), findsOneWidget);
  });

  testWidgets('TC-06, TC-T222-16 · đổi tốc độ giữ nguyên thời điểm; 1.5x chạy gấp rưỡi', (tester) async {
    await _open(tester);
    await tester.pump(const Duration(seconds: 2));
    await _tap(tester, _label('Tuỳ chọn phim'));
    await _tap(tester, find.text('1.5x'));
    Navigator.of(tester.element(find.text('Tốc độ'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('0:02 / 0:18'), findsOneWidget);

    await tester.tap(_label('Phát'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    // 2 + 2 × 1,5 = 5.
    expect(find.text('0:05 / 0:18'), findsOneWidget);
  });

  testWidgets('TC-07, TC-T223-12 · tấm Xuất video', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('Xuất video'));
    expect(_button('Phát'), findsOneWidget);
    expect(find.text('0:18 · Cả chuyến'), findsOneWidget);
    expect((_selected(tester, 'Dọc 9:16'), _selected(tester, 'Vuông 1:1')), (true, false));
    expect(
      find.text(
        'Video gồm bản đồ, ảnh, tên, địa chỉ các nơi, giờ đến, phương tiện và quãng đường, cùng tên và ảnh đại '
        'diện của bạn. Không gồm chi phí và người đi cùng.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('TC-08 · đang tạo, đã tạo, chia sẻ, xong', (tester) async {
    final rig = await _open(tester);
    await _tap(tester, find.text('Xuất video'));
    await _tap(tester, find.text('Vuông 1:1'));
    await tester.tap(find.text('Tạo video'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(_making), findsOneWidget);
    expect(find.text('Giữ ứng dụng mở trong lúc tạo, khoảng 0:18.'), findsOneWidget);
    expect(_label('Tiến độ tạo video'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d+%$')), findsOneWidget);

    await tester.pump(_rendering);
    await tester.pumpAndSettle();
    expect(rig.exporter.calls.first, 'start 720x720');
    expect(find.text(_made), findsOneWidget);
    expect(find.text('Đã lưu "Nhin-lai-Vung-Tau.mp4" vào Thư viện ảnh.'), findsOneWidget);

    await _tap(tester, find.text('Chia sẻ'));
    expect(rig.files.shared, [('/tam/Nhin-lai-Vung-Tau.mp4', 'video/mp4')]);
    expect(find.text('Đã mở bảng chia sẻ của điện thoại.'), findsOneWidget);
    expect(find.text(_made), findsOneWidget);

    await _tap(tester, find.text('Xong'));
    expect(find.text(_made), findsNothing);
    expect(rig.exporter.calls, isNot(contains('cancel')));
  });

  testWidgets('chia sẻ lỗi thì báo, tấm vẫn mở', (tester) async {
    final rig = await _open(tester, setUp: (r) => r.files.fails = true);
    await _make(tester);
    await tester.pump(_rendering);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Chia sẻ'));
    expect(rig.files.shared, hasLength(1));
    expect(find.text(lookupAppLocalizations(const Locale('vi')).stateErrorMessage), findsOneWidget);
    expect(find.text(_made), findsOneWidget);
  });

  testWidgets('TC-T223-11 · ảnh không tải xong: 0% trong lúc chờ, sau 15 giây vẫn dựng', (tester) async {
    final rig = await _makeWhilePhotosHang(tester);
    await tester.pump(const Duration(seconds: 13));
    expect(rig.exporter.calls, isEmpty);
    expect(find.text('0%'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(rig.exporter.calls, contains('start 720x1280'));
    await tester.pumpAndSettle();
  });

  testWidgets('TC-T223-11 · bấm Huỷ lúc đang tải ảnh: dừng ngay', (tester) async {
    final rig = await _makeWhilePhotosHang(tester);
    expect(rig.exporter.calls, isEmpty);
    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect(find.text(_cancelled), findsOneWidget);
    expect(rig.exporter.calls, ['cancel']);
    // Đồng hồ 15 giây phải tắt theo: `testWidgets` báo lỗi nếu còn timer treo.
  });

  testWidgets('TC-09 · Huỷ', (tester) async {
    final rig = await _open(tester);
    await _make(tester);
    await tester.tap(find.text('Huỷ'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text(_cancelled), findsOneWidget);
    expect(find.text(_making), findsNothing);
    expect(rig.exporter.calls, containsAllInOrder(['start 720x1280', 'cancel']));
    expect(rig.exporter.calls, isNot(contains('finish')));
    expect(_button('Phát'), findsOneWidget);
  });

  testWidgets('TC-09 · nút quay lại của hệ thống là Huỷ; vuốt xuống, chạm nền không đóng tấm', (tester) async {
    await _open(tester);
    await _make(tester);
    await tester.drag(find.text(_making), const Offset(0, 500));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tapAt(const Offset(180, 60));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(_making), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text(_cancelled), findsOneWidget);
    expect(find.text(_making), findsNothing);
    expect(find.byType(RecapScreen), findsOneWidget);
  });

  testWidgets('đang lưu: khoá Huỷ, nút quay lại không tính là huỷ; lưu hỏng thì báo lỗi', (tester) async {
    final rig = await _open(tester, setUp: (r) => r.exporter.finishing = Completer());
    await _make(tester);
    await tester.pump(const Duration(seconds: 4));
    expect(rig.exporter.calls.last, 'finish');
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Huỷ')).onPressed, isNull);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text(_making), findsOneWidget);
    rig.exporter.finishing!.complete(const Err(UnsupportedFailure()));
    await tester.pumpAndSettle();
    expect(find.text(_cancelled), findsNothing);
    expect(find.text(lookupAppLocalizations(const Locale('vi')).stateErrorMessage), findsOneWidget);
  });

  testWidgets('TC-10 · từ chối quyền: báo, tấm Xuất video còn, không dựng', (tester) async {
    final rig = await _open(
      tester,
      setUp: (r) => r.exporter
        ..saveAllowed = false
        ..grants = false,
    );
    await _tap(tester, find.text('Xuất video'));
    await _tap(tester, find.text('Tạo video'));
    expect(find.text('Cho phép lưu video'), findsOneWidget);
    expect(find.text('Travel Connect cần quyền này để lưu video vào Thư viện ảnh.'), findsOneWidget);
    expect(rig.exporter.calls, isEmpty);

    await _tap(tester, find.text('Tiếp tục'));
    expect(rig.exporter.calls, ['request']);
    expect(find.text('Chưa có quyền lưu video vào Thư viện ảnh.'), findsOneWidget);
    expect(find.text('Tạo video'), findsOneWidget);
  });

  testWidgets('TC-10 · bộ mã hoá lỗi: báo lỗi, phim vẫn phát được', (tester) async {
    await _open(tester, setUp: (r) => r.exporter.failsToStart = true);
    await _make(tester);
    await tester.pumpAndSettle();
    expect(find.text(lookupAppLocalizations(const Locale('vi')).stateErrorMessage), findsOneWidget);
    expect(find.text(_making), findsNothing);
    await tester.tap(_label('Phát'));
    await tester.pump();
    expect(_label('Tạm dừng'), findsOneWidget);
  });

  testWidgets('TC-20 · Để sau: không mở hộp quyền, không dựng', (tester) async {
    final rig = await _open(tester, setUp: (r) => r.exporter.saveAllowed = false);
    await _tap(tester, find.text('Xuất video'));
    await _tap(tester, find.text('Tạo video'));
    await _tap(tester, find.text('Để sau'));
    expect(rig.exporter.calls, isEmpty);
    expect(find.text('Tạo video'), findsOneWidget);
  });

  testWidgets('được cấp quyền thì dựng luôn', (tester) async {
    final rig = await _open(tester, setUp: (r) => r.exporter.saveAllowed = false);
    await _tap(tester, find.text('Xuất video'));
    await _tap(tester, find.text('Tạo video'));
    await tester.tap(find.text('Tiếp tục'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(rig.exporter.calls, ['request', 'start 720x1280', 'finish']);
    expect(find.text(_made), findsOneWidget);
  });

  testWidgets('TC-11 · phim rỗng: không có hai nút', (tester) async {
    await _open(tester, film: const RecapFilm(days: []));
    expect(_label('Tuỳ chọn phim'), findsNothing);
    expect(find.text('Xuất video'), findsNothing);
  });

  testWidgets('TC-15 · bản đồ chưa sẵn sàng: khoá Xuất video, vẫn mở được tuỳ chọn', (tester) async {
    await _open(tester, mapReady: false);
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Xuất video')).onPressed, isNull);
    await _tap(tester, _label('Tuỳ chọn phim'));
    expect(find.text('Tốc độ'), findsOneWidget);
  });

  testWidgets('TC-19 · dựng bằng bản đồ riêng: bản đồ của phim không bị dời', (tester) async {
    final film = RecapFilm(days: [RecapDay(dayNumber: 1, stops: [_stop('a', _p)], moves: const [])]);
    final rig = await _open(tester, film: film, realFrames: true);
    await tester.pump(const Duration(seconds: 2));
    final before = rig.map.controller.moves.length;
    // Bìa che kín nên không chụp; thẻ kết chụp thêm một lần bằng bản đồ tối.
    final capture = _WhiteMap();
    final darkCapture = _WhiteMap();
    await tester.runAsync(() async {
      await tester.tap(find.text('Xuất video'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Tạo video'));
      for (var i = 0; i < 400 && find.text(_made).evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump(const Duration(milliseconds: 20));
        if (rig.map.mounted.length == 3 && !capture.attached) {
          capture.attached = true;
          rig.map.mounted[1].onStyleLoaded(capture);
          rig.map.mounted[2].onStyleLoaded(darkCapture);
        }
      }
    });
    await tester.pumpAndSettle();
    expect(find.text(_made), findsOneWidget);
    expect((capture.count, darkCapture.count), (1, 1));
    expect(rig.map.controller.moves, hasLength(before));
  });

  testWidgets('màn 360dp, chữ 130% không tràn ở các tấm', (tester) async {
    await _open(tester, textScale: 1.3);
    await _tap(tester, _label('Tuỳ chọn phim'));
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.text('Tốc độ'))).pop();
    await tester.pumpAndSettle();
    await _make(tester);
    expect(tester.takeException(), isNull);
    await tester.pump(_rendering);
    await tester.pumpAndSettle();
    expect(find.text(_made), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

/// Bản đồ chụp nền: ảnh trắng đúng kích thước vùng bản đồ.
class _WhiteMap extends RecordingMapController {
  bool attached = false;
  int count = 0;

  @override
  Future<Result<MapSnapshot>> capture(MapCamera camera) async {
    count++;
    final size = VideoShape.portrait.mapSize;
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(const Color(0xFFFFFFFF), BlendMode.src);
    final image = await recorder.endRecording().toImage(size.width.round(), size.height.round());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final viewport = MapViewport(
      center: camera.center,
      zoom: camera.zoom,
      size: size,
      pitch: camera.pitch,
      bearing: camera.bearing,
    );
    return Ok(MapSnapshot(image: png!.buffer.asUint8List(), viewport: viewport));
  }
}
