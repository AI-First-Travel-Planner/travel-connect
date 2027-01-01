// TASK-223 · TC-T223-5 → 10, 13: polaroid, ghim ảnh, thẻ nơi dạng vé trên màn và trong khung video.

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/features/trip_recap/domain/film_timeline.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';
import 'package:travel_connect/features/trip_recap/domain/video_export.dart';
import 'package:travel_connect/features/trip_recap/presentation/film_frame.dart';
import 'package:travel_connect/features/trip_recap/presentation/frame_renderer.dart';
import 'package:travel_connect/features/trip_recap/presentation/recap_screen.dart';
import 'package:travel_connect/features/trip_recap/state/film_photos.dart';
import 'package:travel_connect/features/trip_recap/state/recap_controller.dart';

import '../../support/recording_app_map.dart';

const _p = MapLatLng(10.33, 107.09);
const _q = MapLatLng(10.35, 107.10);

const _credit = 'Ảnh: Balou46 · CC BY-SA 3.0';
const _address = 'Đường Thùy Vân, Vũng Tàu';
const _unknownAddress = 'Địa chỉ: chưa xác định';

RecapPhoto _photo(String name, {String author = 'Balou46', bool external = false}) => RecapPhoto(
  url: Uri.parse('https://media.test/$name.jpg?sig=bi-mat'),
  width: 320,
  height: 320,
  author: external ? 'Google Maps' : author,
  license: external ? null : 'CC BY-SA 3.0',
  isExternal: external,
);

RecapStop _withPhoto({String name = 'Bãi Sau', String? address = _address, bool external = false}) => RecapStop(
  activityId: 'a',
  order: 1,
  name: name,
  position: _p,
  address: address,
  startTime: '08:00',
  endTime: '10:00',
  placeId: 'p1',
  origin: RecapPlaceOrigin.catalog,
  coverPhoto: _photo('a-nho', external: external),
);

const _bare = RecapStop(
  activityId: 'b',
  order: 2,
  name: 'Bánh khọt',
  position: _q,
  startTime: '11:00',
  endTime: '12:00',
  placeId: 'p2',
  origin: RecapPlaceOrigin.catalog,
);

/// Bìa 0–3 · đứng 3–5,3 · đi 5,3–7,5 · đứng 7,5–9,8 · thẻ kết 9,8–13,6 giây.
RecapFilm _film(RecapStop first, RecapStop second, {StopTravel? mode = StopTravel.motorbike, int? meters = 3900}) =>
    RecapFilm(
      days: [
        RecapDay(
          dayNumber: 1,
          destinationId: 'vt',
          stops: [first, second],
          moves: [
            RecapMove(fromActivityId: first.activityId, toActivityId: second.activityId, mode: mode, meters: meters),
          ],
        ),
      ],
    );

const _atFirst = 4.15;
const _moving = 6.4;
const _atSecond = 8.65;

const _trip = TripSummary(
  id: 'trip-1',
  title: 'Vũng Tàu cuối tuần',
  destinations: [TripDestinationRef(destinationId: 'vt', name: 'Vũng Tàu', order: 1)],
  membership: TripMembership(status: MembershipStatus.active),
);

class _Repo implements RecapRepository {
  _Repo(this.film, this.large);

  final RecapFilm film;
  final RecapPhoto? large;

  @override
  Future<Result<RecapFilm>> load(String tripId) async => Ok(film);

  @override
  Future<Result<RecapPhoto?>> placePhoto(String placeId) async => Ok(placeId == 'p1' ? large : null);
}

/// Ảnh giả: [info] quyết tải được, lỗi hay treo.
class _Picture extends ImageProvider<_Picture> {
  _Picture(this.info);

  final Future<ImageInfo> Function() info;

  @override
  Future<_Picture> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Picture key, ImageDecoderCallback decode) => OneFrameImageStreamCompleter(info());
}

Future<ui.Image> _solid(Color color) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(color, BlendMode.src);
  return recorder.endRecording().toImage(32, 32);
}

Future<ui.Image> _image(WidgetTester tester) async => (await tester.runAsync(() => _solid(AppColors.ai)))!;

ImageProvider Function(RecapPhoto) _ready(ui.Image image) =>
    (_) => _Picture(() => SynchronousFuture(ImageInfo(image: image.clone())));

