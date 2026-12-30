// TASK-043 · TC-17: đổi toạ độ sang điểm trên khung theo tâm và mức phóng của camera.

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/map_types.dart';
import 'package:travel_connect/core/map/map_viewport.dart';

void main() {
  const size = Size(300, 500);

  test('TC-17 · tâm camera nằm giữa khung', () {
    const center = MapLatLng(16.05, 108.2);
    expect(const MapViewport(center: center, zoom: 15, size: size).project(center), const Offset(150, 250));
  });

  test('TC-17 · mức phóng 0: cả vòng kinh độ rộng 512dp', () {
    const viewport = MapViewport(center: MapLatLng(0, 0), zoom: 0, size: size);
    final at = viewport.project(const MapLatLng(0, 360 / 512));
    expect(at.dx, closeTo(151, 1e-9));
    expect(at.dy, closeTo(250, 1e-9));
  });

  test('TC-17 · tăng một mức phóng thì khoảng lệch gấp đôi; lên phía bắc là lên trên', () {
    const center = MapLatLng(16.05, 108.2);
    const point = MapLatLng(16.06, 108.21);
    final near = const MapViewport(center: center, zoom: 12, size: size).project(point) - const Offset(150, 250);
    final far = const MapViewport(center: center, zoom: 13, size: size).project(point) - const Offset(150, 250);
    expect(near.dx, greaterThan(0));
    expect(near.dy, lessThan(0));
    expect(far.dx, closeTo(near.dx * 2, 1e-6));
    expect(far.dy, closeTo(near.dy * 2, 1e-6));
  });
}
