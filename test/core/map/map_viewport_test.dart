// TASK-043 · TC-17: đổi toạ độ sang điểm trên khung theo tâm và mức phóng của camera.
// TASK-222 · TC-T222-1 → 4: khung nhìn nghiêng, xoay hướng.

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

  group('TASK-222 · khung nhìn nghiêng', () {
    const frame = Size(360, 640);
    const center = MapLatLng(16, 108);
    const zoom = 15.0;

    /// Điểm trên đất cách tâm [east], [north] dp ở mức phóng [zoom].
    MapLatLng ground(double east, double north) =>
        MapViewport.latLng(MapViewport.world(center) + Offset(east, -north) / MapViewport.worldSize(zoom));

    void near(Offset actual, double x, double y) {
      expect(actual.dx, closeTo(x, 0.1));
      expect(actual.dy, closeTo(y, 0.1));
    }

    test('TC-T222-1 · nghiêng 60, hướng bắc', () {
      const view = MapViewport(center: center, zoom: zoom, size: frame, pitch: 60);
      near(view.project(center), 180, 320);
      near(view.project(ground(0, 100)), 180, 274.1);
      near(view.project(ground(0, -100)), 180, 375.0);
      near(view.project(ground(100, 0)), 280, 320);
    });

    test('TC-T222-2 · hướng 90: phía đông là phía trước', () {
      const view = MapViewport(center: center, zoom: zoom, size: frame, pitch: 60, bearing: 90);
      near(view.project(ground(100, 0)), 180, 274.1);
    });

    test('TC-T222-4 · điểm sau mắt không có chỗ trên màn, đoạn tuyến đi qua đó bị cắt', () {
      const view = MapViewport(center: center, zoom: zoom, size: frame, pitch: 60);
      // Mắt cách tâm 960 dp và nghiêng 60 độ: cách tâm quá 1109 dp về phía người xem là sau mắt.
      final behind = ground(0, -3000);
      expect(view.project(behind).dx.isFinite, isFalse);

      final pieces = view.projectPath([ground(-50, 100), behind, ground(50, 100)]);
      expect(pieces, hasLength(2));
      for (final piece in pieces) {
        expect(piece.length, greaterThanOrEqualTo(2));
        for (final p in piece) {
          expect(p.dx.isFinite && p.dy.isFinite, isTrue, reason: '$p');
        }
        // Chỗ cắt nằm dưới mép khung, không phải giữa màn.
        expect(piece.map((p) => p.dy).reduce((a, b) => a > b ? a : b), greaterThan(frame.height));
      }
      expect(view.projectPath([behind, behind]), isEmpty);
    });

    test('latLng là chiều ngược của world', () {
      const p = MapLatLng(10.3264, 107.0843);
      final back = MapViewport.latLng(MapViewport.world(p));
      expect(back.lat, closeTo(p.lat, 1e-9));
      expect(back.lng, closeTo(p.lng, 1e-9));
    });
  });
}