Future<RecordingAppMap> _open(
  WidgetTester tester, {
  required RecapFilm film,
  required ImageProvider Function(RecapPhoto) images,
  RecapPhoto? large,
  Size size = const Size(360, 720),
  double textScale = 1,
  bool reduceMotion = false,
  bool mapReady = true,
}) async {
  tester.view
    ..devicePixelRatio = 3
    ..physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final map = RecordingAppMap();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        recapRepositoryProvider.overrideWithValue(_Repo(film, large)),
        filmImageProvider.overrideWithValue(images),
        ...map.overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: reduceMotion),
          child: child!,
        ),
        home: const RecapScreen(trip: _trip),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (mapReady) {
    map.styleLoaded();
    await tester.pump();
  }
  return map;
}

Future<void> _seek(WidgetTester tester, double seconds) async {
  tester.widget<Slider>(find.byType(Slider)).onChanged!(seconds);
  await tester.pump();
  await tester.pump();
}

/// Bản đồ sáng của phim. Tới nơi cuối thì có thêm bản đồ tối cho thẻ kết (TASK-224).
final _lightMap = find.descendant(
  of: find.byKey(const ValueKey('recap-map')),
  matching: find.byKey(const ValueKey('recording-map')),
);

Finder _inPolaroid(String text) => find.descendant(of: find.byType(FilmPolaroid), matching: find.text(text));

Finder _inCard(Finder matching) => find.descendant(of: find.byType(FilmPlaceCard), matching: matching);

Finder _filmPaint() => find.descendant(of: find.byType(FilmLayer), matching: find.byType(CustomPaint)).first;

final _dim = AppColorPalette.dark.background.withValues(alpha: 0.46);

