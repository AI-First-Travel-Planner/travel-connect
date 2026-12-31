import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import '../../../core/map/map_viewport.dart';
import '../../../core/utils/format.dart';
import 'film_timeline.dart';

enum FilmSpeed {
  slow(0.5),
  normal(1),
  fast(1.5);

  const FilmSpeed(this.factor);

  final double factor;
}

/// Khung hình của video, kích thước theo dp; điểm ảnh gấp [videoPixelRatio] lần.
enum VideoShape {
  portrait(Size(360, 640)),
  square(Size(360, 360));

  const VideoShape(this.size);

  final Size size;

  /// Vùng bản đồ chụp làm nền, rộng hơn khung hình để một ảnh dùng được cho nhiều khung.
  Size get mapSize => const Size(640, 640);
}

const double videoPixelRatio = 2;
const int videoFps = 24;

/// Thông số một lượt xuất.
class VideoSpec {
  const VideoSpec({required this.shape, required this.speed, required this.filmSeconds});

  final VideoShape shape;
  final FilmSpeed speed;

  /// Độ dài phim ở tốc độ 1x.
  final double filmSeconds;

  int get width => (shape.size.width * videoPixelRatio).round();
  int get height => (shape.size.height * videoPixelRatio).round();

  /// Độ dài video.
  double get seconds => filmSeconds / speed.factor;

  /// Trừ một phần rất nhỏ để sai số số thực không sinh thêm một khung.
  int get frameCount => (seconds * videoFps - 1e-6).ceil();

  /// Thời điểm trong phim của khung thứ [index].
  double filmTimeOf(int index) => math.min(index / videoFps * speed.factor, filmSeconds);
}

/// `Nhin-lai-Da-Lat.mp4`: bỏ dấu, giữ chữ hoa, mọi ký tự khác chữ và số thành gạch nối.
String videoFileName(String? city) {
  final plain = StringBuffer();
  for (final ch in (city ?? '').split('')) {
    final low = bare(ch);
    plain.write(ch == ch.toLowerCase() ? low : low.toUpperCase());
  }
  final slug = plain
      .toString()
      .replaceAll(RegExp('[\u0300-\u036f]'), '')
      .replaceAll(RegExp('[^A-Za-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
  return slug.isEmpty ? 'Nhin-lai.mp4' : 'Nhin-lai-$slug.mp4';
}

/// Ảnh nền chụp lùi ra chừng này mức phóng so với khung.
const double captureZoomOut = 0.4;

/// Ảnh chụp cho một khung dùng lại được cho khung lệch không quá chừng này mức phóng, chừng này độ.
const double _maxZoomGap = 0.5;
const double _maxTurn = 15;

/// Khung cần nền kiểu sáng, kiểu tối; đang chuyển sáng tối thì cần cả hai.
bool usesLightMap(double darkness) => darkness < 0.999;
bool usesDarkMap(double darkness) => darkness > 0.001;

/// Khung nhìn của khung thứ [index].
MapViewport frameViewport(FilmTimeline timeline, VideoSpec spec, int index) =>
    MapViewport.of(filmCamera(timeline.frameAt(spec.filmTimeOf(index)), spec.shape.size), spec.shape.size);

/// Từ điểm trên ảnh chụp ở [backdrop] sang điểm trên khung [frame]: cùng một mặt đất nhìn từ hai camera.
Homography backdropTransform(MapViewport backdrop, MapViewport frame) {
  final scale = math.pow(2, frame.zoom - backdrop.zoom).toDouble();
  final offset = frame.ground(backdrop.center);
  return frame.homography *
      Homography([scale, 0, offset.dx, 0, scale, offset.dy, 0, 0, 1]) *
      backdrop.homography.inverse;
}

/// Phần ảnh chụp còn ở trước mắt của khung, theo dp của ảnh. Phần còn lại phải cắt trước khi vẽ.
List<Offset> backdropClip(MapViewport backdrop, MapViewport frame) {
  final transform = backdropTransform(backdrop, frame);
  final Size(:width, :height) = backdrop.size;
  final corners = [Offset.zero, Offset(width, 0), Offset(width, height), Offset(0, height)];
  final kept = <Offset>[];
  for (var i = 0; i < corners.length; i++) {
    final a = corners[i];
    final b = corners[(i + 1) % corners.length];
    final wa = transform.weightAt(a) - MapViewport.minWeight;
    final wb = transform.weightAt(b) - MapViewport.minWeight;
    if (wa >= 0) kept.add(a);
    if ((wa >= 0) != (wb >= 0)) kept.add(Offset.lerp(a, b, wa / (wa - wb))!);
  }
  return kept;
}

/// Ảnh nền [backdrop] có dùng được cho khung [frame] không: cùng độ nghiêng, không lệch quá mức phóng và hướng so với
/// khung mà ảnh được chụp cho, và phủ kín bốn góc khung.
bool covers(MapViewport backdrop, MapViewport frame) {
  if (backdrop.pitch != frame.pitch) return false;
  if ((frame.zoom - backdrop.zoom - captureZoomOut).abs() > _maxZoomGap) return false;
  if (((frame.bearing - backdrop.bearing + 540) % 360 - 180).abs() > _maxTurn) return false;
  final back = backdropTransform(backdrop, frame).inverse;
  // Nới một chút cho sai số số thực.
  final area = (Offset.zero & backdrop.size).inflate(0.01);
  final Size(:width, :height) = frame.size;
  return [Offset.zero, Offset(width, 0), Offset(0, height), Offset(width, height)].every((corner) {
    final at = back.map(corner);
    return at != null && area.contains(at);
  });
}

/// Nhìn trước tối đa chừng này khung khi chọn chỗ chụp nền.
const int _lookAhead = 48;

/// Nền cho khung [index]: giữ [current] nếu còn dùng được, không thì chọn khung xa nhất phía trước mà ảnh chụp cho nó
/// vẫn phủ được mọi khung từ [index] tới đó. Ảnh nhắm vào La Cà để phủ đều trước, sau và hai bên khi camera xoay.
MapViewport backdropFor(FilmTimeline timeline, VideoSpec spec, int index, MapViewport? current) {
  final frame = frameViewport(timeline, spec, index);
  if (current != null && covers(current, frame)) return current;
  MapViewport shotFor(int i) {
    final film = timeline.frameAt(spec.filmTimeOf(i));
    // Thẻ kết nhìn thẳng xuống cả chuyến: chụp đúng camera đó, không dùng ảnh nghiêng theo La Cà.
    if (film.kind == FilmSegmentKind.end) {
      final camera = filmCamera(film, spec.shape.size);
      return MapViewport(center: camera.center, zoom: camera.zoom - captureZoomOut, size: spec.shape.mapSize);
    }
    return MapViewport(
      center: film.position,
      zoom: film.zoom - captureZoomOut,
      size: spec.shape.mapSize,
      pitch: filmPitch,
      bearing: film.heading % 360,
    );
  }

  final passed = [frame];
  var best = shotFor(index);
  final last = math.min(index + _lookAhead, spec.frameCount - 1);
  for (var i = index + 1; i <= last; i++) {
    final candidate = shotFor(i);
    passed.add(frameViewport(timeline, spec, i));
    if (!passed.every((f) => covers(candidate, f))) break;
    best = candidate;
  }
  return best;
}
