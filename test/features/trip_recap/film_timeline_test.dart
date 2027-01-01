// TASK-043 · TC-04, TC-05, TC-06, TC-20: dòng thời gian của phim nhìn lại (RD-15).
// TASK-222 · TC-T222-5 → 9: thời lượng, camera, hướng, độ tối theo giờ.
// TASK-224: bìa 3 giây ở đầu nên mọi mốc dời 3 giây, chỉ số đoạn dời một.

import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/map/map_viewport.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/trip_recap/domain/film_timeline.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';

RecapStop _stop(String id, double lat, {String? start, String? end}) => RecapStop(
  activityId: id,
  order: 1,
  name: 'Nơi $id',
  position: MapLatLng(lat, 108.2),
  startTime: start,
  endTime: end,
);

RecapMove _move(String from, String to, {int? meters, int? minutes, List<MapLatLng>? path}) =>
    RecapMove(fromActivityId: from, toActivityId: to, meters: meters, minutes: minutes, path: path);

RecapFilm _film({int? minutes = 30, int? meters = 5000, double secondLat = 16.045, List<MapLatLng>? path}) => RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      stops: [_stop('a', 16, start: '08:00', end: '10:00'), _stop('b', secondLat, start: '11:00', end: '12:00')],
      moves: [_move('a', 'b', meters: meters, minutes: minutes, path: path)],
    ),
    RecapDay(dayNumber: 2, stops: [_stop('c', 16.1, start: '09:15')], moves: const []),
  ],
);

const _s1 = MapLatLng(10.3400, 107.0800);

/// 4 km về đông, rẽ 90 độ sang bắc 40 km, rẽ 150 độ đi 0,8 km.
const _s2 = MapLatLng(10.3400, 107.11652);
const _s3 = MapLatLng(10.70175, 107.11652);
const _s4 = MapLatLng(10.69549, 107.12018);

RecapStop _at(String id, MapLatLng at, String start) =>
    RecapStop(activityId: id, order: 1, name: 'Nơi $id', position: at, startTime: start);

RecapMove _leg(String from, String to, MapLatLng a, MapLatLng b, int meters) => RecapMove(
  fromActivityId: from,
  toActivityId: to,
  path: [a, b],
  mode: StopTravel.motorbike,
  meters: meters,
  minutes: 20,
);

/// Phim mẫu của TC-T222-12: ngày 1 bốn nơi, ngày 2 một nơi.
final sampleFilm = RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      stops: [_at('a', _s1, '08:00'), _at('b', _s2, '10:00'), _at('c', _s3, '16:30'), _at('d', _s4, '18:30')],
      moves: [_leg('a', 'b', _s1, _s2, 4000), _leg('b', 'c', _s2, _s3, 40000), _leg('c', 'd', _s3, _s4, 800)],
    ),
    RecapDay(dayNumber: 2, stops: [_at('e', _s1, '07:00')], moves: const []),
  ],
);

/// Góc nhỏ nhất giữa hai hướng, độ.
double _turn(double a, double b) => ((a - b + 540) % 360 - 180).abs();

