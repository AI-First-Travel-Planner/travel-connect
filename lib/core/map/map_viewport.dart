import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'map_types.dart';

/// Phép đổi phối cảnh giữa hai mặt phẳng, ma trận 3×3 ghi theo hàng.
class Homography {
  const Homography(this._m);

  final List<double> _m;

  /// Mẫu số của phép chia phối cảnh tại [p]; từ 0 trở xuống là sau mắt.
  double weightAt(Offset p) => _m[6] * p.dx + _m[7] * p.dy + _m[8];

  /// `null` khi điểm ở sau mắt.
  Offset? map(Offset p) {
    final w = weightAt(p);
    if (w <= 0) return null;
    return Offset((_m[0] * p.dx + _m[1] * p.dy + _m[2]) / w, (_m[3] * p.dx + _m[4] * p.dy + _m[5]) / w);
  }

  /// Chiều ngược, chia đúng cho định thức để dấu của [weightAt] vẫn đúng.
  Homography get inverse {
    final [a, b, c, d, e, f, g, h, i] = _m;
    final x = e * i - f * h, y = f * g - d * i, z = d * h - e * g;
    final det = a * x + b * y + c * z;
    return Homography([
      for (final v in [x, c * h - b * i, b * f - c * e, y, a * i - c * g, c * d - a * f, z, b * g - a * h, a * e - b * d])
        v / det,
    ]);
  }

  /// `this` sau [other].
  Homography operator *(Homography other) => Homography([
    for (var r = 0; r < 3; r++)
      for (var c = 0; c < 3; c++)
        _m[r * 3] * other._m[c] + _m[r * 3 + 1] * other._m[c + 3] + _m[r * 3 + 2] * other._m[c + 6],
  ]);

  /// Ma trận 4×4 theo cột cho `Canvas.transform`.
  Float64List get canvasMatrix => Float64List.fromList([
    _m[0], _m[3], 0, _m[6], //
    _m[1], _m[4], 0, _m[7], //
    0, 0, 1, 0, //
    _m[2], _m[5], 0, _m[8],
  ]);
}

/// Khung nhìn bản đồ: đổi toạ độ sang dp mà không phải hỏi SDK. Cùng phép chiếu với SDK bản đồ: Web Mercator, cả thế
/// giới rộng 512dp ở mức phóng 0, góc nhìn dọc 36,87 độ nên mắt cách tâm 1,5 lần chiều cao khung.
class MapViewport {
  const MapViewport({required this.center, required this.zoom, required this.size, this.pitch = 0, this.bearing = 0});

  MapViewport.of(MapCamera camera, this.size)
    : center = camera.center,
      zoom = camera.zoom,
      pitch = camera.pitch,
      bearing = camera.bearing;

  final MapLatLng center;
  final double zoom;
  final Size size;

  /// Độ nghiêng, độ; 0 là nhìn thẳng xuống.
  final double pitch;

  /// Hướng nhìn, độ theo chiều kim đồng hồ từ bắc.
  final double bearing;

  static const double tileSize = 512;
  static const double _eyeRatio = 1.5;

  /// Gần mắt hơn mức này thì toạ độ trên màn phóng ra quá lớn: cắt tại đây, chỗ cắt luôn nằm ngoài khung.
  static const double minWeight = 0.1;

  double get eyeDistance => _eyeRatio * size.height;

  /// Vị trí trên bản đồ thế giới, mỗi chiều từ 0 tới 1. Trục dọc hướng xuống nam.
  static Offset world(MapLatLng p) {
    final sin = math.sin(p.lat * math.pi / 180);
    return Offset(p.lng / 360 + 0.5, 0.5 - math.log((1 + sin) / (1 - sin)) / (4 * math.pi));
  }

  /// Chiều ngược của [world].
  static MapLatLng latLng(Offset world) {
    final m = (0.5 - world.dy) * 2 * math.pi;
    final sinh = (math.exp(m) - math.exp(-m)) / 2;
    return MapLatLng(math.atan(sinh) * 180 / math.pi, (world.dx - 0.5) * 360);
  }

  static double worldSize(double zoom) => tileSize * math.pow(2, zoom);

  /// Bán kính Trái Đất của phép chiếu Web Mercator, mét.
  static const double _earthRadius = 6378137;

  /// Số mét ứng với 1dp ở vĩ độ [lat], mức phóng [zoom].
  static double metersPerDp(double lat, double zoom) =>
      2 * math.pi * _earthRadius * math.cos(lat * math.pi / 180) / worldSize(zoom);

  /// Chỗ của [p] trên mặt đất: dp ở mức phóng của khung, gốc ở tâm, trục dọc xuống nam.
  Offset ground(MapLatLng p) => (world(p) - world(center)) * worldSize(zoom);

  /// Từ mặt đất ([ground]) sang điểm trên khung.
  Homography get homography {
    final b = bearing * math.pi / 180;
    final p = pitch * math.pi / 180;
    final cos = math.cos(b), sin = math.sin(b);
    final g = sin * math.sin(p) / eyeDistance;
    final h = -cos * math.sin(p) / eyeDistance;
    final cx = size.width / 2, cy = size.height / 2;
    return Homography([
      cos + cx * g, sin + cx * h, cx, //
      -sin * math.cos(p) + cy * g, cos * math.cos(p) + cy * h, cy, //
      g, h, 1,
    ]);
  }

  /// Điểm ở sau mắt không có chỗ trên màn: trả [Offset.infinite].
  Offset project(MapLatLng p) {
    final at = ground(p);
    final view = homography;
    return view.weightAt(at) < minWeight ? Offset.infinite : view.map(at)!;
  }

  /// Chiều ngược của [project], cho điểm nằm dưới đường chân trời.
  MapLatLng unproject(Offset screen) =>
      latLng(world(center) + homography.inverse.map(screen)! / worldSize(zoom));

  /// Các khúc còn ở trước mắt của đường gấp khúc [points], theo toạ độ đất ([ground]).
  List<List<Offset>> groundPath(Iterable<MapLatLng> points) {
    final view = homography;
    final origin = world(center);
    final scale = worldSize(zoom);
    final pieces = <List<Offset>>[];
    var piece = <Offset>[];
    void close() {
      if (piece.length > 1) pieces.add(piece);
      piece = [];
    }

    Offset? previous;
    var before = 0.0;
    for (final p in points) {
      final at = (world(p) - origin) * scale;
      final weight = view.weightAt(at);
      final ahead = weight >= minWeight;
      if (previous != null && (before >= minWeight) != ahead) {
        piece.add(Offset.lerp(previous, at, (minWeight - before) / (weight - before))!);
        if (!ahead) close();
      }
      if (ahead) piece.add(at);
      previous = at;
      before = weight;
    }
    close();
    return pieces;
  }

  /// Như [groundPath] nhưng theo điểm trên khung.
  List<List<Offset>> projectPath(Iterable<MapLatLng> points) {
    final view = homography;
    return [
      for (final piece in groundPath(points)) [for (final p in piece) view.map(p)!],
    ];
  }
}
