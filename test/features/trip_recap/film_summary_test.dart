// TASK-224 · TC-T224-1 → 5: bìa, thẻ kết trên dòng thời gian; dòng ngày, ba số, tên người dùng.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/features/trip_recap/domain/film_summary.dart';
import 'package:travel_connect/features/trip_recap/domain/film_timeline.dart';
import 'package:travel_connect/features/trip_recap/domain/recap_film.dart';

RecapStop _stop(int i) =>
    RecapStop(activityId: '$i', order: i, name: 'Nơi $i', position: MapLatLng(16 + i * 0.01, 108.2));

RecapMove _move(int from, int? meters) => RecapMove(fromActivityId: '$from', toActivityId: '${from + 1}', meters: meters);

/// Ngày 1 bốn nơi, ngày 2 một nơi.
RecapFilm _five([List<int?> meters = const [3943, 6836, 4494]]) => RecapFilm(
  days: [
    RecapDay(
      dayNumber: 1,
      stops: [for (var i = 1; i <= 4; i++) _stop(i)],
      moves: [for (final (i, m) in meters.indexed) _move(i + 1, m)],
    ),
    RecapDay(dayNumber: 2, stops: [_stop(5)], moves: const []),
  ],
);

String _days(int n) => '$n ngày';

void main() {
  test('TC-T224-1 · hai ngày, chặng 5.000 m: bìa 3 giây đầu, thẻ kết 3,8 giây cuối', () {
    final timeline = buildFilmTimeline(
      RecapFilm(
        days: [
          RecapDay(dayNumber: 1, stops: [_stop(1), _stop(2)], moves: [_move(1, 5000)]),
          RecapDay(dayNumber: 2, stops: [_stop(3)], moves: const []),
        ],
      ),
    );
    expect((timeline.segments.first.kind, timeline.segments.first.duration), (FilmSegmentKind.cover, 3.0));
    expect((timeline.segments.last.kind, timeline.segments.last.duration), (FilmSegmentKind.end, 3.8));
    expect(timeline.total, closeTo(18.08, 0.01));
  });

  test('TC-T224-2 · phim một nơi có bìa, đứng, thẻ kết; phim rỗng không có đoạn nào', () {
    final one = buildFilmTimeline(RecapFilm(days: [RecapDay(dayNumber: 1, stops: [_stop(1)], moves: const [])]));
    expect(
      [for (final s in one.segments) s.kind],
      [FilmSegmentKind.cover, FilmSegmentKind.stay, FilmSegmentKind.end],
    );
    expect(buildFilmTimeline(const RecapFilm(days: [])).segments, isEmpty);
  });

  test('TC-T224-3 · dòng ngày', () {
    expect(filmDateLine('2027-01-02', '2027-01-03', 2, _days), '2 thg 1 – 3 thg 1, 2027 · 2 ngày');
    expect(filmDateLine('2027-01-02', '2027-01-02', 1, _days), '2 thg 1, 2027 · 1 ngày');
    expect(filmDateLine('2026-12-31', '2027-01-02', 3, _days), '31 thg 12, 2026 – 2 thg 1, 2027 · 3 ngày');
    expect(filmDateLine('2027-01-02', null, 2, _days), '2 ngày');
  });

  test('TC-T224-4 · ba số: cả chuyến, thiếu quãng đường, chỉ ngày 2', () {
    final all = filmTotals(_five(), calendarDays: 2);
    expect((all.days, all.places, all.kilometers), (2, 5, '15.3'));
    expect(filmTotals(_five([3943, null, 4494]), calendarDays: 2).kilometers, isNull);
    final second = filmTotals(_five(), dayNumber: 2, calendarDays: 2);
    expect((second.days, second.places, second.kilometers), (1, 1, '0.0'));
  });

  test('TC-T224-5 · tên: có tên người dùng, chỉ có tên hiển thị, không có gì', () {
    expect(filmViewerName(username: 'minhanh', displayName: 'Minh Anh'), '@minhanh');
    expect(filmViewerName(displayName: 'Minh Anh'), 'Minh Anh');
    expect(filmViewerName(), isNull);
  });

  test('tên chuyến: tên đã đặt, không có thì các điểm đến theo thứ tự', () {
    TripSummary trip(String? title) => TripSummary(
      id: 't',
      title: title,
      destinations: const [
        TripDestinationRef(destinationId: 'b', name: 'Đà Lạt', order: 2),
        TripDestinationRef(destinationId: 'a', name: 'Vũng Tàu', order: 1),
      ],
      membership: const TripMembership(status: MembershipStatus.active),
    );
    expect(filmTripTitle(trip('Cuối tuần')), 'Cuối tuần');
    expect(filmTripTitle(trip(null)), 'Vũng Tàu, Đà Lạt');
  });
}
