// TASK-221 · phim của chuyến được chia sẻ: RD-15 mở từ RD-10.
// TC-T221-5, 6, 11 → 14, 16, 20, 21, 25 → 27.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/map/map_probe.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/trip_recap/data/shared_trip_recap_repository.dart';
import 'package:travel_connect/features/trip_recap/domain/film_timeline.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';
import 'package:travel_connect/features/trip_recap/presentation/film_frame.dart';
import 'package:travel_connect/features/trip_recap/presentation/recap_screen.dart';

import '../../support/recording_app_map.dart';

const _noLocatable = 'Chưa có địa điểm nào định vị được trên bản đồ.';
const _a = MapLatLng(16.118, 108.278);
const _b = MapLatLng(16.068, 108.224);

class _Repo extends Fake implements SharedTripRepository {
  _Repo(this.replies);

  final List<FutureOr<Result<SharedTripDetail>> Function()> replies;
  int loads = 0;

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) async {
    loads++;
    return replies.length > 1 ? replies.removeAt(0)() : replies.single();
  }
}

SharedActivity _at(String placeId, {MapLatLng? position, String start = '08:00', String? end = '10:00'}) => SharedActivity(
  placeId: placeId,
  name: 'Nơi $placeId',
  type: StopType.attraction,
  startTime: start,
  endTime: end,
  position: position,
  address: 'Sơn Trà, Đà Nẵng',
);

SharedTripDetail _trip(
  List<SharedDay>? days, {
  List<(String, String)> destinations = const [('d1', 'Đà Nẵng')],
}) => SharedTripDetail(
  summary: SharedTripSummary(
    id: 't1',
    author: const AuthorRef(accountId: 'a1', displayName: 'Minh Anh'),
    destinationNames: [for (final d in destinations) d.$2],
    destinationIds: [for (final d in destinations) d.$1],
    dayCount: days?.length ?? 0,
    activityCount: 0,
    publishedAt: DateTime.utc(2026, 12, 18),
  ),
  days: days,
);

/// Hai ngày, ngày 1 có một đoạn đi từ 10:00 tới 11:00.
SharedTripDetail _twoDays({List<(String, String)> destinations = const [('d1', 'Đà Nẵng')]}) => _trip([
  SharedDay(
    dayIndex: 1,
    destinationId: 'd1',
    activities: [_at('p1', position: _a), _at('p2', position: _b, start: '11:00', end: '12:00')],
  ),
  SharedDay(dayIndex: 2, destinationId: 'd1', activities: [_at('p3', position: _a, start: '09:00')]),
], destinations: destinations);

Future<RecapFilm> _film(SharedTripDetail trip) async {
  final result = await SharedTripRecapRepository(trips: _Repo([() => Ok(trip)])).load('t1');
  return (result as Ok<RecapFilm>).value;
}

/// Mở RD-15 từ một màn gốc để thấy màn đóng.
Future<(_Repo, RecordingAppMap)> _open(
  WidgetTester tester,
  List<FutureOr<Result<SharedTripDetail>> Function()> replies, {
  RecordingAppMap? map,
  bool settle = true,
  bool reduceMotion = false,
  double textScale = 1,
}) async {
  final repo = _Repo(replies);
  final recording = map ?? RecordingAppMap();
  tester.view
    ..devicePixelRatio = 3
    ..physicalSize = const Size(360, 640) * 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [sharedTripRepositoryProvider.overrideWithValue(repo), ...recording.overrides],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: reduceMotion),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const SharedRecapScreen(sharedTripId: 't1'))),
              child: const Text('Mở'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở'));
  if (!settle) {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return (repo, recording);
  }
  await tester.pumpAndSettle();
  await _mapReady(tester, recording);
  return (repo, recording);
}

Future<void> _mapReady(WidgetTester tester, RecordingAppMap map) async {
  if (map.args == null) return;
  map.styleLoaded();
  await tester.pump();
}

/// Qua 3 giây bìa, đang đứng ở nơi đầu. Lúc còn ở bìa thì không có thẻ ngày, thẻ nơi (TASK-224).
const double _atFirst = 3.5;

/// Giữa đoạn đi từ nơi đầu tới nơi thứ hai: 3 giây bìa, 2,3 giây đứng, rồi 1,4 giây vào đoạn đi.
const double _halfwayToSecond = 6.7;

