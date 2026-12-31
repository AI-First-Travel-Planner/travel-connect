// TASK-223 · TC-T223-3, 4 và phần trạng thái của TC-T223-7, 10, 11: lúc nào tải ảnh, giữ ảnh nào để dựng phim.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/trip_recap/domain/film_timeline.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';
import 'package:travel_connect/features/trip_recap/state/film_photos.dart';
import 'package:travel_connect/features/trip_recap/state/recap_controller.dart';

RecapPhoto _photo(String name, {bool external = false}) => RecapPhoto(
  url: Uri.parse('https://media.test/$name.jpg'),
  width: 320,
  height: 320,
  author: external ? 'Google Maps' : 'Balou46',
  license: external ? null : 'CC BY-SA 3.0',
  isExternal: external,
);

RecapPhoto _small(String placeId, {bool external = false}) => _photo('$placeId-nho', external: external);

RecapPhoto _large(String placeId, {bool external = false}) => _photo('$placeId-lon', external: external);

RecapStop _stop(
  String id,
  String? placeId, {
  RecapPlaceOrigin origin = RecapPlaceOrigin.catalog,
  RecapPhoto? photo,
}) => RecapStop(
  activityId: id,
  order: 1,
  name: id,
  position: const MapLatLng(16.06, 108.22),
  placeId: placeId,
  origin: origin,
  coverPhoto: photo,
);

class _Repo implements RecapRepository {
  _Repo([this.reply]);

  final Future<Result<RecapPhoto?>> Function(String placeId)? reply;

  /// Mã nơi của từng lời gọi chi tiết.
  final calls = <String>[];

  @override
  Future<Result<RecapFilm>> load(String tripId) async => const Ok(RecapFilm(days: []));

  @override
  Future<Result<RecapPhoto?>> placePhoto(String placeId) {
    calls.add(placeId);
    return reply?.call(placeId) ?? Future.value(Ok(_large(placeId)));
  }
}

/// Trình tải ảnh giả: ghi lại ảnh được xin, trả theo [answer] (mặc định tải được).
class _Loader {
  _Loader([this.answer]);

  final Future<bool> Function(RecapPhoto photo)? answer;
  final urls = <Uri>[];

  Future<bool> call(RecapPhoto photo) {
    urls.add(photo.url);
    return answer?.call(photo) ?? Future.value(true);
  }
}

