// TASK-043 · TC-08 → TC-13, TC-16, TC-18, TC-19, TC-21: màn Nhìn lại chuyến đi (RD-15).
// TASK-222 · TC-T222-9, 10, 15, 18, 19: camera nghiêng, xe máy, nền theo giờ.
// TASK-224: bìa 3 giây ở đầu nên mọi mốc dời 3 giây; hết phim là thẻ kết.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/map_probe.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/features/trip_recap/domain/film_timeline.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';
import 'package:travel_connect/features/trip_recap/presentation/film_frame.dart';
import 'package:travel_connect/features/trip_recap/presentation/film_vehicle.dart';
import 'package:travel_connect/features/trip_recap/presentation/recap_screen.dart';
import 'package:travel_connect/features/trip_recap/state/recap_controller.dart';

import '../../support/recording_app_map.dart';

const _a = MapLatLng(10.33, 107.09);
const _b = MapLatLng(10.35, 107.10);

/// Bìa 0–3 · dừng 3–5,3 · đi 5,3–8,08 · dừng 8,08–10,38 · sang ngày 10,38–11,98 · dừng 11,98–14,28 · thẻ kết
/// 14,28–18,08 giây.
const _film = RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      destinationId: 'vt',
      stops: [
        RecapStop(
          activityId: 'a',
          order: 1,
          name: 'Bãi Sau',
          position: _a,
          address: 'Thuỳ Vân, Thắng Tam, Vũng Tàu, TP. Hồ Chí Minh, Việt Nam',
          startTime: '08:00',
          endTime: '10:00',
        ),
        RecapStop(activityId: 'b', order: 2, name: 'Bánh khọt', position: _b, startTime: '11:00', endTime: '12:00'),
      ],
      moves: [
        RecapMove(
          fromActivityId: 'a',
          toActivityId: 'b',
          path: [_a, MapLatLng(10.34, 107.11), _b],
          mode: StopTravel.walking,
          meters: 5000,
          minutes: 30,
        ),
      ],
    ),
    RecapDay(
      dayNumber: 2,
      destinationId: 'la',
      stops: [RecapStop(activityId: 'c', order: 1, name: 'Hải đăng', position: _a, startTime: '09:15')],
      moves: [],
    ),
  ],
);

/// Khối thẻ cao nhất: ba hàng nhãn, địa chỉ hai dòng. Không có tuyến; chặng lấy từ OpenStreetMap.
const _tallFilm = RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      destinationId: 'vt',
      stops: [
        RecapStop(activityId: 'a', order: 1, name: 'Bãi Sau', position: _a, startTime: '08:00', endTime: '10:00'),
        RecapStop(
          activityId: 'b',
          order: 2,
          name: 'Bánh khọt',
          position: _b,
          address: '14 Hoàng Hoa Thám, Phường 2, Vũng Tàu, TP. Hồ Chí Minh, Việt Nam',
          startTime: '11:00',
        ),
      ],
      moves: [
        RecapMove(
          fromActivityId: 'a',
          toActivityId: 'b',
          mode: StopTravel.taxi,
          meters: 5000,
          minutes: 30,
          sourceName: 'OpenStreetMap (Valhalla)',
        ),
      ],
    ),
    RecapDay(
      dayNumber: 2,
      stops: [RecapStop(activityId: 'c', order: 1, name: 'Hải đăng', position: _a, startTime: '09:15')],
      moves: [],
    ),
  ],
);

/// Nơi thứ hai lúc 18:30: phim cần cả hai kiểu bản đồ.
RecapFilm _leg(StopTravel? mode, {String first = '08:00', String second = '10:00'}) => RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      destinationId: 'vt',
      stops: [
        RecapStop(activityId: 'a', order: 1, name: 'Bãi Sau', position: _a, startTime: first),
        RecapStop(activityId: 'b', order: 2, name: 'Bánh khọt', position: _b, startTime: second),
      ],
      moves: [RecapMove(fromActivityId: 'a', toActivityId: 'b', path: const [_a, _b], mode: mode, meters: 5000)],
    ),
  ],
);

