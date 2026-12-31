import 'dart:math' as math;
import 'dart:ui' show Offset, Size, lerpDouble;

import '../../../core/map/map_types.dart';
import '../../../core/map/map_viewport.dart';
import '../../../core/models/models.dart';
import 'recap_film.dart';

/// Mức phóng khi La Cà đứng ở một nơi.
const double filmStopZoom = 15.5;

/// Độ nghiêng của camera phim, độ. SDK bản đồ trên Android giới hạn ở mức này.
const double filmPitch = 60;
const double _minZoom = 5;

const double _coverSeconds = 3;
const double _endSeconds = 3.8;
const double _staySeconds = 2.3;
const double _dayChangeSeconds = 1.6;
const double _minMoveSeconds = 2.2;
const double _maxMoveSeconds = 3.6;
const double _metersPerSecond = 1800;

/// Nền trôi nhanh hơn mức này (dp mỗi giây, trung bình cả đoạn) thì người xem không theo kịp.
const double _maxPan = 420;

/// Phần đầu và cuối đoạn đi dành cho thu, phóng camera.
const double _zoomEase = 0.35;

/// Ở nơi đầu và nơi cuối ngày camera xoay chừng này độ, để không đứng yên.
const double _edgeTurn = 20;

/// Hướng đi lấy ở chừng này mẫu mỗi đoạn, mỗi mẫu nhìn từ sau La Cà một chút tới phía trước, rồi làm mượt.
const int _headingSamples = 80;
const double _lookBehind = 0.05;
const double _lookAhead = 0.13;
const int _smoothing = 12;

/// Tuyến ngoặt gấp (đường đèo) cũng không xoay nhanh hơn mức này, độ mỗi giây.
const double _maxTurnPerSecond = 180;

/// Đồng hồ phim nhảy giờ lúc đổi đoạn; sáng tối vẫn đổi dần trong chừng này giây.
const double _lightFade = 1;

/// Chặng không có thời gian: chạy đồng hồ theo số phút tạm này (TASK-043 §11 A2).
const int _fallbackMinutes = 20;

/// Bìa mờ dần sang bản đồ trong chừng này giây cuối.
const double _coverFade = 0.6;

/// Khung tối đi ở cuối nơi cuối, rồi sáng lại đầu thẻ kết, để đổi camera không bị thấy.
const double _fadeOut = 0.35;

/// Thẻ kết: mức phóng cao nhất, mức phóng khi chỉ có một chỗ, và lề quanh vùng đặt ghim.
const double _overviewMaxZoom = 15;
const double _overviewSingleZoom = 13;
const double _overviewSide = 32;
const double _overviewGap = 16;

enum FilmSegmentKind { cover, stay, move, dayChange, end }

/// Một nơi kèm ngày của nó.
class FilmStop {
  const FilmStop({required this.stop, required this.day, this.onBike = false});

  final RecapStop stop;
  final RecapDay day;

  /// Đứng ở nơi này La Cà còn ngồi trên xe máy: chặng tới đây (nơi đầu ngày: chặng đi tiếp) đi bằng xe máy.
  final bool onBike;
}

class FilmSegment {
  FilmSegment._({
    required this.kind,
    required this.from,
    required this.to,
    required this.start,
    required this.duration,
    this.move,
    this.route,
    this.zoom = filmStopZoom,
    this._walk,
    this._headings = const [0, 0],
  });

  final FilmSegmentKind kind;
  final FilmStop from;
  final FilmStop to;

  /// Giây.
  final double start;
  final double duration;
  final RecapMove? move;

  /// Tuyến để vẽ; `null` thì không vẽ gì.
  final List<MapLatLng>? route;

  /// Mức phóng ở giữa đoạn.
  final double zoom;
  final _Walk? _walk;

  /// Hướng camera trải đều theo đoạn: đoạn đi là mẫu theo quãng đường, đoạn khác là hướng đầu và cuối. Độ, không
  /// gói về 0 tới 360 để nội suy không quay ngược.
  final List<double> _headings;

  double _headingAt(double f) {
    final x = f * (_headings.length - 1);
    final i = math.min(x.floor(), _headings.length - 2);
    return lerpDouble(_headings[i], _headings[i + 1], x - i)!;
  }
}