({ProviderContainer container, FilmPhotosController photos}) _open(_Repo repo) {
  final container = ProviderContainer(overrides: [recapRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(container.dispose);
  // Giữ provider sống như lúc màn đang mở.
  container.listen(filmPhotosProvider, (_, _) {});
  return (container: container, photos: container.read(filmPhotosProvider.notifier));
}

void main() {
  group('TC-T223-3 · ảnh của polaroid', () {
    final stop = _stop('a', 'p1', photo: _small('p1'));

    test('chi tiết nơi có ảnh thì dùng ảnh lớn, thẻ vẫn dùng ảnh nhỏ', () async {
      final rig = _open(_Repo());
      expect(rig.container.read(filmPhotosProvider).polaroid(stop)?.url, _small('p1').url);
      rig.photos.loadAhead([stop], stop);
      await pumpEventQueue();
      final photos = rig.container.read(filmPhotosProvider);
      expect(photos.polaroid(stop)?.url, _large('p1').url);
      expect(photos.thumbnail(stop)?.url, _small('p1').url);
    });

    final replies = <String, Result<RecapPhoto?>>{
      'không có ảnh': const Ok(null),
      '404': const Err(ApiFailure(code: 'PLACE_NOT_FOUND')),
      '500': const Err(ServerFailure()),
      'mất mạng': const Err(OfflineFailure()),
    };
    for (final MapEntry(:key, :value) in replies.entries) {
      test('chi tiết nơi $key thì dùng ảnh nhỏ', () async {
        final rig = _open(_Repo((_) async => value));
        rig.photos.loadAhead([stop], stop);
        await pumpEventQueue();
        expect(rig.container.read(filmPhotosProvider).polaroid(stop)?.url, _small('p1').url);
      });
    }

    test('không có ảnh nào thì không có polaroid', () async {
      final bare = _stop('a', 'p1');
      final rig = _open(_Repo((_) async => const Ok(null)));
      rig.photos.loadAhead([bare], bare);
      await pumpEventQueue();
      final photos = rig.container.read(filmPhotosProvider);
      expect((photos.polaroid(bare), photos.thumbnail(bare)), (null, null));
    });
  });

  group('TC-T223-4 · tải lúc xem', () {
    test('chỉ tải nơi đang tới và nơi kế', () async {
      final repo = _Repo();
      final stops = [_stop('a', 'p1'), _stop('b', 'p2'), _stop('c', 'p3')];
      _open(repo).photos.loadAhead(stops, stops.first);
      await pumpEventQueue();
      expect(repo.calls, ['p1', 'p2']);
    });

    for (final (name, reply) in <(String, Result<RecapPhoto?>?)>[
      ('được', null),
      ('lỗi', const Err(ServerFailure())),
    ]) {
      test('phát hết phim, lời gọi $name: mỗi mã một lần, nơi tự thêm không gọi', () async {
        final repo = _Repo(reply == null ? null : (_) async => reply);
        final stops = [
          _stop('a', 'p1'),
          _stop('b', 'tu-them', origin: RecapPlaceOrigin.userManual),
          _stop('c', 'p1'),
        ];
        final timeline = buildFilmTimeline(
          RecapFilm(
            days: [
              RecapDay(
                dayNumber: 1,
                stops: stops,
                moves: const [
                  RecapMove(fromActivityId: 'a', toActivityId: 'b'),
                  RecapMove(fromActivityId: 'b', toActivityId: 'c'),
                ],
              ),
            ],
          ),
        );
        final rig = _open(repo);
        for (var t = 0.0; t <= timeline.total; t += 0.1) {
          rig.photos.loadAhead(stops, timeline.frameAt(t).stop.stop);
          await pumpEventQueue(times: 1);
        }
        await pumpEventQueue();
        expect(repo.calls, ['p1']);
      });
    }
  });

  group('TC-T223-7 · ảnh tải lỗi', () {
    test('lỗi ảnh lớn thì về ảnh nhỏ, lỗi cả hai thì như nơi không có ảnh', () async {
      final stop = _stop('a', 'p1', photo: _small('p1'));
      final rig = _open(_Repo());
      rig.photos.loadAhead([stop], stop);
      await pumpEventQueue();

      await rig.photos.markBroken(_large('p1'));
      expect(rig.container.read(filmPhotosProvider).polaroid(stop)?.url, _small('p1').url);

      await rig.photos.markBroken(_small('p1'));
      final photos = rig.container.read(filmPhotosProvider);
      expect((photos.polaroid(stop), photos.thumbnail(stop)), (null, null));
    });

    test('tải trước gặp ảnh lỗi thì video không có ảnh đó và không ghi URL', () async {
      final printed = <String>[];
      final stops = [_stop('a', 'p1', photo: _small('p1'))];
      final rig = _open(_Repo());
      final video = await runZoned(
        () => rig.photos.prepareForVideo(
          stops,
          loadImage: _Loader((p) async => p.url == _small('p1').url ? false : throw StateError('${p.url}')).call,
        ),
        zoneSpecification: ZoneSpecification(print: (_, _, _, line) => printed.add(line)),
      );
      expect((video!.polaroid(stops.first), video.thumbnail(stops.first)), (null, null));
      expect(printed, isEmpty);
    });
  });

  group('TC-T223-10 · ảnh ngoài', () {
    test('trên màn thì có, video thì không và không tải', () async {
      final stop = _stop('a', 'p1', photo: _small('p1', external: true));
      final rig = _open(_Repo((id) async => Ok(_large(id, external: true))));
      rig.photos.loadAhead([stop], stop);
      await pumpEventQueue();
      final screen = rig.container.read(filmPhotosProvider);
      expect(screen.polaroid(stop)?.url, _large('p1').url);
      expect(screen.thumbnail(stop)?.url, _small('p1').url);

      final loader = _Loader();
      final video = (await rig.photos.prepareForVideo([stop], loadImage: loader.call))!;
      expect((video.polaroid(stop), video.thumbnail(stop)), (null, null));
      expect(loader.urls, isEmpty);
    });
  });

  group('tải trước khi xuất', () {
    test('tải ảnh của mọi nơi, nơi lặp lại chỉ gọi và tải một lần', () async {
      final repo = _Repo();
      final loader = _Loader();
      final stops = [
        _stop('a', 'p1', photo: _small('p1')),
        _stop('b', 'tu-them', origin: RecapPlaceOrigin.userPinned),
        _stop('c', 'p1', photo: _small('p1')),
        _stop('d', 'p3', photo: _small('p3')),
      ];
      final video = (await _open(repo).photos.prepareForVideo(stops, loadImage: loader.call))!;
      expect(repo.calls, ['p1', 'p3']);
      expect(
        loader.urls,
        unorderedEquals([_small('p1').url, _large('p1').url, _small('p3').url, _large('p3').url]),
      );
      expect(video.polaroid(stops[2])?.url, _large('p1').url);
      expect(video.thumbnail(stops[3])?.url, _small('p3').url);
      expect(video.polaroid(stops[1]), isNull);
    });

    // `testWidgets` để tua đồng hồ giả.
    testWidgets('TC-T223-11 · ảnh không bao giờ tải xong: sau 15 giây vẫn xong, dùng ảnh đang có', (tester) async {
      final stops = [_stop('a', 'p1', photo: _small('p1'))];
      final rig = _open(_Repo());
      final loader = _Loader((p) => p.url == _small('p1').url ? Future.value(true) : Completer<bool>().future);
      FilmPhotos? video;
      unawaited(rig.photos.prepareForVideo(stops, loadImage: loader.call).then((v) => video = v));

      await tester.pump(filmPhotoWait - const Duration(milliseconds: 1));
      expect(video, isNull);
      await tester.pump(const Duration(milliseconds: 1));
      expect(video?.polaroid(stops.first)?.url, _small('p1').url);
      await tester.pump();
    });

    testWidgets('tối đa 4 nơi cùng lúc, hết giờ thì không bắt đầu nơi mới', (tester) async {
      final pending = <Completer<Result<RecapPhoto?>>>[];
      final repo = _Repo((_) => (pending..add(Completer())).last.future);
      final loader = _Loader();
      final rig = _open(repo);
      var finished = false;
      unawaited(
        rig.photos
            .prepareForVideo([for (var i = 0; i < 10; i++) _stop('$i', 'p$i')], loadImage: loader.call)
            .then((_) => finished = true),
      );
      await tester.pump();
      expect(repo.calls, hasLength(4));

      await tester.pump(filmPhotoWait);
      expect(finished, isTrue);
      for (final c in pending) {
        c.complete(Ok(_large('tre')));
      }
      await tester.pump();
      expect(repo.calls, hasLength(4));
      // Chi tiết về muộn: phim trên màn dùng được, lượt video đã đóng thì không tải thêm.
      expect(loader.urls, isEmpty);
    });

    testWidgets('TC-T223-11 · huỷ lúc đang tải ảnh thì dừng ngay', (tester) async {
      final repo = _Repo();
      final rig = _open(repo);
      final stop = Completer<void>();
      var finished = false;
      FilmPhotos? video;
      unawaited(
        rig.photos
            .prepareForVideo(
              [for (var i = 0; i < 10; i++) _stop('$i', 'p$i', photo: _small('p$i'))],
              loadImage: _Loader((_) => Completer<bool>().future).call,
              cancelled: stop.future,
            )
            .then((v) {
              finished = true;
              video = v;
            }),
      );
      await tester.pump();
      expect(finished, isFalse);

      stop.complete();
      await tester.pump();
      expect((finished, video), (true, null));
      expect(repo.calls, hasLength(4));
      // Đồng hồ 15 giây cũng phải tắt: `testWidgets` báo lỗi nếu còn timer treo.
    });

    testWidgets('rời màn lúc đang tải thì dừng', (tester) async {
      final container = ProviderContainer(overrides: [recapRepositoryProvider.overrideWithValue(_Repo())]);
      final subscription = container.listen(filmPhotosProvider, (_, _) {});
      var finished = false;
      unawaited(
        container
            .read(filmPhotosProvider.notifier)
            .prepareForVideo(
              [_stop('a', 'p1', photo: _small('p1'))],
              loadImage: _Loader((_) => Completer<bool>().future).call,
            )
            .then((v) => finished = v == null),
      );
      await tester.pump();
      subscription.close();
      container.dispose();
      await tester.pump();
      expect(finished, isTrue);
    });
  });
}