Finder _button(String label) => find.bySemanticsLabel(label);

Future<void> _run(WidgetTester tester, double seconds) =>
    tester.pump(Duration(microseconds: (seconds * 1000000).round()));

void main() {
  test('TC-T221-5: bỏ nơi và ngày không có vị trí, không có tuyến, tên điểm đến theo từng ngày', () async {
    final film = await _film(
      _trip([
        SharedDay(dayIndex: 1, destinationId: 'd1', activities: [_at('p1', position: _a), _at('p2'), _at('p3', position: _b)]),
        SharedDay(dayIndex: 2, destinationId: 'd2', activities: [_at('p4')]),
        SharedDay(dayIndex: 3, destinationId: 'd9', activities: [_at('p5', position: _a)]),
      ], destinations: const [('d1', 'Đà Nẵng'), ('d2', 'Hội An')]),
    );

    expect([for (final d in film.days) d.dayNumber], [1, 3]);
    expect([for (final s in film.days.first.stops) (s.order, s.name)], [(1, 'Nơi p1'), (3, 'Nơi p3')]);
    final move = film.days.first.moves.single;
    expect((move.path, move.mode, move.meters, move.minutes), (null, null, null, null));
    expect([for (final d in film.days) d.cityName], ['Đà Nẵng', 'Đà Nẵng, Hội An']);
  });

  group('TC-T221-6: đồng hồ ở giữa đoạn đi', () {
    Future<int?> halfway({required String start, String? end, required String next}) async {
      final film = await _film(
        _trip([
          SharedDay(dayIndex: 1, activities: [
            _at('p1', position: _a, start: start, end: end),
            _at('p2', position: _b, start: next),
          ]),
        ]),
      );
      final timeline = buildFilmTimeline(film);
      final move = timeline.segments[2];
      expect(move.kind, FilmSegmentKind.move);
      return timeline.frameAt(move.start + move.duration / 2).clockMinutes;
    }

    test('rời 10:00, tới 11:00 là 10:30', () async {
      expect(await halfway(start: '08:00', end: '10:00', next: '11:00'), 10 * 60 + 30);
    });
    test('rời 10:00, tới 09:50 thì đứng ở 10:00', () async {
      expect(await halfway(start: '08:00', end: '10:00', next: '09:50'), 10 * 60);
    });
    test('chỉ có giờ bắt đầu 09:00, tới 11:00 là 10:00', () async {
      expect(await halfway(start: '09:00', next: '11:00'), 10 * 60);
    });
  });

  testWidgets('TC-T221-11: không còn xem được thì đóng màn, báo câu của máy chủ hoặc câu của app', (tester) async {
    await _open(tester, [
      () => const Err(
        ApiFailure(code: 'COMMUNITY_SHARED_TRIP_NOT_FOUND', messageVi: 'Không tìm thấy chuyến đi được chia sẻ.'),
      ),
    ]);
    expect(find.byType(SharedRecapScreen), findsNothing);
    expect(find.text('Không tìm thấy chuyến đi được chia sẻ.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _open(tester, [() => const Err(ApiFailure(code: 'COMMUNITY_SHARED_TRIP_NOT_FOUND'))]);
    expect(find.byType(SharedRecapScreen), findsNothing);
    expect(find.text('Chuyến này không còn được chia sẻ'), findsOneWidget);
  });

  testWidgets('TC-T221-12: tự phát, không có Xuất video, Tuỳ chọn phim có tốc độ và từng ngày', (tester) async {
    await _open(tester, [() => Ok(_twoDays())]);
    expect(_button('Tạm dừng'), findsOneWidget);
    // Qua bìa.
    await _run(tester, 3);
    expect(find.text('Ngày 1'), findsWidgets);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(find.text('Xuất video'), findsNothing);

    await tester.tap(_button('Tuỳ chọn phim'));
    await tester.pumpAndSettle();
    expect(find.text('Tốc độ'), findsOneWidget);
    expect(find.text('Cả chuyến'), findsOneWidget);
    expect(find.text('Ngày 2'), findsOneWidget);
  });

  testWidgets('TC-T221-12: giảm chuyển động thì không tự phát', (tester) async {
    await _open(tester, [() => Ok(_twoDays())], reduceMotion: true);
    await _run(tester, 2);
    expect(_button('Phát'), findsOneWidget);
    expect(_button('Tạm dừng'), findsNothing);
  });

  testWidgets('TC-T221-13: đang đi thì ghi "Di chuyển", "Đang đến", không có tuyến để vẽ', (tester) async {
    await _open(tester, [() => Ok(_twoDays())]);
    await _run(tester, _halfwayToSecond);
    expect(find.text('Di chuyển'), findsOneWidget);
    expect(find.text('Đang đến'), findsOneWidget);
    final layer = tester.widget<FilmLayer>(find.byType(FilmLayer));
    expect(layer.timeline.segments.where((s) => s.route != null), isEmpty);
  });

  testWidgets('TC-T221-14, 20: đang tải, lỗi, mất mạng; mỗi lần Thử lại tải đúng một lượt', (tester) async {
    final l = lookupAppLocalizations(const Locale('vi'));
    final first = Completer<Result<SharedTripDetail>>();
    final (repo, map) = await _open(tester, [
      () => first.future,
      () => const Err(OfflineFailure()),
      () => Ok(_twoDays()),
    ], settle: false);
    expect(find.text('Nhìn lại chuyến đi'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);

    first.complete(const Err(ServerFailure()));
    await tester.pumpAndSettle();
    expect(find.text(l.stateErrorMessage), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text(l.stateOfflineMessage), findsOneWidget);
    expect(repo.loads, 2);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(repo.loads, 3);
    await _mapReady(tester, map);
    expect(_button('Tạm dừng'), findsOneWidget);
  });

  for (final (name, trip) in [
    ('không nơi nào có vị trí', _trip([SharedDay(dayIndex: 1, activities: [_at('p1')])])),
    ('chuyến không còn lịch trình', _trip(null)),
  ]) {
    testWidgets('TC-T221-14, 25: $name thì báo rỗng, không mời sửa lịch', (tester) async {
      await _open(tester, [() => Ok(trip)]);
      expect(find.text('Chưa có gì để nhìn lại'), findsOneWidget);
      expect(find.text(_noLocatable), findsOneWidget);
      expect(
        find.text('Thêm vài địa điểm có vị trí vào lịch trình để La Cà cùng bạn đi lại chuyến này nhé.'),
        findsNothing,
      );
      expect(find.text('Mở lịch trình'), findsNothing);
      expect(_button('Tuỳ chọn phim'), findsNothing);
      expect(find.byType(Slider), findsNothing);
    });
  }

  testWidgets('TC-T221-16: 360×640, chữ 130% thì không tràn, nút cao từ 48', (tester) async {
    await _open(tester, [() => Ok(_twoDays())], textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_button('Tạm dừng')).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(_button('Tuỳ chọn phim')).height, greaterThanOrEqualTo(48));
    await _run(tester, _halfwayToSecond);
    expect(tester.takeException(), isNull);
  });

  for (final (name, failure) in <(String, Failure)>[
    ('401', const UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED')),
    ('403', const ApiFailure(code: 'ACCOUNT_NOT_REGISTERED')),
  ]) {
    testWidgets('TC-T221-21: lỗi phiên $name thì màn còn mở, có Thử lại, không báo ngừng chia sẻ', (tester) async {
      await _open(tester, [() => Err(failure)]);
      expect(find.byType(SharedRecapScreen), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('TC-T221-26: chuyến không có điểm đến nào thì thẻ góc trên ghi "chưa xác định"', (tester) async {
    await _open(tester, [() => Ok(_twoDays(destinations: const []))]);
    await _run(tester, _atFirst);
    expect(find.text('chưa xác định'), findsOneWidget);
  });

  testWidgets('TC-T221-27: khoá bản đồ bị từ chối thì không có lớp phim, thẻ nơi vẫn chạy', (tester) async {
    await _open(tester, [
      () => Ok(_twoDays()),
    ], map: RecordingAppMap(prober: (_) async => MapKeyStatus.keyRejected));
    expect(find.text('Không tải được bản đồ.'), findsOneWidget);
    expect(find.byType(FilmLayer), findsNothing);
    expect(_button('Phát'), findsOneWidget);

    await tester.tap(_button('Phát'));
    await tester.pump();
    await _run(tester, _atFirst);
    expect(find.text('Nơi p1'), findsOneWidget);
    await _run(tester, _halfwayToSecond - _atFirst);
    expect(find.text('Nơi p2'), findsOneWidget);
  });
}