/// Trạng thái phim tại một thời điểm.
class FilmFrame {
  const FilmFrame({
    required this.index,
    required this.kind,
    required this.time,
    required this.position,
    required this.zoom,
    required this.heading,
    required this.darkness,
    required this.onBike,
    required this.stop,
    required this.progress,
    this.move,
    this.nextDayNumber,
    this.clockMinutes,
    this.elapsed = 0,
    this.coverOpacity = 0,
    this.fade = 0,
    this.overview = const [],
  });

  final int index;
  final FilmSegmentKind kind;

  /// Thời điểm trong phim, giây.
  final double time;
  final MapLatLng position;
  final double zoom;

  /// Hướng camera, độ theo chiều kim đồng hồ từ bắc.
  final double heading;

  /// 0 là ban ngày, 1 là tối hẳn.
  final double darkness;

  /// La Cà đang ngồi xe máy.
  final bool onBike;

  /// Nơi hiện trên thẻ: nơi đang đứng, hoặc nơi đang tới.
  final FilmStop stop;

  /// Phần quãng đường của đoạn đã đi, đã làm mượt, từ 0 tới 1.
  final double progress;
  final RecapMove? move;

  /// Ngày sắp sang, chỉ có ở đoạn [FilmSegmentKind.dayChange].
  final int? nextDayNumber;

  /// Phút trong ngày; `null` khi lịch không có giờ.
  final int? clockMinutes;

  /// Giây kể từ đầu đoạn.
  final double elapsed;

  /// Độ đục của bìa: 1 là che kín, 0 là không có bìa.
  final double coverOpacity;

  /// Lớp tối quanh chỗ chuyển sang thẻ kết.
  final double fade;

  /// Mọi ghim và tuyến trong phạm vi phim, chỉ có ở thẻ kết.
  final List<MapLatLng> overview;

  int get dayNumber => stop.day.dayNumber;

  /// Độ kín của lớp tối lúc sang ngày: kín hẳn ở giữa đoạn, đúng lúc đổi sang nơi của ngày mới.
  double get veil =>
      kind == FilmSegmentKind.dayChange ? 1 - _smooth(((progress - 0.5).abs() - 0.02) / 0.28) : fade;
}

class FilmTimeline {
  FilmTimeline({
    required this.stops,
    required this.segments,
    required this.total,
    this.clockFollowsSchedule = false,
  });

  final List<FilmStop> stops;
  final List<FilmSegment> segments;

  /// Độ dài phim, giây.
  final double total;

  /// Thời điểm cần gắn bản đồ kiểu tối trên màn: từ đầu khi trước thẻ kết có khung lúc tối, còn không thì khi tới nơi
  /// cuối, vì thẻ kết luôn dùng kiểu tối. Lấy mẫu đúng nhịp khung của video.
  late final double darkMapAt = () {
    final end = segments.last.start;
    for (var i = 0; i / 24 < end; i++) {
      if (frameAt(i / 24).darkness > 0.001) return 0.0;
    }
    return segments.lastWhere((s) => s.kind == FilmSegmentKind.stay).start;
  }();

  late final List<MapLatLng> _overview = [
    for (final stop in stops) stop.stop.position,
    for (final segment in segments) ...?segment.route,
  ];

  /// Xem [RecapFilm.clockFollowsSchedule].
  final bool clockFollowsSchedule;