final _duskFilm = _leg(StopTravel.motorbike, first: '16:30', second: '18:30');

/// Công tắc giao diện tối của app thử.
final _dark = ValueNotifier(false);

const _trip = TripSummary(
  id: 'trip-1',
  title: 'Vũng Tàu cuối tuần',
  destinations: [TripDestinationRef(destinationId: 'vt', name: 'Vũng Tàu', order: 1)],
  membership: TripMembership(status: MembershipStatus.active),
);

class _Repo implements RecapRepository {
  _Repo(this.replies);

  final List<FutureOr<Result<RecapFilm>> Function()> replies;
  int loads = 0;

  @override
  Future<Result<RecapFilm>> load(String tripId) async {
    loads++;
    return replies.length > 1 ? replies.removeAt(0)() : replies.single();
  }

  @override
  Future<Result<RecapPhoto?>> placePhoto(String placeId) async => const Ok(null);
}

Future<Result<RecapFilm>> Function() _err(Failure failure) =>
    () async => Err(failure);

/// Mở RD-15 từ một màn gốc, để thấy màn đóng.
Future<void> _open(
  WidgetTester tester, {
  _Repo? repo,
  RecordingAppMap? map,
  bool mapReady = true,
  bool settle = true,
  bool reduceMotion = false,
  double textScale = 1,
  Size size = const Size(360, 720),
}) async {
  tester.view
    ..devicePixelRatio = 3
    ..physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final recording = map ?? RecordingAppMap();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        recapRepositoryProvider.overrideWithValue(repo ?? _Repo([() => const Ok(_film)])),
        ...recording.overrides,
      ],
      child: ValueListenableBuilder(
        valueListenable: _dark,
        builder: (_, dark, _) => MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: reduceMotion),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RecapScreen(trip: _trip))),
                child: const Text('Mở'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // Khung chờ có chuyển động chạy mãi nên không `pumpAndSettle` được.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
  if (mapReady && recording.args != null) {
    recording.styleLoaded();
    await tester.pump();
  }
}

Finder _button(String label) => find.bySemanticsLabel(label);

/// Camera đã đặt đúng là camera của [frame] cho khung đang hiện trên màn.
void _expectCamera(WidgetTester tester, MapCamera actual, FilmFrame frame) {
  final size = tester.getSize(find.byType(FilmLabels));
  final expected = filmCamera(frame, size);
  expect(actual.center.lat, closeTo(expected.center.lat, 1e-9));
  expect(actual.center.lng, closeTo(expected.center.lng, 1e-9));
  expect(actual.zoom, closeTo(expected.zoom, 1e-9));
  expect(actual.bearing, closeTo(expected.bearing, 1e-9));
  expect(actual.pitch, expected.pitch);
}

Future<void> _run(WidgetTester tester, double seconds) =>
    tester.pump(Duration(microseconds: (seconds * 1000000).round()));

