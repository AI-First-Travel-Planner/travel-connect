import 'dart:math';

import '../map/map_types.dart';

const _earthRadiusMeters = 6371000;

/// Đường bộ dài hơn đường chim bay; cùng hệ số với phép ước tính chặng của Backend.
const _detour = 1.3;

/// Quãng đường ước tính giữa hai nơi khi máy chủ không có chặng, tính bằng mét. Hiện ra phải kèm dấu "~".
int estimatedRoadMeters(MapLatLng a, MapLatLng b) {
  double rad(double degrees) => degrees * pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h = pow(sin(dLat / 2), 2) + cos(rad(a.lat)) * cos(rad(b.lat)) * pow(sin(dLng / 2), 2);
  return (2 * _earthRadiusMeters * asin(min(1, sqrt(h))) * _detour).round();
}
