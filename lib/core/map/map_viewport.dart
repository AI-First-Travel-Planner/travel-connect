import 'dart:math' as math;
import 'dart:ui';

import 'map_types.dart';

/// Khung nhìn bản đồ hướng bắc, không nghiêng: đổi toạ độ sang dp mà không phải hỏi SDK.
/// Phép chiếu Web Mercator, cả thế giới rộng 512dp ở mức phóng 0 như SDK bản đồ.
class MapViewport {
  const MapViewport({required this.center, required this.zoom, required this.size});

  final MapLatLng center;
  final double zoom;
  final Size size;

  static const double tileSize = 512;

  /// Vị trí trên bản đồ thế giới, mỗi chiều từ 0 tới 1. Trục dọc hướng xuống nam.
  static Offset world(MapLatLng p) {
    final sin = math.sin(p.lat * math.pi / 180);
    return Offset(p.lng / 360 + 0.5, 0.5 - math.log((1 + sin) / (1 - sin)) / (4 * math.pi));
  }

  static double worldSize(double zoom) => tileSize * math.pow(2, zoom);

  Offset project(MapLatLng p) => projectWorld(world(p));

  /// Như [project] với điểm đã qua [world], để khỏi tính lại mỗi khung hình.
  Offset projectWorld(Offset point) => (point - world(center)) * worldSize(zoom) + size.center(Offset.zero);
}