  /// Phim phải có ít nhất một đoạn. Thời điểm ngoài phim bị kéo về đầu hoặc cuối.
  FilmFrame frameAt(double t) {
    final at = t.clamp(0.0, total);
    var index = segments.indexWhere((s) => at < s.start + s.duration);
    if (index < 0) index = segments.length - 1;
    final s = segments[index];
    final elapsed = at - s.start;
    final f = (elapsed / s.duration).clamp(0.0, 1.0);
    switch (s.kind) {
      case FilmSegmentKind.cover:
        final clock = _minutes(s.from.stop.startTime);
        return FilmFrame(
          index: index,
          kind: s.kind,
          time: at,
          position: s.from.stop.position,
          zoom: filmStopZoom,
          heading: s._headings.first,
          darkness: filmDarkness(clock),
          onBike: s.from.onBike,
          stop: s.from,
          progress: 0,
          clockMinutes: clock,
          elapsed: elapsed,
          coverOpacity: 1 - _smooth((elapsed - (s.duration - _coverFade)) / _coverFade),
        );
      case FilmSegmentKind.end:
        return FilmFrame(
          index: index,
          kind: s.kind,
          time: at,
          position: s.from.stop.position,
          zoom: filmStopZoom,
          heading: 0,
          darkness: 1,
          onBike: s.from.onBike,
          stop: s.from,
          progress: 1,
          clockMinutes: _minutes(s.from.stop.startTime),
          elapsed: elapsed,
          fade: 1 - _smooth((elapsed - 0.05) / 0.5),
          overview: _overview,
        );
      case FilmSegmentKind.stay:
        final clock = _minutes(s.from.stop.startTime);
        return FilmFrame(
          index: index,
          kind: s.kind,
          time: at,
          position: s.from.stop.position,
          zoom: filmStopZoom,
          heading: s._headingAt(_easeInOut(f)),
          darkness: _darkness(index, elapsed, clock),
          onBike: s.from.onBike,
          stop: s.from,
          progress: 1,
          clockMinutes: clock,
          elapsed: elapsed,
          fade: segments.elementAtOrNull(index + 1)?.kind == FilmSegmentKind.end
              ? _smooth((elapsed - (s.duration - _fadeOut)) / _fadeOut)
              : 0,
        );
      case FilmSegmentKind.move:
        final progress = _easeInOut(f);
        final clock = _moveClock(s, f);
        final edge = _easeInOut(math.min(1, math.min(f, 1 - f) / _zoomEase));
        return FilmFrame(
          index: index,
          kind: s.kind,
          time: at,
          position: s._walk!.at(progress),
          zoom: lerpDouble(filmStopZoom, s.zoom, edge)!,
          heading: s._headingAt(progress),
          darkness: _darkness(index, elapsed, clock),
          onBike: s.move?.mode == StopTravel.motorbike,
          stop: s.to,
          progress: progress,
          move: s.move,
          clockMinutes: clock,
          elapsed: elapsed,
        );
      case FilmSegmentKind.dayChange:
        // Đổi nơi ở giữa đoạn, lúc lớp tối kín hẳn.
        final next = f > 0.5;
        final stop = next ? s.to : s.from;
        final clock = _minutes(stop.stop.startTime);
        return FilmFrame(
          index: index,
          kind: s.kind,
          time: at,
          position: stop.stop.position,
          zoom: filmStopZoom,
          heading: next ? s._headings.last : s._headings.first,
          darkness: filmDarkness(clock),
          onBike: stop.onBike,
          stop: stop,
          progress: f,
          nextDayNumber: s.to.day.dayNumber,
          clockMinutes: clock,
          elapsed: elapsed,
        );
    }
  }

  /// Độ tối theo đồng hồ [clock], đổi dần từ độ tối lúc hết đoạn trước.
  double _darkness(int index, double elapsed, int? clock) {
    final s = segments[index];
    final from = switch (s.kind) {
      FilmSegmentKind.move => filmDarkness(_minutes(s.from.stop.startTime)),
      FilmSegmentKind.stay when index > 0 && segments[index - 1].kind == FilmSegmentKind.move => filmDarkness(
        _moveClock(segments[index - 1], 1),
      ),
      _ => null,
    };
    final target = filmDarkness(clock);
    return from == null ? target : lerpDouble(from, target, _smooth(elapsed / _lightFade))!;
  }

  /// Đồng hồ khi đã đi tỉ lệ [f] của đoạn. Chuyến của mình chạy theo thời gian đi của chặng; theo lịch thì tới đúng giờ
  /// bắt đầu nơi sau, giờ đó thiếu hoặc sớm hơn giờ rời đi thì đứng yên, không chạy lùi (TASK-221).
  int? _moveClock(FilmSegment s, double f) {
    final depart = _minutes(s.from.stop.endTime) ?? _minutes(s.from.stop.startTime);
    if (depart == null) return null;
    final minutes = clockFollowsSchedule
        ? math.max(0, (_minutes(s.to.stop.startTime) ?? depart) - depart)
        : s.move?.minutes ?? _fallbackMinutes;
    return (depart + (f * minutes).round()) % (24 * 60);
  }

  /// Phần tuyến của đoạn thứ [index] đã đi tại [frame]. Rỗng khi chưa đi hoặc đoạn không có tuyến.
  List<MapLatLng> traveled(int index, FilmFrame frame) {
    final segment = segments[index];
    final route = segment.route;
    if (route == null || index > frame.index) return const [];
    if (index < frame.index) return route;
    return segment._walk!.routeUntil(frame.progress);
  }
}