/// Khung video dựng thẳng trong cây test, ảnh đã tải sẵn như sau lượt tải trước.
Future<void> _pumpVideo(WidgetTester tester, VideoShape shape, RecapFilm film, {double at = _atSecond}) async {
  final image = await _image(tester);
  final urls = {
    for (final day in film.days)
      for (final stop in day.stops) ?stop.coverPhoto?.url,
  };
  final timeline = buildFilmTimeline(film);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 700);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Center(
        child: SizedBox.fromSize(
          size: shape.size,
          child: videoFrameScope(
            theme: AppTheme.light(),
            size: shape.size,
            child: VideoFrameView(
              timeline: timeline,
              frame: timeline.frameAt(at),
              city: 'Vũng Tàu',
              pictures: FilmPictures(
                photos: FilmPhotos(videoReady: urls),
                images: {for (final url in urls) url: image},
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('TC-T223-6 · đứng ở nơi có ảnh: polaroid, "Ngày 1", nền tối; không ảnh thì không', (tester) async {
    await _open(tester, film: _film(_withPhoto(), _bare), images: _ready(await _image(tester)));
    final mascot = find.byKey(const ValueKey('recap-mascot'));
    final centered = tester.getTopLeft(mascot).dx;
    expect(find.byType(FilmPolaroid), findsNothing, reason: 'vừa tới nơi thì ảnh chưa hiện');

    await _seek(tester, _atFirst);
    expect(find.byType(FilmPolaroid), findsOneWidget);
    expect(find.byType(FilmPin), findsOneWidget);
    expect(_inPolaroid('Ngày 1'), findsOneWidget);
    expect(_inPolaroid(_credit), findsOneWidget);
    expect(_filmPaint(), paints..rect()..rect(color: _dim));
    expect(tester.getTopLeft(mascot).dx - centered, closeTo(30, 0.1), reason: 'La Cà né sang cho ghim ảnh');
    expect(_inCard(find.byType(RawImage)), findsOneWidget);

    await _seek(tester, _atSecond);
    expect(find.byType(FilmPolaroid), findsNothing);
    expect(find.byType(FilmPin), findsNothing);
    expect(_filmPaint(), isNot(paints..rect()..rect()));
    expect(_inCard(find.byIcon(AppIcons.mapPin)), findsOneWidget);
    expect(_inCard(find.byType(RawImage)), findsNothing);
  });

  testWidgets('bản đồ chưa lên thì không có polaroid, không che câu báo của bản đồ', (tester) async {
    await _open(tester, film: _film(_withPhoto(), _bare), images: _ready(await _image(tester)), mapReady: false);
    await _seek(tester, _atFirst);
    expect(find.byType(FilmPolaroid), findsNothing);
    expect(find.text('Bãi Sau'), findsOneWidget);
  });

  testWidgets('TC-T223-5 · ảnh ngoài hiện trên màn, ghi công "Ảnh: Google Maps"', (tester) async {
    await _open(tester, film: _film(_withPhoto(external: true), _bare), images: _ready(await _image(tester)));
    await _seek(tester, _atFirst);
    expect(_inPolaroid('Ảnh: Google Maps'), findsOneWidget);
  });

  testWidgets('§4 · ảnh lớn đang tải thì polaroid dùng ảnh nhỏ, tải xong thì thay', (tester) async {
    final image = await _image(tester);
    final large = Completer<ImageInfo>();
    await _open(
      tester,
      film: _film(_withPhoto(), _bare),
      large: _photo('a-lon', author: 'Ảnh lớn'),
      images: (photo) => _Picture(
        () => photo.url.path.contains('a-lon') ? large.future : SynchronousFuture(ImageInfo(image: image.clone())),
      ),
    );
    await _seek(tester, _atFirst);
    expect(_inPolaroid(_credit), findsOneWidget);

    large.complete(ImageInfo(image: image.clone()));
    await tester.pump();
    await tester.pump();
    expect(_inPolaroid('Ảnh: Ảnh lớn · CC BY-SA 3.0'), findsOneWidget);
    // Thẻ vẫn dùng ảnh nhỏ.
    expect(_inCard(find.byType(RawImage)), findsOneWidget);
  });

  testWidgets('TC-T223-7 · ảnh tải lỗi: như nơi không có ảnh, nhật ký không có URL', (tester) async {
    final printed = <String>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add('$message');
    try {
      await _open(
        tester,
        film: _film(_withPhoto(), _bare),
        large: _photo('a-lon'),
        images: (photo) =>
            _Picture(() => Future.error(NetworkImageLoadException(statusCode: 403, uri: photo.url))),
      );
      await _seek(tester, _atFirst);
      expect(find.byType(FilmPolaroid), findsNothing);
      expect(find.byType(FilmPin), findsNothing);
      expect(_filmPaint(), isNot(paints..rect()..rect()));
      expect(_inCard(find.byIcon(AppIcons.mapPin)), findsOneWidget);
      expect(find.text('Bãi Sau'), findsOneWidget);
    } finally {
      debugPrint = print;
    }
    expect(tester.takeException(), isNull);
    expect(printed.where((line) => line.contains('media.test')), isEmpty);
  });

  testWidgets('TC-T223-8 · đi xe máy 3.900 m, nơi đến có địa chỉ', (tester) async {
    await _open(tester, film: _film(_bare, _withPhoto()), images: _ready(await _image(tester)));
    await _seek(tester, _moving);
    expect(_inCard(find.text('Xe máy · 3.9 km')), findsOneWidget);
    expect(_inCard(find.text(_address)), findsOneWidget);
    expect(_inCard(find.text('Đang đến')), findsOneWidget);
    expect(find.byType(FilmPolaroid), findsNothing, reason: 'đang đi thì không có polaroid');
  });

  testWidgets('TC-T223-8 · thiếu phương tiện, quãng đường, địa chỉ', (tester) async {
    await _open(
      tester,
      film: _film(_withPhoto(), _bare, mode: null, meters: null),
      images: _ready(await _image(tester)),
    );
    await _seek(tester, _moving);
    expect(_inCard(find.text('Di chuyển')), findsOneWidget);
    expect(_inCard(find.text(_unknownAddress)), findsOneWidget);
    expect(_inCard(find.text('Đang đến')), findsOneWidget);
  });

  testWidgets('FR-T223-3 · đã đến vẫn ghi phương tiện của chặng vừa đi; nơi đầu ngày thì không', (tester) async {
    await _open(tester, film: _film(_withPhoto(), _bare), images: _ready(await _image(tester)));
    expect(_inCard(find.textContaining('km')), findsNothing);
    await _seek(tester, _atSecond);
    expect(_inCard(find.text('Xe máy · 3.9 km')), findsOneWidget);
    expect(_inCard(find.text('Đã đến')), findsOneWidget);
  });

  for (final reduce in [false, true]) {
    testWidgets('FR-T223-3 · sang nơi mới thẻ trượt vào${reduce ? '; giảm chuyển động thì không' : ''}', (tester) async {
      await _open(
        tester,
        film: _film(_withPhoto(), _bare),
        images: _ready(await _image(tester)),
        reduceMotion: reduce,
      );
      await _seek(tester, 5.4);
      final entering = tester.getTopLeft(find.text('Bánh khọt')).dx;
      await _seek(tester, _moving);
      final rest = tester.getTopLeft(find.text('Bánh khọt')).dx;
      expect(entering - rest, reduce ? closeTo(0, 0.1) : greaterThan(20));
    });
  }

  testWidgets('NFR-11 · tên và địa chỉ đọc một lần; polaroid, ghim là hình trang trí', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester, film: _film(_withPhoto(), _bare), images: _ready(await _image(tester)));
    await _seek(tester, _atFirst);
    expect(tester.getSemantics(find.text('Bãi Sau')), isSemantics(label: 'Bãi Sau\n$_address', isLiveRegion: true));
    expect(find.bySemanticsLabel(RegExp('Ảnh:')), findsNothing);
    handle.dispose();
  });

  final long = _withPhoto(
    name: 'Khu du lịch sinh thái và bảo tàng văn hoá biển đảo Bãi Sau',
    address: '14 Hoàng Hoa Thám, Phường 2, Thành phố Vũng Tàu, Tỉnh Bà Rịa - Vũng Tàu, Việt Nam',
  );

  for (final size in const [Size(360, 640), Size(360, 720), Size(411, 820), Size(720, 360)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        'TC-T223-13 · ${size.width.round()}×${size.height.round()}, chữ ${(scale * 100).round()}%: '
        'không tràn, polaroid không che logo, đồng hồ, thẻ',
        (tester) async {
          final map = await _open(
            tester,
            film: _film(long, _bare),
            images: _ready(await _image(tester)),
            size: size,
            textScale: scale,
          );
          for (final t in [0.0, _atFirst, _moving, _atSecond]) {
            await _seek(tester, t);
            expect(tester.takeException(), isNull, reason: 'tại $t giây');
          }
          await _seek(tester, _atFirst);
          final frame = tester.getRect(_lightMap);
          final logo = Rect.fromLTWH(frame.left + 12, frame.bottom - map.args!.insets.bottom - 12 - 21, 89, 21);
          expect(find.byType(FilmPolaroid), findsOneWidget);
          final polaroid = tester.getRect(find.byType(FilmPolaroid));
          expect(polaroid.overlaps(logo), isFalse, reason: '$polaroid, logo $logo');
          expect(polaroid.overlaps(tester.getRect(find.text('08:00'))), isFalse);
          expect(polaroid.overlaps(tester.getRect(find.byType(FilmPlaceCard))), isFalse);
          expect(frame.contains(polaroid.topLeft) && frame.contains(polaroid.bottomRight), isTrue);
          expect(tester.widget<Text>(find.text(long.name)).maxLines, 2);
          expect(tester.widget<Text>(find.text(long.address!)).maxLines, 2);
        },
      );
    }
  }

  for (final shape in VideoShape.values) {
    testWidgets('TC-T223-9 · khung video $shape: polaroid, địa chỉ, km, ghi công ảnh và bản đồ', (tester) async {
      await _pumpVideo(tester, shape, _film(_bare, _withPhoto()));
      expect(tester.takeException(), isNull);
      expect(find.byType(FilmPolaroid), findsOneWidget);
      expect(_inPolaroid(_credit), findsOneWidget);
      expect(find.text(_address), findsOneWidget);
      expect(find.text('Xe máy · 3.9 km'), findsOneWidget);
      expect(find.text('© Vietmap · © OpenStreetMap contributors'), findsOneWidget);
      expect(find.textContaining(RegExp(r'\d đ')), findsNothing);
      expect(find.byType(Slider), findsNothing);
      expect(find.byType(IconButton), findsNothing);

      final polaroid = tester.getRect(find.byType(FilmPolaroid));
      // Đồng hồ: nơi đang đứng đặt giờ 08:00.
      expect(polaroid.overlaps(tester.getRect(find.text('08:00'))), isFalse);
      expect(polaroid.bottom, lessThanOrEqualTo(tester.getRect(find.byType(FilmPlaceCard)).top));
      // Khung vuông thu polaroid còn 60% (196dp × 0,6).
      expect(polaroid.width, shape == VideoShape.square ? lessThanOrEqualTo(117.7) : greaterThan(117.7));
    });
  }

  testWidgets('TC-T223-9 · khung vuông, tên và địa chỉ dài: không tràn', (tester) async {
    await _pumpVideo(tester, VideoShape.square, _film(_bare, long));
    expect(tester.takeException(), isNull);
    expect(find.byType(FilmPolaroid), findsOneWidget);
  });

  testWidgets('TC-T223-10 · nơi chỉ có ảnh ngoài: video không có polaroid, không có "Google Maps"', (tester) async {
    await _pumpVideo(tester, VideoShape.portrait, _film(_bare, _withPhoto(external: true)));
    expect(find.byType(FilmPolaroid), findsNothing);
    expect(find.byType(FilmPin), findsNothing);
    expect(find.textContaining('Google Maps'), findsNothing);
    expect(_inCard(find.byIcon(AppIcons.mapPin)), findsOneWidget);
    expect(find.text(_address), findsOneWidget);
  });
}
