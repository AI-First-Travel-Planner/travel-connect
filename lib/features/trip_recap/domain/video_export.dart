import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

import '../../../core/map/map_viewport.dart';
import '../../../core/utils/format.dart';
import 'film_timeline.dart';

enum FilmSpeed {
  slow(0.6),
  normal(1),
  fast(1.6);

  const FilmSpeed(this.factor);

  final double factor;
}

/// Khung hình của video, kích thước theo dp; điểm ảnh gấp [videoPixelRatio] lần.
enum VideoShape {
  portrait(Size(360, 640)),
  square(Size(360, 360));

  const VideoShape(this.size);

  final Size size;

  /// Vùng bản đồ chụp làm nền: rộng gấp rưỡi khung hình để một ảnh dùng được cho nhiều khung.
  Size get mapSize => size * 1.5;
}

const double videoPixelRatio = 2;
const int videoFps = 24;

/// Thông số một lượt xuất.
class VideoSpec {
  const VideoSpec({required this.shape, required this.speed, required this.filmSeconds});

  final VideoShape shape;
  final FilmSpeed speed;

  /// Độ dài phim ở tốc độ Vừa.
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

/// Camera của khung thứ [index].
MapViewport frameViewport(FilmTimeline timeline, VideoSpec spec, int index) {
  final frame = timeline.frameAt(spec.filmTimeOf(index));
  return MapViewport(center: frame.position, zoom: frame.zoom, size: spec.shape.size);
}

/// Chỗ đặt ảnh nền [backdrop] trong khung [frame].
Rect backdropRect(MapViewport backdrop, MapViewport frame) {
  final scale = math.pow(2, frame.zoom - backdrop.zoom).toDouble();
  return Rect.fromCenter(
    center: frame.project(backdrop.center),
    width: backdrop.size.width * scale,
    height: backdrop.size.height * scale,
  );
}

/// Ảnh nền [backdrop] có phủ kín khung [frame] mà không bị phóng, thu quá nửa mức không.
bool covers(MapViewport backdrop, MapViewport frame) {
  if ((frame.zoom - backdrop.zoom).abs() > 0.5) return false;
  final rect = backdropRect(backdrop, frame);
  // Ảnh lớn hơn khung nên hai góc nằm trong là đủ; nới một chút cho sai số số thực.
  return rect.inflate(0.01).contains(Offset.zero) &&
      rect.inflate(0.01).contains(Offset(frame.size.width, frame.size.height));
}

/// Nhìn trước tối đa chừng này khung khi chọn chỗ chụp nền.
const int _lookAhead = 48;

/// Nền cho khung [index]: giữ [current] nếu còn phủ kín, không thì chọn chỗ chụp mới xa nhất phía trước mà vẫn phủ
/// được mọi khung từ [index] tới đó.
MapViewport backdropFor(FilmTimeline timeline, VideoSpec spec, int index, MapViewport? current) {
  final frame = frameViewport(timeline, spec, index);
  if (current != null && covers(current, frame)) return current;
  MapViewport around(MapViewport v) => MapViewport(center: v.center, zoom: v.zoom, size: spec.shape.mapSize);
  final passed = [frame];
  var best = around(frame);
  final last = math.min(index + _lookAhead, spec.frameCount - 1);
  for (var i = index + 1; i <= last; i++) {
    final ahead = frameViewport(timeline, spec, i);
    final candidate = around(ahead);
    passed.add(ahead);
    if (!passed.every((f) => covers(candidate, f))) break;
    best = candidate;
  }
  return best;
}