/// Dựng dòng thời gian (TASK-043 FR-T043-2). [dayNumber] khác `null` thì chỉ lấy ngày đó.
FilmTimeline buildFilmTimeline(RecapFilm film, {int? dayNumber}) {
  final stops = <FilmStop>[];
  final segments = <FilmSegment>[];
  var at = 0.0;
  void add(FilmSegment segment) {
    segments.add(segment);
    at += segment.duration;
  }

  var headingOut = 0.0;
  for (final day in film.days) {
    if (dayNumber != null && day.dayNumber != dayNumber) continue;
    final dayStops = [
      for (var i = 0; i < day.stops.length; i++)
        FilmStop(stop: day.stops[i], day: day, onBike: _bikeAt(day.moves, i)),
    ];
    // Đoạn đi dựng trước: hướng ở mỗi nơi nối từ hướng tới sang hướng đi tiếp.
    final moves = <_Move>[];
    for (var i = 1; i < dayStops.length; i++) {
      moves.add(_Move(dayStops[i - 1], dayStops[i], day.moves[i - 1], moves.lastOrNull?.headings.last));
    }
    for (final (i, stop) in dayStops.indexed) {
      final headingIn = i > 0
          ? moves[i - 1].headings.last
          : moves.isEmpty
          ? 0.0
          : moves.first.headings.first - _edgeTurn;
      final leave = i < moves.length ? moves[i].headings.first : headingIn + _edgeTurn;
      if (stops.isEmpty) {
        add(
          FilmSegment._(
            kind: FilmSegmentKind.cover,
            from: stop,
            to: stop,
            start: at,
            duration: _coverSeconds,
            headings: [headingIn, headingIn],
          ),
        );
      }
      if (i > 0) {
        add(moves[i - 1].segment(at));
      } else if (stops.isNotEmpty) {
        add(
          FilmSegment._(
            kind: FilmSegmentKind.dayChange,
            from: stops.last,
            to: stop,
            start: at,
            duration: _dayChangeSeconds,
            headings: [headingOut, headingIn],
          ),
        );
      }
      stops.add(stop);
      add(
        FilmSegment._(
          kind: FilmSegmentKind.stay,
          from: stop,
          to: stop,
          start: at,
          duration: _staySeconds,
          headings: [headingIn, leave],
        ),
      );
      headingOut = leave;
    }
  }
  if (stops.isNotEmpty) {
    add(FilmSegment._(kind: FilmSegmentKind.end, from: stops.last, to: stops.last, start: at, duration: _endSeconds));
  }
  return FilmTimeline(
    stops: stops,
    segments: segments,
    total: at,
    clockFollowsSchedule: film.clockFollowsSchedule,
  );
}

bool _bikeAt(List<RecapMove> moves, int stop) {
  if (moves.isEmpty) return false;
  return moves[stop == 0 ? 0 : stop - 1].mode == StopTravel.motorbike;
}

/// Một đoạn đi đã tính xong, chỉ chờ biết thời điểm bắt đầu.
class _Move {
  factory _Move(FilmStop from, FilmStop to, RecapMove move, double? previousHeading) {
    final path = move.path;
    final route = path == null || path.length < 2 ? null : path;
    final walk = _Walk(from.stop.position, route ?? const [], to.stop.position);
    final meters = move.meters?.toDouble() ?? _length(route ?? [from.stop.position, to.stop.position]);
    final duration = (meters / _metersPerSecond).clamp(_minMoveSeconds, _maxMoveSeconds);
    final zoom = walk.length == 0
        ? filmStopZoom
        : (math.log(_maxPan * duration / (walk.length * MapViewport.tileSize)) / math.ln2).clamp(
            _minZoom,
            filmStopZoom,
          );
    return _Move._(from, to, move, route, walk, duration, zoom, _headings(walk, duration, previousHeading));
  }

  _Move._(this.from, this.to, this.move, this.route, this.walk, this.duration, this.zoom, this.headings);

  final FilmStop from;
  final FilmStop to;
  final RecapMove move;
  final List<MapLatLng>? route;
  final _Walk walk;
  final double duration;
  final double zoom;
  final List<double> headings;

  FilmSegment segment(double start) => FilmSegment._(
    kind: FilmSegmentKind.move,
    from: from,
    to: to,
    start: start,
    duration: duration,
    move: move,
    route: route,
    zoom: zoom,
    walk: walk,
    headings: headings,
  );
}

/// Góc [angle] viết lại cho gần [reference] nhất, để nội suy không quay quá nửa vòng.
double _near(double angle, double reference) => reference + ((angle - reference + 540) % 360 - 180);