void main() {
  test('TC-04 · hai ngày: đủ đoạn, đúng thời lượng', () {
    final timeline = buildFilmTimeline(_film());
    expect(
      [for (final s in timeline.segments) s.kind],
      [
        FilmSegmentKind.cover,
        FilmSegmentKind.stay,
        FilmSegmentKind.move,
        FilmSegmentKind.stay,
        FilmSegmentKind.dayChange,
        FilmSegmentKind.stay,
        FilmSegmentKind.end,
      ],
    );
    final durations = [for (final s in timeline.segments) s.duration];
    // TC-T222-7: đứng 2,3 · đi mét ÷ 1800 · sang ngày 1,6.
    for (final (i, expected) in [3.0, 2.3, 2.78, 2.3, 1.6, 2.3, 3.8].indexed) {
      expect(durations[i], closeTo(expected, 0.01));
    }
    expect(timeline.total, closeTo(18.08, 0.01));
  });

  test('TC-04 · đoạn đi ngắn, dài bị kẹp ở 2,2 và 3,6 giây; thiếu quãng đường thì lấy đường chim bay', () {
    double move(RecapFilm film) => buildFilmTimeline(film).segments[2].duration;
    expect(move(_film(meters: 100)), 2.2);
    expect(move(_film(meters: 90000)), 3.6);
    // 0,045 độ vĩ khoảng 5 km.
    expect(move(_film(meters: null)), closeTo(2.78, 0.01));
  });

  test('TC-04 · thiếu quãng đường mà có tuyến thì lấy độ dài tuyến', () {
    const path = [MapLatLng(16, 108.2), MapLatLng(16.03, 108.2), MapLatLng(16, 108.2), MapLatLng(16.03, 108.2)];
    // Ba lần 0,03 độ vĩ, khoảng 10 km: kẹp ở 3,6 giây; đường chim bay 5 km chỉ ra 2,78 giây.
    expect(buildFilmTimeline(_film(meters: null, path: path)).segments[2].duration, 3.6);
  });

  test('TC-05 · chỉ ngày 2: chỉ còn nơi của ngày 2, bắt đầu từ 0', () {
    final timeline = buildFilmTimeline(_film(), dayNumber: 2);
    expect(
      [for (final s in timeline.segments) s.kind],
      [FilmSegmentKind.cover, FilmSegmentKind.stay, FilmSegmentKind.end],
    );
    expect(timeline.segments.first.start, 0);
    expect(timeline.total, closeTo(9.1, 1e-9));
    expect(timeline.frameAt(0).stop.stop.activityId, 'c');
    expect(timeline.frameAt(0).dayNumber, 2);
  });

  /// Giữa đoạn đi đầu tiên.
  double midMove(FilmTimeline timeline) => timeline.segments[2].start + timeline.segments[2].duration / 2;

  test('TC-06 · đang đi nửa đoạn: 10:00 cộng nửa của 30 phút là 10:15', () {
    final timeline = buildFilmTimeline(_film());
    final frame = timeline.frameAt(midMove(timeline) + 0.001);
    expect(frame.kind, FilmSegmentKind.move);
    expect(frame.stop.stop.activityId, 'b');
    expect(frame.clockMinutes, 10 * 60 + 15);
  });

  test('TC-06 · chặng không có số phút: chạy theo 20 phút tạm', () {
    final timeline = buildFilmTimeline(_film(minutes: null));
    expect(timeline.frameAt(midMove(timeline) + 0.001).clockMinutes, 10 * 60 + 10);
  });

  test('đang dừng thì hiện giờ tới nơi; quá cuối phim thì đứng ở nơi cuối', () {
    final timeline = buildFilmTimeline(_film());
    expect(timeline.frameAt(3).clockMinutes, 8 * 60);
    final end = timeline.frameAt(99);
    expect(end.stop.stop.activityId, 'c');
    expect(end.clockMinutes, 9 * 60 + 15);
    expect(end.position, const MapLatLng(16.1, 108.2));
  });

  test('sang ngày mới: nửa đầu ở nơi cũ, nửa sau ở nơi mới, khung tối đi rồi sáng lại', () {
    final timeline = buildFilmTimeline(_film());
    final start = timeline.segments[4].start;
    final before = timeline.frameAt(start + 0.7);
    final after = timeline.frameAt(start + 0.9);
    expect((before.kind, before.dayNumber, before.nextDayNumber), (FilmSegmentKind.dayChange, 1, 2));
    expect(before.stop.stop.activityId, 'b');
    expect(after.stop.stop.activityId, 'c');
    expect(before.zoom, filmStopZoom);
    expect(timeline.frameAt(start).veil, 0);
    expect(timeline.frameAt(start + 0.8).veil, closeTo(1, 1e-6));
    expect(before.veil, greaterThan(0.5));
    expect(timeline.frameAt(start + 1.599).veil, 0);
    expect(timeline.frameAt(3).veil, 0);
  });

  test('không có tuyến: vị trí đi thẳng giữa hai nơi, không có đường để vẽ', () {
    final timeline = buildFilmTimeline(_film());
    final frame = timeline.frameAt(midMove(timeline));
    expect(frame.position.lat, closeTo(16.0225, 1e-4));
    expect(timeline.segments[2].route, isNull);
    expect(timeline.traveled(2, frame), isEmpty);
  });

  test('có tuyến: phần đã đi dài dần, đi xong thì đủ tuyến', () {
    const path = [MapLatLng(16, 108.2), MapLatLng(16.02, 108.21), MapLatLng(16.045, 108.2)];
    final timeline = buildFilmTimeline(_film(path: path));
    expect(timeline.traveled(2, timeline.frameAt(4)), isEmpty);
    final half = timeline.traveled(2, timeline.frameAt(midMove(timeline)));
    expect(half.first, path.first);
    expect(half.last, isNot(path.last));
    expect(half.length, greaterThanOrEqualTo(2));
    expect(timeline.traveled(2, timeline.frameAt(9)), path);
  });

  test('TC-20 · đoạn 100 km: giữa đoạn thu nhỏ nhưng không dưới 5, hai đầu bằng mức lúc dừng', () {
    final timeline = buildFilmTimeline(_film(meters: 100000, secondLat: 16.9));
    final move = timeline.segments[2];
    double zoomAt(double f) => timeline.frameAt(move.start + move.duration * f).zoom;
    expect(zoomAt(0), closeTo(filmStopZoom, 1e-6));
    expect(zoomAt(0.5), lessThan(filmStopZoom - 3));
    expect(zoomAt(0.5), greaterThanOrEqualTo(5));
    expect(zoomAt(0.999999), closeTo(filmStopZoom, 1e-3));
    // Tốc độ trôi trung bình ở mức phóng giữa đoạn không quá 420dp mỗi giây.
    final worldPart = (0.9 / 360) / math.cos(16.45 * math.pi / 180);
    expect(worldPart * 512 * math.pow(2, zoomAt(0.5)) / move.duration, lessThanOrEqualTo(421));
  });

  test('phim rỗng thì không có đoạn nào', () {
    expect(buildFilmTimeline(const RecapFilm(days: [])).segments, isEmpty);
  });

  group('TASK-222', () {
    const portrait = Size(360, 640);
    const square = Size(360, 360);

    test('TC-T222-7 · mức phóng khi đứng là 15,5', () {
      expect(filmStopZoom, 15.5);
    });

    test('TC-T222-5 · mọi mốc 0,1 giây: La Cà ở (50%, 63%), khung vuông ở (50%, 58%)', () {
      final timeline = buildFilmTimeline(sampleFilm);
      for (final (size, ratio) in [(portrait, 0.63), (square, 0.58)]) {
        for (var t = 0.0; t <= timeline.total; t += 0.1) {
          final frame = timeline.frameAt(t);
          // Bìa không có La Cà trên bản đồ; thẻ kết nhìn thẳng xuống cả chuyến.
          if (frame.kind == FilmSegmentKind.cover || frame.kind == FilmSegmentKind.end) continue;
          final camera = filmCamera(frame, size);
          expect((camera.pitch, camera.zoom), (60, frame.zoom));
          final at = MapViewport(
            center: camera.center,
            zoom: camera.zoom,
            size: size,
            pitch: camera.pitch,
            bearing: camera.bearing,
          ).project(frame.position);
          expect(at.dx, closeTo(size.width / 2, 0.5), reason: '$size tại $t');
          expect(at.dy, closeTo(size.height * ratio, 0.5), reason: '$size tại $t');
        }
      }
    });

    test('TC-T222-6 · 24 mẫu mỗi giây: trong một ngày hai mẫu liền nhau lệch không quá 12 độ', () {
      final timeline = buildFilmTimeline(sampleFilm);
      var previous = timeline.frameAt(0);
      var turned = 0.0;
      for (var i = 1; i / 24 <= timeline.total; i++) {
        final frame = timeline.frameAt(i / 24);
        if (frame.kind == FilmSegmentKind.end) break;
        if (frame.dayNumber == previous.dayNumber) {
          final turn = _turn(frame.heading, previous.heading);
          expect(turn, lessThanOrEqualTo(12), reason: 'tại ${i / 24}');
          turned += turn;
        }
        previous = frame;
      }
      // Có xoay thật: rẽ 90 rồi 150 độ.
      expect(turned, greaterThan(240));
    });

    test('hướng theo tuyến; nơi đầu, nơi cuối xoay 20 độ; ngày một nơi xoay từ hướng bắc', () {
      final timeline = buildFilmTimeline(sampleFilm);
      final segments = timeline.segments;
      double heading(int i, double f) =>
          timeline.frameAt(segments[i].start + segments[i].duration * f).heading;
      // Nơi đầu: từ (đông − 20) tới đông.
      expect(_turn(heading(1, 0), 70), lessThan(1));
      expect(_turn(heading(1, 0.9999), 90), lessThan(1));
      expect(_turn(heading(2, 0.5), 90), lessThan(1));
      // Nơi thứ hai xoay từ đông sang bắc.
      expect(_turn(heading(3, 0.9999), 0), lessThan(1));
      // Nơi cuối ngày: từ hướng tới (150) thêm 20 độ.
      expect(_turn(heading(7, 0), 150), lessThan(1));
      expect(_turn(heading(7, 0.9999), 170), lessThan(1));
      // Ngày 2 chỉ một nơi.
      expect(_turn(heading(9, 0), 0), lessThan(0.1));
      expect(_turn(heading(9, 0.9999), 20), lessThan(0.1));
    });

    test('chỗ nối hai đoạn không quay quá nửa vòng, kể cả khi đường đi tiếp gần như quay đầu', () {
      // Tới nơi theo hướng bắc; đi tiếp theo 179 độ rồi ngoặt ngay sang 240 độ, làm mượt đẩy hướng đầu quá 180.
      const a = MapLatLng(10.00, 107.0);
      const b = MapLatLng(10.02, 107.0);
      const turnAt = MapLatLng(10.017287, 107.000048);
      const c = MapLatLng(10.010505, 106.988161);
      final timeline = buildFilmTimeline(
        RecapFilm(
          days: [
            RecapDay(
              dayNumber: 1,
              stops: [_at('a', a, '08:00'), _at('b', b, '09:00'), _at('c', c, '10:00')],
              moves: const [
                RecapMove(fromActivityId: 'a', toActivityId: 'b', path: [a, b], meters: 2200),
                RecapMove(fromActivityId: 'b', toActivityId: 'c', path: [b, turnAt, c], meters: 1800),
              ],
            ),
          ],
        ),
      );
      final stay = timeline.segments[3];
      final turned =
          timeline.frameAt(stay.start + stay.duration - 1e-6).heading - timeline.frameAt(stay.start).heading;
      expect(turned.abs(), lessThanOrEqualTo(180));
    });

    test('không có tuyến: hướng từ nơi này tới nơi kia', () {
      final timeline = buildFilmTimeline(_film());
      expect(_turn(timeline.frameAt(midMove(timeline)).heading, 0), lessThan(1));
    });

    test('TC-T222-8 · độ tối theo phút trong ngày', () {
      int m(int h, int min) => h * 60 + min;
      final cases = <int?, double>{
        m(12, 0): 0,
        m(17, 10): 0,
        m(17, 40): 0.5,
        m(18, 10): 1,
        m(23, 0): 1,
        m(5, 50): 1,
        m(6, 10): 0.5,
        m(6, 30): 0,
        null: 0,
      };
      for (final MapEntry(key: minutes, value: dark) in cases.entries) {
        expect(filmDarkness(minutes), closeTo(dark, 1e-9), reason: '$minutes');
      }
    });

    test('AC-4 · khung tối dần: trong một ngày không đổi đột ngột giữa hai khung liền nhau', () {
      final timeline = buildFilmTimeline(sampleFilm);
      var previous = timeline.frameAt(0);
      for (var i = 1; i / 24 <= timeline.total; i++) {
        final frame = timeline.frameAt(i / 24);
        // Đổi sang thẻ kết nằm sau lớp tối.
        if (frame.kind == FilmSegmentKind.end) break;
        if (frame.dayNumber == previous.dayNumber) {
          expect((frame.darkness - previous.darkness).abs(), lessThan(0.1), reason: 'tại ${i / 24}');
        }
        previous = frame;
      }
      // Đứng ở nơi 18:30 thì tối hẳn.
      final d = timeline.segments[7];
      expect(timeline.frameAt(d.start + d.duration - 0.01).darkness, 1);
      expect(timeline.frameAt(0).darkness, 0);
    });

    test('TC-T222-9 · có giờ tối thì cần bản đồ tối từ đầu; phim ban ngày chỉ cần khi tới nơi cuối', () {
      final day = buildFilmTimeline(_film());
      expect(day.darkMapAt, day.segments[day.segments.length - 2].start);
      expect(buildFilmTimeline(sampleFilm).darkMapAt, 0);
      expect(buildFilmTimeline(sampleFilm, dayNumber: 2).darkMapAt, 3);
    });

    test('chặng xe máy thì ngồi xe máy, kể cả lúc đứng ở hai đầu chặng', () {
      final timeline = buildFilmTimeline(sampleFilm);
      expect(timeline.frameAt(3).onBike, isTrue);
      expect(timeline.frameAt(timeline.segments[2].start + 0.5).onBike, isTrue);
      expect(timeline.frameAt(timeline.segments[3].start + 0.5).onBike, isTrue);
      expect(buildFilmTimeline(_film()).frameAt(3).onBike, isFalse);
    });
  });
}
