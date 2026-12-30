// TASK-043 · TC-08 → TC-13, TC-16, TC-18, TC-19, TC-21: màn Nhìn lại chuyến đi (RD-15).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/map_probe.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';
import 'package:travel_connect/features/trip_recap/presentation/film_frame.dart';
import 'package:travel_connect/features/trip_recap/presentation/recap_screen.dart';
import 'package:travel_connect/features/trip_recap/state/recap_controller.dart';

import '../../support/recording_app_map.dart';

const _a = MapLatLng(10.33, 107.09);
const _b = MapLatLng(10.35, 107.10);

/// Dừng 0–1,4 · đi 1,4–3,4 · dừng 3,4–4,8 · sang ngày 4,8–6,0 · dừng 6,0–7,4 giây.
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
}

Future<Result<RecapFilm>> Function() _err(Failure failure) => () async => Err(failure);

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
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: reduceMotion),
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

Future<void> _run(WidgetTester tester, double seconds) =>
    tester.pump(Duration(microseconds: (seconds * 1000000).round()));

void main() {
  testWidgets('TC-08 · đang tải, lỗi, mất mạng, rỗng', (tester) async {
    final first = Completer<Result<RecapFilm>>();
    final repo = _Repo([
      () => first.future,
      _err(const OfflineFailure()),
      () => const Ok(RecapFilm(days: [])),
    ]);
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
    expect(find.text('Ngày 1'), findsNWidgets(2));
    expect(find.text('Vũng Tàu'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('Đã đến'), findsOneWidget);
    expect(find.text('Bãi Sau'), findsOneWidget);
    expect(find.text('0:00 / 0:07'), findsOneWidget);
    // Thẻ ngày và đồng hồ ở sát mép trên khung, thẻ nơi ở mép dưới (khung RD-15).
    final frame = tester.getRect(find.byKey(const ValueKey('recording-map')));
    expect(tester.getTopLeft(find.text('08:00')).dy - frame.top, lessThan(40));
    expect(tester.getTopLeft(find.text('Vũng Tàu')).dy - frame.top, lessThan(40));
    expect(frame.bottom - tester.getBottomLeft(find.text('Bãi Sau')).dy, lessThan(90));
    expect(map.args!.interactive, isFalse);
    expect(map.args!.pins, isEmpty);
    expect(map.args!.routes, isEmpty);
    expect(map.controller.moves.first, (_a, 15.0));
    expect(find.byType(FilmLayer), findsOneWidget);
  });

  testWidgets('TC-11 · giảm chuyển động: đứng ở khung đầu, bấm Phát mới chạy', (tester) async {
    await _open(tester, reduceMotion: true);
    await _run(tester, 2);
    expect(_button('Phát'), findsOneWidget);
    expect(find.text('0:00 / 0:07'), findsOneWidget);

    await tester.tap(_button('Phát'));
    await tester.pump();
    await _run(tester, 2);
    expect(find.text('0:02 / 0:07'), findsOneWidget);
  });

  testWidgets('TC-12 · đang đi, sang ngày, hết phim, xem lại', (tester) async {
    final map = RecordingAppMap();
    await _open(tester, map: map);

    await _run(tester, 2.4);
    expect(find.text('Đang đến'), findsOneWidget);
    expect(find.text('Đi bộ · 5.0 km'), findsOneWidget);
    expect(find.text('Bánh khọt'), findsOneWidget);
    expect(find.text('10:15'), findsOneWidget);

    await _run(tester, 2.8);
    expect(find.text('Ngày 2'), findsOneWidget);
    expect(find.text('Đã đến'), findsNothing);

    await _run(tester, 3);
    expect(_button('Xem lại'), findsOneWidget);
    expect(find.text('0:07 / 0:07'), findsOneWidget);
    expect(find.text('Hải đăng'), findsOneWidget);
    expect(find.text('09:15'), findsOneWidget);
    // Ngày 2 không khớp điểm đến nào của chuyến: dùng tên chuyến.
    expect(find.text('Vũng Tàu cuối tuần'), findsOneWidget);

    await tester.tap(_button('Xem lại'));
    await tester.pump();
    expect(find.text('0:00 / 0:07'), findsOneWidget);
    expect(_button('Tạm dừng'), findsOneWidget);
  });

  testWidgets('TC-12 · Tạm dừng thì phim đứng yên', (tester) async {
    await _open(tester);
    await _run(tester, 1);
    await tester.tap(_button('Tạm dừng'));
    await tester.pump();
    await _run(tester, 3);
    expect(find.text('0:01 / 0:07'), findsOneWidget);
    expect(_button('Phát'), findsOneWidget);
  });

  testWidgets('TC-13 · kéo thanh thời gian: dừng phim, nhảy tới đúng khung', (tester) async {
    await _open(tester);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(4);
    await tester.pump();
    await _run(tester, 2);
    expect(_button('Phát'), findsOneWidget);
    expect(find.text('0:04 / 0:07'), findsOneWidget);
    expect(find.text('11:00'), findsOneWidget);
    expect(find.text('Bánh khọt'), findsOneWidget);
  });

  testWidgets('TC-16 · màn 360dp, chữ 130% không tràn', (tester) async {
    await _open(tester, textScale: 1.3, size: const Size(360, 640));
    for (final t in [0.0, 2.4, 5.2, 7.4]) {
      tester.widget<Slider>(find.byType(Slider)).onChanged!(t);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'tại $t giây');
    }
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('thẻ và nhãn không che chỗ của logo bản đồ, chữ ${(scale * 100).round()}%', (tester) async {
      final map = RecordingAppMap();
      await _open(tester, map: map, textScale: scale);
      final frame = tester.getRect(find.byKey(const ValueKey('recording-map')));
      final free = frame.bottom - map.args!.insets.bottom;
      // Đang đi có đủ ba nhãn: lúc khối thẻ cao nhất.
      tester.widget<Slider>(find.byType(Slider)).onChanged!(2.4);
      await tester.pump();
      for (final text in ['Đi bộ · 5.0 km', 'Đang đến', 'Ngày 1']) {
        expect(tester.getTopLeft(find.text(text).last).dy, greaterThan(free), reason: text);
      }
    });
  }

  testWidgets('TC-18 · khoá bản đồ bị từ chối: không có lớp phim, không tự phát, thẻ vẫn chạy', (tester) async {
    await _open(tester, map: RecordingAppMap(prober: (_) async => MapKeyStatus.keyRejected));
    expect(find.text('Không tải được bản đồ.'), findsOneWidget);
    expect(find.byType(FilmLayer), findsNothing);
    expect(find.byType(AppMascot), findsNothing);
    expect(_button('Phát'), findsOneWidget);

    await tester.tap(_button('Phát'));
    await tester.pump();
    await _run(tester, 2.4);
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
    tester.widget<Slider>(find.byType(Slider)).onChanged!(4);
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