void main() {
  testWidgets('TC-08 · đang tải, lỗi, mất mạng, rỗng', (tester) async {
    final first = Completer<Result<RecapFilm>>();
    final repo = _Repo([() => first.future, _err(const OfflineFailure()), () => const Ok(RecapFilm(days: []))]);
    await _open(tester, repo: repo, settle: false);
    expect(find.text('Nhìn lại chuyến đi'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);

    first.complete(const Err(ServerFailure()));
    await tester.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('vi'));
    expect(find.text(l.stateErrorMessage), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text(l.stateOfflineMessage), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(repo.loads, 3);
    expect(find.text('Chưa có gì để nhìn lại'), findsOneWidget);
    expect(
      find.text('Thêm vài địa điểm có vị trí vào lịch trình để La Cà cùng bạn đi lại chuyến này nhé.'),
      findsOneWidget,
    );
    expect(tester.widget<AppMascot>(find.byType(AppMascot)).mood, MascotMood.think);
    expect(find.byType(Slider), findsNothing);
    expect(_button('Phát'), findsNothing);
  });

  testWidgets('TC-09 · Mở lịch trình: về màn trước kèm lời nhắc', (tester) async {
    await _open(tester, repo: _Repo([() => const Ok(RecapFilm(days: []))]));
    await tester.tap(find.text('Mở lịch trình'));
    await tester.pumpAndSettle();
    expect(find.byType(RecapScreen), findsNothing);
    expect(find.text('Mở tab Lịch trình để thêm địa điểm có vị trí.'), findsOneWidget);
  });

  testWidgets('TC-10 · bản đồ sẵn sàng thì tự phát từ nơi đầu', (tester) async {
    final map = RecordingAppMap();
    await _open(tester, map: map, mapReady: false);
    expect(_button('Phát'), findsOneWidget);
    expect(find.byType(FilmLayer), findsNothing);

    map.styleLoaded();
    await tester.pump();

    expect(_button('Tạm dừng'), findsOneWidget);
    expect(find.text('0:00 / 0:18'), findsOneWidget);
    // Qua bìa rồi thêm chút cho thẻ trượt xong.
    await _run(tester, 3.5);
    expect(find.text('Ngày 1'), findsNWidgets(2));
    expect(find.text('Vũng Tàu'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('Đã đến'), findsOneWidget);
    expect(find.text('Bãi Sau'), findsOneWidget);
    expect(find.text('0:03 / 0:18'), findsOneWidget);
    // Thẻ ngày và đồng hồ ở sát mép trên khung, thẻ nơi ở mép dưới (khung RD-15).
    final frame = tester.getRect(find.byKey(const ValueKey('recording-map')));
    expect(tester.getTopLeft(find.text('08:00')).dy - frame.top, lessThan(40));
    expect(tester.getTopLeft(find.text('Vũng Tàu')).dy - frame.top, lessThan(40));
    expect(frame.bottom - tester.getBottomLeft(find.text('Bãi Sau')).dy, lessThan(90));
    expect(map.args!.interactive, isFalse);
    expect(map.args!.pins, isEmpty);
    expect(map.args!.routes, isEmpty);
    _expectCamera(tester, map.controller.moves.first, buildFilmTimeline(_film).frameAt(0));
    expect((map.controller.moves.first.zoom, map.controller.moves.first.pitch), (15.5, 60));
    expect(map.args!.quiet, isTrue);
    expect(find.byType(FilmLayer), findsOneWidget);
  });

  testWidgets('TC-11 · giảm chuyển động: đứng ở khung đầu, bấm Phát mới chạy', (tester) async {
    await _open(tester, reduceMotion: true);
    await _run(tester, 2);
    expect(_button('Phát'), findsOneWidget);
    expect(find.text('0:00 / 0:18'), findsOneWidget);

    await tester.tap(_button('Phát'));
    await tester.pump();
    await _run(tester, 2);
    expect(find.text('0:02 / 0:18'), findsOneWidget);
  });

  testWidgets('TC-12 · đang đi, sang ngày, hết phim, xem lại', (tester) async {
    final map = RecordingAppMap();
    await _open(tester, map: map);

    await _run(tester, 6.69);
    expect(find.text('Đang đến'), findsOneWidget);
    expect(find.text('Đi bộ · 5.0 km'), findsOneWidget);
    expect(find.text('Bánh khọt'), findsOneWidget);
    expect(find.text('10:15'), findsOneWidget);

    await _run(tester, 4.11);
    expect(find.text('Ngày 2'), findsOneWidget);
    expect(find.text('Đã đến'), findsNothing);

    await _run(tester, 2.2);
    expect(find.text('Hải đăng'), findsOneWidget);
    expect(find.text('09:15'), findsOneWidget);
    // Ngày 2 không khớp điểm đến nào của chuyến: dùng tên chuyến.
    expect(find.text('Vũng Tàu cuối tuần'), findsOneWidget);

    await _run(tester, 6);
    expect(_button('Xem lại'), findsOneWidget);
    expect(find.text('0:18 / 0:18'), findsOneWidget);
    expect(find.text('Hẹn gặp lại ở chuyến đi sau!'), findsOneWidget);

    await tester.tap(_button('Xem lại'));
    await tester.pump();
    expect(find.text('0:00 / 0:18'), findsOneWidget);
    expect(_button('Tạm dừng'), findsOneWidget);
  });

  testWidgets('TC-12 · Tạm dừng thì phim đứng yên', (tester) async {
    await _open(tester);
    await _run(tester, 1);
    await tester.tap(_button('Tạm dừng'));
    await tester.pump();
    await _run(tester, 3);
    expect(find.text('0:01 / 0:18'), findsOneWidget);
    expect(_button('Phát'), findsOneWidget);
  });

  testWidgets('TC-13 · kéo thanh thời gian: dừng phim, nhảy tới đúng khung', (tester) async {
    await _open(tester);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(9);
    await tester.pump();
    await _run(tester, 2);
    expect(_button('Phát'), findsOneWidget);
    expect(find.text('0:09 / 0:18'), findsOneWidget);
    expect(find.text('11:00'), findsOneWidget);
    expect(find.text('Bánh khọt'), findsOneWidget);
  });

  testWidgets('TC-16 · màn 360dp, chữ 130% không tràn', (tester) async {
    await _open(tester, textScale: 1.3, size: const Size(360, 640));
    for (final t in [0.0, 3.0, 6.7, 10.8, 14.2, 18.0]) {
      tester.widget<Slider>(find.byType(Slider)).onChanged!(t);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'tại $t giây');
    }
  });

  for (final size in const [Size(360, 640), Size(360, 720), Size(411, 820), Size(720, 360)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        'không gì che logo Vietmap: màn ${size.width.round()}×${size.height.round()}, chữ ${(scale * 100).round()}%',
        (tester) async {
          final map = RecordingAppMap();
          await _open(tester, map: map, textScale: scale, size: size, repo: _Repo([() => const Ok(_tallFilm)]));
          final frame = tester.getRect(find.byKey(const ValueKey('recording-map')));
          // SDK vẽ logo 89×21dp ở góc dưới trái, lề 12dp cộng `insets.bottom` (`vietmap_app_map.dart`).
          final logo = Rect.fromLTWH(frame.left + 12, frame.bottom - map.args!.insets.bottom - 12 - 21, 89, 21);
          expect(
            frame.contains(logo.topLeft) && frame.contains(logo.bottomRight),
            isTrue,
            reason: '$logo trong $frame',
          );
          for (final t in [3.0, 6.7, 10.8, 14.2]) {
            tester.widget<Slider>(find.byType(Slider)).onChanged!(t);
            await tester.pump();
            // Tuyến, ghim vẽ ở lớp trên bản đồ: vùng logo phải được cắt ra khỏi lớp đó.
          final clear = tester.widget<FilmLayer>(find.byType(FilmLayer)).keepClear!.shift(frame.topLeft);
          expect(clear.contains(logo.topLeft) && clear.contains(logo.bottomRight), isTrue, reason: '$clear, $logo');
          final boxes = find.descendant(of: find.byType(FilmLabels), matching: find.byType(DecoratedBox));
            for (final finder in [boxes, find.byType(AppMascot)]) {
              for (var i = 0; i < finder.evaluate().length; i++) {
                expect(tester.getRect(finder.at(i)).overlaps(logo), isFalse, reason: 'tại $t giây');
              }
            }
          }
        },
      );
    }
  }

  testWidgets('màn ngang: thẻ nơi không che đồng hồ, La Cà', (tester) async {
    for (final scale in [1.0, 1.3]) {
      await _open(
        tester,
        map: RecordingAppMap(),
        textScale: scale,
        size: const Size(800, 400),
        repo: _Repo([() => const Ok(_tallFilm)]),
      );
      tester.widget<Slider>(find.byType(Slider)).onChanged!(6.69);
      await tester.pump();
      final card = tester.getRect(find.byType(FittedBox).last);
      expect(card.overlaps(tester.getRect(find.text('10:15'))), isFalse, reason: 'chữ $scale');
      expect(card.overlaps(tester.getRect(find.byType(AppMascot))), isFalse, reason: 'chữ $scale');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('vùng logo được cắt khỏi lớp vẽ', (tester) async {
    await _open(tester);
    final paint = find.descendant(of: find.byType(FilmLayer), matching: find.byType(CustomPaint)).first;
    expect(paint, paints..clipRect()..clipRect(rect: tester.widget<FilmLayer>(find.byType(FilmLayer)).keepClear));
  });

  testWidgets('AC-6 · bản đồ nạp xong sau khi người dùng đã kéo: không tự phát', (tester) async {
    final map = RecordingAppMap();
    await _open(tester, map: map, mapReady: false);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(9);
    await tester.pump();
    map.styleLoaded();
    await tester.pump();
    await _run(tester, 1);
    expect(_button('Phát'), findsOneWidget);
    expect(find.text('0:09 / 0:18'), findsOneWidget);
    _expectCamera(tester, map.controller.moves.last, buildFilmTimeline(_film).frameAt(9));
  });

  testWidgets('AC-6 · bản đồ nạp xong sau khi người dùng đã tạm dừng: không tự phát', (tester) async {
    final map = RecordingAppMap();
    await _open(tester, map: map, mapReady: false);
    await tester.tap(_button('Phát'));
    await tester.pump();
    await tester.tap(_button('Tạm dừng'));
    await tester.pump();
    map.styleLoaded();
    await tester.pump();
    await _run(tester, 1);
    expect(_button('Phát'), findsOneWidget);
  });

  testWidgets('AC-4 · camera đi theo La Cà khi phát, khi kéo, khi hết phim', (tester) async {
    final map = RecordingAppMap();
    await _open(tester, map: map);
    final timeline = buildFilmTimeline(_film);
    Future<void> expectCamera(double t) async {
      await tester.pump();
      _expectCamera(tester, map.controller.moves.last, timeline.frameAt(t));
    }

    await tester.pump(const Duration(milliseconds: 5400));
    await tester.tap(_button('Tạm dừng'));
    await expectCamera(5.4);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(9.5);
    await expectCamera(9.5);
    await tester.tap(_button('Phát'));
    await tester.pump();
    await _run(tester, 9);
    await expectCamera(timeline.total);
  });

  group('AC-4, AC-5 · lớp phim', () {
    Finder paint() => find.descendant(of: find.byType(FilmLayer), matching: find.byType(CustomPaint)).first;

    testWidgets('chưa đi: tuyến mờ; đang đi: thêm viền và nét màu ngày; mỗi nơi trong khung một ghim', (tester) async {
      await _open(tester);
      final day = AppColors.mapDay.first;
      expect(
        paint(),
        paints
          ..path(color: day.withValues(alpha: 0.35), strokeWidth: 5)
          ..circle(radius: 9.5),
      );
      expect(paint(), isNot(paints..path(color: day, strokeWidth: 5)));

      tester.widget<Slider>(find.byType(Slider)).onChanged!(6.7);
      await tester.pump();
      expect(
        paint(),
        paints
          ..path(color: day.withValues(alpha: 0.35), strokeWidth: 5)
          ..path(strokeWidth: 9)
          ..path(color: day, strokeWidth: 5),
      );
    });

    testWidgets('đoạn không có tuyến: không có nét nào, vẫn có ghim', (tester) async {
      await _open(tester, repo: _Repo([() => const Ok(_tallFilm)]));
      for (final t in [3.0, 5.4, 7.0]) {
        tester.widget<Slider>(find.byType(Slider)).onChanged!(t);
        await tester.pump();
        expect(paint(), isNot(paints..path(strokeWidth: 5)), reason: 'tại $t giây');
        expect(paint(), paints..circle(radius: 9.5), reason: 'tại $t giây');
      }
    });
  });

  testWidgets('TC-T222-10 · app ở giao diện tối, phim lúc 09:00: bản đồ của phim vẫn kiểu sáng', (tester) async {
    _dark.value = true;
    addTearDown(() => _dark.value = false);
    final map = RecordingAppMap();
    await _open(tester, map: map);
    expect(map.mounted.single.dark, isFalse);
    expect(tester.widget<FilmLayer>(find.byType(FilmLayer)).frame.darkness, 0);

    // Đổi giao diện giữa chừng: không dựng lại bản đồ, lớp phim còn nguyên.
    _dark.value = false;
    await tester.pump(const Duration(seconds: 1));
    _dark.value = true;
    await tester.pump(const Duration(seconds: 1));
    expect(map.mounts, 1);
    expect(find.byType(FilmLayer), findsOneWidget);
  });

  testWidgets('TC-T222-9 · phim có nơi 18:30: gắn thêm bản đồ kiểu tối, camera đi cả hai', (tester) async {
    final map = RecordingAppMap();
    await _open(tester, map: map, repo: _Repo([() => Ok(_duskFilm)]));
    await tester.tap(_button('Tạm dừng'));
    await tester.pump();
    await tester.pump();
    expect([for (final a in map.mounted) a.dark], [false, true]);
    expect(map.mounted.last.quiet, isTrue);
    expect(map.probedKeys, hasLength(1), reason: 'bản đồ thứ hai không dò khoá lại');

    // Cuối nơi cuối, trước thẻ kết.
    final end = buildFilmTimeline(_duskFilm).total - 3.9;
    tester.widget<Slider>(find.byType(Slider)).onChanged!(end);
    await tester.pump();
    // Bản đồ tối chưa sẵn sàng: phủ lớp tối trên bản đồ sáng.
    expect(tester.widget<FilmLayer>(find.byType(FilmLayer)).dim, 1);
    expect(find.byIcon(AppIcons.moonFill), findsOneWidget);
    expect(find.byIcon(AppIcons.sunFill), findsNothing);

    final dark = RecordingMapController();
    map.mounted.last.onStyleLoaded(dark);
    await tester.pump();
    expect(tester.widget<FilmLayer>(find.byType(FilmLayer)).dim, 0);
    expect(dark.moves.last, map.controller.moves.last);
    final opacity = find.ancestor(of: find.byKey(const ValueKey('recap-dark-map')), matching: find.byType(Opacity));
    expect(tester.widget<Opacity>(opacity.first).opacity, 1);

    tester.widget<Slider>(find.byType(Slider)).onChanged!(3);
    await tester.pump();
    expect(tester.widget<Opacity>(opacity.first).opacity, lessThan(0.01));
    expect(find.byIcon(AppIcons.sunFill), findsOneWidget);
    expect(dark.moves.last, map.controller.moves.last);
  });

  testWidgets('TC-T222-9 · phim chỉ có giờ ban ngày: một bản đồ', (tester) async {
    final map = RecordingAppMap();
    await _open(tester, map: map);
    await tester.pump(const Duration(seconds: 1));
    expect(map.mounted, hasLength(1));
  });

  group('TC-T222-15 · dưới La Cà', () {
    Finder inFilm(IconData icon) => find.descendant(of: find.byType(FilmLayer), matching: find.byIcon(icon));

    Future<void> openMoving(WidgetTester tester, StopTravel? mode) async {
      await _open(tester, repo: _Repo([() => Ok(_leg(mode))]));
      tester.widget<Slider>(find.byType(Slider)).onChanged!(6.7);
      await tester.pump();
    }

    testWidgets('chặng xe máy: ngồi xe máy', (tester) async {
      await openMoving(tester, StopTravel.motorbike);
      expect(find.byType(FilmVehicle), findsOneWidget);
      expect(find.descendant(of: find.byType(FilmLayer), matching: find.byType(Icon)), findsNothing);
    });

    testWidgets('chặng đi bộ: biểu tượng đi bộ', (tester) async {
      await openMoving(tester, StopTravel.walking);
      expect(find.byType(FilmVehicle), findsNothing);
      expect(inFilm(AppIcons.travelWalking), findsOneWidget);
    });

    testWidgets('thiếu phương tiện: biểu tượng đường đi', (tester) async {
      await openMoving(tester, null);
      expect(find.byType(FilmVehicle), findsNothing);
      expect(inFilm(AppIcons.path), findsOneWidget);
    });
  });

  group('TC-T222-19 · La Cà nhún', () {
    /// Vị trí xe máy ở vài khung lúc đang chạy.
    Future<Set<double>> heights(WidgetTester tester) async {
      final result = <double>{};
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 70));
        result.add(tester.getTopLeft(find.byType(FilmVehicle)).dy);
      }
      return result;
    }

    testWidgets('bình thường thì nhún', (tester) async {
      await _open(tester, repo: _Repo([() => Ok(_leg(StopTravel.motorbike))]));
      await _run(tester, 3);
      expect((await heights(tester)).length, greaterThan(1));
    });

    testWidgets('giảm chuyển động: không tự phát, phát thì không nhún', (tester) async {
      await _open(tester, reduceMotion: true, repo: _Repo([() => Ok(_leg(StopTravel.motorbike))]));
      expect(_button('Phát'), findsOneWidget);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(3);
      await tester.pump();
      await tester.tap(_button('Phát'));
      await tester.pump();
      expect(await heights(tester), hasLength(1));
    });
  });

  testWidgets('TC-T222-18 · màn 360dp, chữ 130%, phim lúc chạng vạng không tràn', (tester) async {
    await _open(tester, textScale: 1.3, size: const Size(360, 640), repo: _Repo([() => Ok(_duskFilm)]));
    final total = buildFilmTimeline(_duskFilm).total;
    for (var i = 0; i <= 6; i++) {
      tester.widget<Slider>(find.byType(Slider)).onChanged!(total * i / 6);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'mốc $i');
    }
  });

  testWidgets('ADR-E05 S8 · có chặng lấy từ OpenStreetMap thì ghi công, không thì thôi', (tester) async {
    await _open(tester);
    expect(find.text('© OpenStreetMap contributors'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await _open(tester, repo: _Repo([() => const Ok(_tallFilm)]));
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
  });

  testWidgets('TC-18 · khoá bản đồ bị từ chối: không có lớp phim, không tự phát, thẻ vẫn chạy', (tester) async {
    await _open(tester, map: RecordingAppMap(prober: (_) async => MapKeyStatus.keyRejected));
    expect(find.text('Không tải được bản đồ.'), findsOneWidget);
    expect(find.byType(FilmLayer), findsNothing);
    expect(find.byType(AppMascot), findsNothing);
    expect(_button('Phát'), findsOneWidget);

    await tester.tap(_button('Phát'));
    await tester.pump();
    await _run(tester, 5.4);
    expect(find.text('Bánh khọt'), findsOneWidget);
  });

  testWidgets('TC-19 · không còn chuyến: đóng màn kèm lời báo', (tester) async {
    await _open(tester, repo: _Repo([_err(const ApiFailure(code: 'TRIP_NOT_FOUND'))]));
    expect(find.byType(RecapScreen), findsNothing);
    expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
  });

  testWidgets('TC-19 · chưa có lịch trình: trạng thái rỗng', (tester) async {
    await _open(tester, repo: _Repo([_err(const ApiFailure(code: 'ITINERARY_NOT_FOUND'))]));
    expect(find.text('Chưa có gì để nhìn lại'), findsOneWidget);
  });

  testWidgets('TC-21 · nơi không có địa chỉ ghi rõ', (tester) async {
    await _open(tester);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(7);
    await tester.pump();
    expect(find.text('Địa chỉ: chưa xác định'), findsOneWidget);
  });

  testWidgets('TC-21 · app về nền thì dừng phim', (tester) async {
    await _open(tester);
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(_button('Phát'), findsOneWidget);
  });
}