/// Hướng đi dọc đoạn theo quãng đường: đã làm mượt, không nhảy qua mốc 360 và nối tiếp [previous] của đoạn trước.
List<double> _headings(_Walk walk, double duration, double? previous) {
  final raw = [
    for (var k = 0; k <= _headingSamples; k++)
      _bearing(walk.at(k / _headingSamples - _lookBehind), walk.at(k / _headingSamples + _lookAhead)),
  ];
  // Chỗ không có hướng (hai nơi trùng nhau) giữ hướng gần nhất.
  var known = raw.nonNulls.firstOrNull ?? previous ?? 0.0;
  final turning = [for (final angle in raw) known = angle == null ? known : _near(angle, known)];

  final smooth = [
    for (var k = 0; k <= _headingSamples; k++)
      [
            for (var j = -_smoothing; j <= _smoothing; j++)
              turning[(k + j).clamp(0, _headingSamples)] * (_smoothing + 1 - j.abs()),
          ].reduce((a, b) => a + b) /
          ((_smoothing + 1) * (_smoothing + 1)),
  ];

  // Lúc nhanh nhất (giữa đoạn) mỗi mẫu chiếm nửa thời gian trung bình. Chặn từ hai đầu rồi lấy giữa.
  final step = _maxTurnPerSecond * duration / (2 * _headingSamples);
  List<double> limit(Iterable<double> angles) {
    final result = [angles.first];
    for (final angle in angles.skip(1)) {
      result.add(angle.clamp(result.last - step, result.last + step));
    }
    return result;
  }

  final forward = limit(smooth);
  final backward = limit(smooth.reversed).reversed.toList();
  final result = [for (var k = 0; k <= _headingSamples; k++) (forward[k] + backward[k]) / 2];
  if (previous == null) return result;
  // Dời cả đoạn theo vòng tròn sau khi làm mượt, để chỗ nối với đoạn trước không quay quá nửa vòng.
  final turns = _near(result.first, previous) - result.first;
  return [for (final angle in result) angle + turns];
}

/// Hướng từ [from] tới [to] trên bản đồ, độ; `null` khi trùng chỗ.
double? _bearing(MapLatLng from, MapLatLng to) {
  final Offset d = MapViewport.world(to) - MapViewport.world(from);
  return d.distanceSquared < 1e-20 ? null : math.atan2(d.dx, -d.dy) * 180 / math.pi;
}

/// Đường La Cà đi: từ nơi này, dọc tuyến, tới nơi kia. Hai đoạn nối nơi với đầu tuyến chỉ để dời camera cho liền,
/// không thuộc tuyến nên không vẽ.
class _Walk {
  _Walk(MapLatLng from, List<MapLatLng> route, MapLatLng to) : _points = [from, ...route, to] {
    var sum = 0.0;
    var previous = MapViewport.world(_points.first);
    _until.add(0);
    for (final p in _points.skip(1)) {
      final here = MapViewport.world(p);
      sum += (here - previous).distance;
      _until.add(sum);
      previous = here;
    }
  }

  final List<MapLatLng> _points;

  /// Độ dài cộng dồn tới từng điểm, tính trên bản đồ thế giới rộng 1.
  final List<double> _until = [];

  double get length => _until.last;

  /// Chỉ số điểm cuối của đoạn chứa quãng đường [distance].
  int _segmentEnd(double distance) {
    var low = 1;
    var high = _points.length - 1;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (_until[mid] < distance) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }

  MapLatLng at(double fraction) {
    if (fraction <= 0) return _points.first;
    if (fraction >= 1) return _points.last;
    final distance = fraction * length;
    final end = _segmentEnd(distance);
    final part = _until[end] - _until[end - 1];
    final f = part == 0 ? 1.0 : (distance - _until[end - 1]) / part;
    final a = _points[end - 1];
    final b = _points[end];
    return MapLatLng(a.lat + (b.lat - a.lat) * f, a.lng + (b.lng - a.lng) * f);
  }

  List<MapLatLng> routeUntil(double fraction) {
    final lastRoute = _points.length - 2;
    final distance = fraction * length;
    if (fraction >= 1 || distance >= _until[lastRoute]) return _points.sublist(1, lastRoute + 1);
    if (distance <= _until[1]) return const [];
    return [..._points.sublist(1, _segmentEnd(distance)), at(fraction)];
  }
}

