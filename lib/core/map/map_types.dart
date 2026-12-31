import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show IconData;

/// Toạ độ trong seam bản đồ, không phụ thuộc SDK bản đồ (rule 03 luật 4).
@immutable
class MapLatLng {
  const MapLatLng(this.lat, this.lng);

  final double lat;
  final double lng;

  @override
  bool operator ==(Object other) =>
      other is MapLatLng && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => Object.hash(lat, lng);
}

/// Camera của bản đồ. [pitch] là độ nghiêng (0 là nhìn thẳng xuống), [bearing] là hướng nhìn theo chiều kim đồng hồ
/// từ bắc; cả hai tính bằng độ.
@immutable
class MapCamera {
  const MapCamera({required this.center, required this.zoom, this.pitch = 0, this.bearing = 0});

  final MapLatLng center;
  final double zoom;
  final double pitch;
  final double bearing;

  @override
  bool operator ==(Object other) =>
      other is MapCamera &&
      other.center == center &&
      other.zoom == zoom &&
      other.pitch == pitch &&
      other.bearing == bearing;

  @override
  int get hashCode => Object.hash(center, zoom, pitch, bearing);
}

const _quietLayers = {'water_point', 'park_label', 'road_shield', 'road_motorway_shield'};

/// Lớp của kiểu bản đồ phải ẩn khi `AppMap.quiet`: địa điểm (`poi…`) và biển số đường làm rối phim; tên đường giữ lại.
List<String> quietLayerIds(Iterable<String> ids, {required bool quiet}) => [
  if (quiet)
    for (final id in ids)
      if (id.startsWith('poi') || _quietLayers.contains(id)) id,
];

/// Một ghim: đánh số bằng [label], hoặc có [icon] thì vẽ biểu tượng và tên [title] bên dưới. `colorIndex` chọn màu ngày trong `AppColors.mapDay`, lặp theo độ dài danh sách.
@immutable
class MapPin {
  const MapPin({
    required this.id,
    required this.position,
    required this.label,
    required this.title,
    required this.colorIndex,
    this.selected = false,
    this.calloutSubtitle,
    this.calloutMeta,
    this.icon,
  });

  final String id;
  final MapLatLng position;
  final String label;
  final String title;
  final int colorIndex;
  final bool selected;

  /// Dòng địa chỉ của thẻ nổi trên ghim đang chọn (TASK-143).
  final String? calloutSubtitle;

  /// Dòng "Ngày {n} · {thứ, ngày}" của thẻ nổi.
  final String? calloutMeta;

  /// Biểu tượng thay số (bản đồ khám phá, TASK-133). Có thì ghim kèm tên, tên đè nhau thì tự ẩn.
  final IconData? icon;

  /// Thẻ nổi chỉ có ở ghim đang chọn và đủ cả hai dòng chữ.
  bool get hasCallout =>
      selected && calloutSubtitle != null && calloutMeta != null;

  @override
  bool operator ==(Object other) =>
      other is MapPin &&
      other.id == id &&
      other.position == position &&
      other.label == label &&
      other.title == title &&
      other.colorIndex == colorIndex &&
      other.selected == selected &&
      other.calloutSubtitle == calloutSubtitle &&
      other.calloutMeta == calloutMeta &&
      other.icon == icon;

  @override
  int get hashCode => Object.hash(
    id,
    position,
    label,
    title,
    colorIndex,
    selected,
    calloutSubtitle,
    calloutMeta,
    icon,
  );
}

/// Một tuyến nối các điểm, nét liền cùng màu ngày.
@immutable
class MapRoute {
  const MapRoute({
    required this.id,
    required this.points,
    required this.colorIndex,
  });

  final String id;
  final List<MapLatLng> points;
  final int colorIndex;

  @override
  bool operator ==(Object other) =>
      other is MapRoute &&
      other.id == id &&
      other.colorIndex == colorIndex &&
      listEquals(other.points, points);

  @override
  int get hashCode => Object.hash(id, colorIndex, Object.hashAll(points));
}

/// Vùng bản đồ bị tấm hoặc thanh phía trên che, đơn vị dp.
@immutable
class MapInsets {
  const MapInsets({this.top = 0, this.bottom = 0});

  static const zero = MapInsets();

  final double top;
  final double bottom;

  @override
  bool operator ==(Object other) =>
      other is MapInsets && other.top == top && other.bottom == bottom;

  @override
  int get hashCode => Object.hash(top, bottom);
}

/// Giải mã Encoded Polyline Algorithm, độ chính xác 1e-5 (`route-api.md` §3.1), thứ tự lat rồi lng.
/// Chuỗi rỗng trả danh sách rỗng; chuỗi hỏng ném [FormatException].
List<MapLatLng> decodePolyline5(String encoded) {
  final points = <MapLatLng>[];
  var index = 0;
  var lat = 0;
  var lng = 0;

  int next() {
    var shift = 0;
    var value = 0;
    while (true) {
      if (index >= encoded.length) {
        throw const FormatException('Chuỗi polyline bị cụt');
      }
      final b = encoded.codeUnitAt(index++) - 63;
      if (b < 0) {
        throw const FormatException('Ký tự ngoài bảng polyline');
      }
      value |= (b & 0x1f) << shift;
      shift += 5;
      if (b < 0x20) return value.isOdd ? ~(value >> 1) : value >> 1;
    }
  }

  while (index < encoded.length) {
    lat += next();
    lng += next();
    points.add(MapLatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}
