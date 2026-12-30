// TASK-043 · TC-04, TC-05, TC-06, TC-20: dòng thời gian của phim nhìn lại (RD-15).

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/map_types.dart';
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

void main() {
  test('TC-04 · hai ngày: đủ đoạn, đúng thời lượng', () {
    final timeline = buildFilmTimeline(_film());
    expect(
      [for (final s in timeline.segments) s.kind],
      [
        FilmSegmentKind.stay,
        FilmSegmentKind.move,
        FilmSegmentKind.stay,
        FilmSegmentKind.dayChange,
        FilmSegmentKind.stay,
      ],
    );
    final durations = [for (final s in timeline.segments) s.duration];
    for (final (i, expected) in [1.4, 2.0, 1.4, 1.2, 1.4].indexed) {
      expect(durations[i], closeTo(expected, 1e-9));
    }
    expect(timeline.total, closeTo(7.4, 1e-9));
  });

  test('TC-04 · đoạn đi ngắn, dài bị kẹp ở 1,6 và 3,2 giây; thiếu quãng đường thì lấy đường chim bay', () {
    double move(RecapFilm film) => buildFilmTimeline(film).segments[1].duration;
    expect(move(_film(meters: 100)), 1.6);
    expect(move(_film(meters: 90000)), 3.2);
    // 0,045 độ vĩ khoảng 5 km.
    expect(move(_film(meters: null)), closeTo(2.0, 0.01));
  });

  test('TC-04 · thiếu quãng đường mà có tuyến thì lấy độ dài tuyến', () {
    const path = [MapLatLng(16, 108.2), MapLatLng(16.03, 108.2), MapLatLng(16, 108.2), MapLatLng(16.03, 108.2)];
    // Ba lần 0,03 độ vĩ, khoảng 10 km: kẹp ở 3,2 giây; đường chim bay chỉ ra 2,0 giây.
    expect(buildFilmTimeline(_film(meters: null, path: path)).segments[1].duration, 3.2);
  });

  test('TC-05 · chỉ ngày 2: chỉ còn nơi của ngày 2, bắt đầu từ 0', () {
    final timeline = buildFilmTimeline(_film(), dayNumber: 2);
    expect(timeline.segments.single.kind, FilmSegmentKind.stay);
    expect(timeline.segments.single.start, 0);
    expect(timeline.total, 1.4);
    expect(timeline.frameAt(0).stop.stop.activityId, 'c');
    expect(timeline.frameAt(0).dayNumber, 2);
  });

  test('TC-06 · đang đi nửa đoạn: 10:00 cộng nửa của 30 phút là 10:15', () {
    final frame = buildFilmTimeline(_film()).frameAt(2.4);
    expect(frame.kind, FilmSegmentKind.move);
    expect(frame.stop.stop.activityId, 'b');
    expect(frame.clockMinutes, 10 * 60 + 15);
  });

  test('TC-06 · chặng không có số phút: chạy theo 20 phút tạm', () {
    expect(buildFilmTimeline(_film(minutes: null)).frameAt(2.4).clockMinutes, 10 * 60 + 10);
  });

  test('đang dừng thì hiện giờ tới nơi; quá cuối phim thì đứng ở nơi cuối', () {
    final timeline = buildFilmTimeline(_film());
    expect(timeline.frameAt(0).clockMinutes, 8 * 60);
    final end = timeline.frameAt(99);
    expect(end.stop.stop.activityId, 'c');
    expect(end.clockMinutes, 9 * 60 + 15);
    expect(end.position, const MapLatLng(16.1, 108.2));
  });

  test('sang ngày mới: nửa đầu ở nơi cũ, nửa sau ở nơi mới, mức phóng thu lại ở giữa', () {
    final timeline = buildFilmTimeline(_film());
    final before = timeline.frameAt(4.8 + 0.5);
    final after = timeline.frameAt(4.8 + 0.7);
    expect((before.kind, before.dayNumber, before.nextDayNumber), (FilmSegmentKind.dayChange, 1, 2));
    expect(before.stop.stop.activityId, 'b');
    expect(after.stop.stop.activityId, 'c');
    expect(before.zoom, lessThan(filmStopZoom));
  });

  test('không có tuyến: vị trí đi thẳng giữa hai nơi, không có đường để vẽ', () {
    final timeline = buildFilmTimeline(_film());
    final frame = timeline.frameAt(2.4);
    expect(frame.position.lat, closeTo(16.0225, 1e-4));
    expect(timeline.segments[1].route, isNull);
    expect(timeline.traveled(1, frame), isEmpty);
  });

  test('có tuyến: phần đã đi dài dần, đi xong thì đủ tuyến', () {
    const path = [MapLatLng(16, 108.2), MapLatLng(16.02, 108.21), MapLatLng(16.045, 108.2)];
    final timeline = buildFilmTimeline(_film(path: path));
    expect(timeline.traveled(1, timeline.frameAt(1)), isEmpty);
    final half = timeline.traveled(1, timeline.frameAt(2.4));
    expect(half.first, path.first);
    expect(half.last, isNot(path.last));
    expect(half.length, greaterThanOrEqualTo(2));
    expect(timeline.traveled(1, timeline.frameAt(4)), path);
  });

  test('TC-20 · đoạn 100 km: giữa đoạn thu nhỏ nhưng không dưới 5, hai đầu bằng mức lúc dừng', () {
    final timeline = buildFilmTimeline(_film(meters: 100000, secondLat: 16.9));
    final move = timeline.segments[1];
    double zoomAt(double f) => timeline.frameAt(move.start + move.duration * f).zoom;
    expect(zoomAt(0), closeTo(filmStopZoom, 1e-6));
    expect(zoomAt(0.5), lessThan(filmStopZoom - 3));
    expect(zoomAt(0.5), greaterThanOrEqualTo(5));
    expect(zoomAt(0.999999), closeTo(filmStopZoom, 1e-3));
    // Tốc độ trôi trung bình ở mức phóng giữa đoạn không quá 260dp mỗi giây.
    final worldPart = (0.9 / 360) / math.cos(16.45 * math.pi / 180);
    expect(worldPart * 512 * math.pow(2, zoomAt(0.5)) / move.duration, lessThanOrEqualTo(261));
  });

  test('phim rỗng thì không có đoạn nào', () {
    expect(buildFilmTimeline(const RecapFilm(days: [])).segments, isEmpty);
  });
}
