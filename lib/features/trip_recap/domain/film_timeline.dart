import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import '../../../core/map/map_types.dart';
import '../../../core/map/map_viewport.dart';
import 'recap_film.dart';

/// Mức phóng khi La Cà đứng ở một nơi.
const double filmStopZoom = 15;
const double _minZoom = 5;

const double _staySeconds = 1.4;
const double _dayChangeSeconds = 1.2;
const double _minMoveSeconds = 1.6;
const double _maxMoveSeconds = 3.2;
const double _metersPerSecond = 2500;

/// Nền trôi nhanh hơn mức này (dp mỗi giây, trung bình cả đoạn) thì người xem không theo kịp.
const double _maxPan = 260;

/// Phần đầu và cuối đoạn đi dành cho thu, phóng camera.
const double _zoomEase = 0.2;

/// Chặng không có thời gian: chạy đồng hồ theo số phút tạm này (TASK-043 §11 A2).
const int _fallbackMinutes = 20;

enum FilmSegmentKind { stay, move, dayChange }

/// Một nơi kèm ngày của nó.
class FilmStop {
  const FilmStop({required this.stop, required this.day});

  final RecapStop stop;
  final RecapDay day;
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
}

/// Trạng thái phim tại một thời điểm.
class FilmFrame {
  const FilmFrame({
    required this.index,
    required this.kind,
    required this.position,
    required this.zoom,
    required this.stop,
    required this.progress,
    this.move,
    this.nextDayNumber,
    this.clockMinutes,
  });

  final int index;
  final FilmSegmentKind kind;
  final MapLatLng position;
  final double zoom;

  /// Nơi hiện trên thẻ: nơi đang đứng, hoặc nơi đang tới.
  final FilmStop stop;

  /// Phần quãng đường của đoạn đã đi, đã làm mượt, từ 0 tới 1.
  final double progress;
  final RecapMove? move;

  /// Ngày sắp sang, chỉ có ở đoạn [FilmSegmentKind.dayChange].
  final int? nextDayNumber;

  /// Phút trong ngày; `null` khi lịch không có giờ.
  final int? clockMinutes;

  int get dayNumber => stop.day.dayNumber;
}

class FilmTimeline {
  const FilmTimeline({
    required this.stops,
    required this.segments,
    required this.total,
    this.clockFollowsSchedule = false,
  });

  final List<FilmStop> stops;
  final List<FilmSegment> segments;

  /// Độ dài phim, giây.
  final double total;

  /// Xem [RecapFilm.clockFollowsSchedule].
  final bool clockFollowsSchedule;

  /// Phim phải có ít nhất một đoạn. Thời điểm ngoài phim bị kéo về đầu hoặc cuối.
  FilmFrame frameAt(double t) {
    final at = t.clamp(0.0, total);
    var index = segments.indexWhere((s) => at < s.start + s.duration);
    if (index < 0) index = segments.length - 1;
    final s = segments[index];
    final f = ((at - s.start) / s.duration).clamp(0.0, 1.0);
    switch (s.kind) {
      case FilmSegmentKind.stay:
        return FilmFrame(
          index: index,
          kind: s.kind,
          position: s.from.stop.position,
          zoom: filmStopZoom,
          stop: s.from,
          progress: 1,
          clockMinutes: _minutes(s.from.stop.startTime),
        );
      case FilmSegmentKind.move:
        final progress = _easeInOut(f);
        final depart = _minutes(s.from.stop.endTime) ?? _minutes(s.from.stop.startTime);
        final edge = _easeInOut(math.min(1, math.min(f, 1 - f) / _zoomEase));
        return FilmFrame(
          index: index,
          kind: s.kind,
          position: s._walk!.at(progress),
          zoom: lerpDouble(filmStopZoom, s.zoom, edge)!,
          stop: s.to,
          progress: progress,
          move: s.move,
          clockMinutes: depart == null
              ? null
              : (depart + (f * _travelMinutes(s, depart)).round()) % (24 * 60),
        );
      case FilmSegmentKind.dayChange:
        final stop = f > 0.5 ? s.to : s.from;
        // Thu còn 55% ở giữa đoạn rồi phóng lại; đổi chỗ đúng lúc nhỏ nhất, dưới chữ "Ngày {n}".
        final scale = 0.55 + (f - 0.5).abs() * 0.9;
        return FilmFrame(
          index: index,
          kind: s.kind,
          position: stop.stop.position,
          zoom: filmStopZoom + math.log(scale) / math.ln2,
          stop: stop,
          progress: f,
          nextDayNumber: s.to.day.dayNumber,
          clockMinutes: _minutes(stop.stop.startTime),
        );
    }
  }

  /// Số phút đồng hồ chạy trong một đoạn đi. Theo lịch thì tới đúng giờ bắt đầu nơi sau; giờ đó thiếu hoặc sớm hơn giờ
  /// rời đi thì đồng hồ đứng yên, không chạy lùi.
  int _travelMinutes(FilmSegment s, int depart) {
    if (!clockFollowsSchedule) return s.move?.minutes ?? _fallbackMinutes;
    return math.max(0, (_minutes(s.to.stop.startTime) ?? depart) - depart);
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

  for (final day in film.days) {
    if (dayNumber != null && day.dayNumber != dayNumber) continue;
    for (var i = 0; i < day.stops.length; i++) {
      final stop = FilmStop(stop: day.stops[i], day: day);
      if (i > 0) {
        add(_moveSegment(stops.last, stop, day.moves[i - 1], at));
      } else if (stops.isNotEmpty) {
        add(
          FilmSegment._(
            kind: FilmSegmentKind.dayChange,
            from: stops.last,
            to: stop,
            start: at,
            duration: _dayChangeSeconds,
          ),
        );
      }
      stops.add(stop);
      add(FilmSegment._(kind: FilmSegmentKind.stay, from: stop, to: stop, start: at, duration: _staySeconds));
    }
  }
  return FilmTimeline(
    stops: stops,
    segments: segments,
    total: at,
    clockFollowsSchedule: film.clockFollowsSchedule,
  );
}

FilmSegment _moveSegment(FilmStop from, FilmStop to, RecapMove move, double start) {
  final path = move.path;
  final route = path == null || path.length < 2 ? null : path;
  final walk = _Walk(from.stop.position, route ?? const [], to.stop.position);
  final meters = move.meters?.toDouble() ?? _length(route ?? [from.stop.position, to.stop.position]);
  final duration = (meters / _metersPerSecond).clamp(_minMoveSeconds, _maxMoveSeconds);
  final zoom = walk.length == 0
      ? filmStopZoom
      : (math.log(_maxPan * duration / (walk.length * MapViewport.tileSize)) / math.ln2).clamp(_minZoom, filmStopZoom);
  return FilmSegment._(
    kind: FilmSegmentKind.move,
    from: from,
    to: to,
    start: start,
    duration: duration,
    move: move,
    route: route,
    zoom: zoom,
    walk: walk,
  );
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

int? _minutes(String? time) {
  final parts = time?.split(':');
  if (parts == null || parts.length < 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  return hour == null || minute == null ? null : hour * 60 + minute;
}