/// Độ dài đường gấp khúc theo mét (haversine).
double _length(List<MapLatLng> points) {
  const earthRadius = 6371000.0;
  const rad = math.pi / 180;
  var sum = 0.0;
  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1];
    final b = points[i];
    final sinLat = math.sin((b.lat - a.lat) * rad / 2);
    final sinLng = math.sin((b.lng - a.lng) * rad / 2);
    final h = sinLat * sinLat + math.cos(a.lat * rad) * math.cos(b.lat * rad) * sinLng * sinLng;
    sum += 2 * earthRadius * math.asin(math.min(1, math.sqrt(h)));
  }
  return sum;
}

double _easeInOut(double f) => f < 0.5 ? 2 * f * f : 1 - math.pow(-2 * f + 2, 2) / 2;

double _smooth(double x) {
  final t = x.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// Độ tối theo phút trong ngày (TASK-222 §6): tối dần 17:10 tới 18:10, sáng dần 05:50 tới 06:30. Không có giờ là ngày.
double filmDarkness(int? minutes) {
  if (minutes == null) return 0;
  const dawn = 5 * 60 + 50, morning = 6 * 60 + 30, dusk = 17 * 60 + 10, night = 18 * 60 + 10;
  if (minutes >= dusk) return _smooth((minutes - dusk) / (night - dusk));
  return 1 - _smooth((minutes - dawn) / (morning - dawn));
}

/// Chỗ La Cà theo chiều cao khung; khung vuông thấp hơn để chừa chỗ cho thẻ.
double filmFootRatio(Size size) => size.width == size.height ? 0.58 : 0.63;

/// Camera cho khung phim cỡ [size]: nghiêng [filmPitch], xoay theo hướng đi, tâm nằm trước La Cà một đoạn để La Cà ở
/// giữa chiều ngang và đúng [filmFootRatio] chiều cao.
MapCamera filmCamera(FilmFrame frame, Size size) {
  if (frame.kind == FilmSegmentKind.end) return _overviewCamera(frame.overview, size);
  var center = frame.position;
  if (!size.isEmpty) {
    final eye = MapViewport(center: center, zoom: frame.zoom, size: size).eyeDistance;
    final foot = (filmFootRatio(size) - 0.5) * size.height;
    const pitch = filmPitch * math.pi / 180;
    final ahead = foot * eye / (eye * math.cos(pitch) + foot * math.sin(pitch));
    final heading = frame.heading * math.pi / 180;
    center = MapViewport.latLng(
      MapViewport.world(center) +
          Offset(math.sin(heading), -math.cos(heading)) * (ahead / MapViewport.worldSize(frame.zoom)),
    );
  }
  return MapCamera(center: center, zoom: frame.zoom, pitch: filmPitch, bearing: frame.heading % 360);
}

/// Camera của thẻ kết: nhìn thẳng xuống, hướng bắc, mọi điểm của [points] nằm trong nửa trên khung vì thẻ ở nửa dưới.
MapCamera _overviewCamera(List<MapLatLng> points, Size size) {
  final world = [for (final p in points) MapViewport.world(p)];
  var low = world.first;
  var high = world.first;
  for (final p in world) {
    low = Offset(math.min(low.dx, p.dx), math.min(low.dy, p.dy));
    high = Offset(math.max(high.dx, p.dx), math.max(high.dy, p.dy));
  }
  var center = (low + high) / 2;
  final span = high - low;
  final top = math.max(24.0, size.height * 0.12);
  final bottom = size.height / 2 - _overviewGap;
  final width = math.max(1.0, size.width - 2 * _overviewSide);
  final height = math.max(1.0, bottom - top);
  var zoom = _overviewSingleZoom;
  if (span.distance > 1e-9) {
    double fit(double room, double length) =>
        length == 0 ? _overviewMaxZoom : math.log(room / (length * MapViewport.tileSize)) / math.ln2;
    zoom = math.min(fit(width, span.dx), fit(height, span.dy)).clamp(_minZoom, _overviewMaxZoom);
  }
  if (!size.isEmpty) center += Offset(0, (size.height / 2 - (top + bottom) / 2) / MapViewport.worldSize(zoom));
  return MapCamera(center: MapViewport.latLng(center), zoom: zoom);
}

int? _minutes(String? time) {
  final parts = time?.split(':');
  if (parts == null || parts.length < 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  return hour == null || minute == null ? null : hour * 60 + minute;
}
