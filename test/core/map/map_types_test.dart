// TASK-031 · TC-01, TC-16: giải mã polyline5.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/map_types.dart';

void main() {
  test('TC-01 chuỗi chuẩn của tài liệu polyline cho ba điểm', () {
    final points = decodePolyline5('_p~iF~ps|U_ulLnnqC_mqNvxq`@');

    expect(points, hasLength(3));
    const expected = [(38.5, -120.2), (40.7, -120.95), (43.252, -126.453)];
    for (var i = 0; i < 3; i++) {
      expect(points[i].lat, closeTo(expected[i].$1, 1e-9));
      expect(points[i].lng, closeTo(expected[i].$2, 1e-9));
    }
  });

  test(
    'TC-16 chuỗi rỗng trả danh sách rỗng, chuỗi cụt ném FormatException',
    () {
      expect(decodePolyline5(''), isEmpty);
      expect(() => decodePolyline5('_p~iF'), throwsFormatException);
    },
  );

  test('ký tự ngoài bảng polyline ném FormatException', () {
    expect(() => decodePolyline5(' '), throwsFormatException);
  });

  group('so sánh theo giá trị', () {
    const a = MapLatLng(21.03, 105.85);
    const b = MapLatLng(21.04, 105.85);
    const pin = MapPin(
      id: 'p',
      position: a,
      label: '1',
      title: 'Hồ Gươm',
      colorIndex: 0,
    );

    test('MapLatLng', () {
      expect(a, const MapLatLng(21.03, 105.85));
      expect(a.hashCode, const MapLatLng(21.03, 105.85).hashCode);
      expect(a, isNot(b));
    });

    test('MapPin: đổi bất kỳ trường nào là khác', () {
      expect(
        pin,
        const MapPin(
          id: 'p',
          position: a,
          label: '1',
          title: 'Hồ Gươm',
          colorIndex: 0,
        ),
      );
      expect(
        pin.hashCode,
        const MapPin(
          id: 'p',
          position: a,
          label: '1',
          title: 'Hồ Gươm',
          colorIndex: 0,
        ).hashCode,
      );
      expect(
        pin,
        isNot(
          const MapPin(
            id: 'q',
            position: a,
            label: '1',
            title: 'Hồ Gươm',
            colorIndex: 0,
          ),
        ),
      );
      expect(
        pin,
        isNot(
          const MapPin(
            id: 'p',
            position: b,
            label: '1',
            title: 'Hồ Gươm',
            colorIndex: 0,
          ),
        ),
      );
      expect(
        pin,
        isNot(
          const MapPin(
            id: 'p',
            position: a,
            label: '2',
            title: 'Hồ Gươm',
            colorIndex: 0,
          ),
        ),
      );
      expect(
        pin,
        isNot(
          const MapPin(
            id: 'p',
            position: a,
            label: '1',
            title: 'Khác',
            colorIndex: 0,
          ),
        ),
      );
      expect(
        pin,
        isNot(
          const MapPin(
            id: 'p',
            position: a,
            label: '1',
            title: 'Hồ Gươm',
            colorIndex: 1,
          ),
        ),
      );
      expect(
        pin,
        isNot(
          const MapPin(
            id: 'p',
            position: a,
            label: '1',
            title: 'Hồ Gươm',
            colorIndex: 0,
            selected: true,
          ),
        ),
      );
    });

    test('MapRoute và MapInsets', () {
      final route = MapRoute(id: 'r', points: const [a, b], colorIndex: 2);
      expect(route, MapRoute(id: 'r', points: const [a, b], colorIndex: 2));
      expect(
        route.hashCode,
        MapRoute(id: 'r', points: const [a, b], colorIndex: 2).hashCode,
      );
      expect(route, isNot(MapRoute(id: 'r', points: const [a], colorIndex: 2)));
      expect(
        route,
        isNot(MapRoute(id: 'r', points: const [a, b], colorIndex: 3)),
      );
      expect(
        const MapInsets(top: 1, bottom: 2),
        const MapInsets(top: 1, bottom: 2),
      );
      expect(
        const MapInsets(top: 1, bottom: 2).hashCode,
        const MapInsets(top: 1, bottom: 2).hashCode,
      );
      expect(const MapInsets(top: 1, bottom: 2), isNot(MapInsets.zero));
    });
  });

  // TASK-143 · TC-03: hai trường của thẻ nổi nằm trong so sánh.
  group('TASK-222', () {
    test('TC-T222-21 · quiet ẩn lớp poi và biển số đường, giữ tên đường', () {
      const ids = ['poi_z14', 'road_shield', 'road_minor_label', 'water_point', 'park_label', 'road_motorway_shield'];
      expect(
        quietLayerIds(ids, quiet: true),
        ['poi_z14', 'road_shield', 'water_point', 'park_label', 'road_motorway_shield'],
      );
      expect(quietLayerIds(const ['background', 'road_minor_label'], quiet: true), isEmpty);
      expect(quietLayerIds(ids, quiet: false), isEmpty);
    });

    test('MapCamera so sánh theo giá trị, mặc định nhìn thẳng hướng bắc', () {
      const a = MapCamera(center: MapLatLng(1, 2), zoom: 15);
      expect((a.pitch, a.bearing), (0, 0));
      expect(a, const MapCamera(center: MapLatLng(1, 2), zoom: 15));
      expect(a.hashCode, const MapCamera(center: MapLatLng(1, 2), zoom: 15).hashCode);
      expect(a, isNot(const MapCamera(center: MapLatLng(1, 2), zoom: 15, pitch: 60)));
      expect(a, isNot(const MapCamera(center: MapLatLng(1, 2), zoom: 15, bearing: 90)));
    });
  });

  group('MapPin thẻ nổi', () {
    const base = MapPin(
      id: 'p',
      position: MapLatLng(1, 2),
      label: '1',
      title: 'Hồ Gươm',
      colorIndex: 0,
      selected: true,
    );

    test('mặc định không có thẻ', () {
      expect(base.calloutSubtitle, isNull);
      expect(base.calloutMeta, isNull);
      expect(base.hasCallout, isFalse);
    });

    test('== và hashCode tính cả calloutSubtitle, calloutMeta', () {
      const a = MapPin(
        id: 'p',
        position: MapLatLng(1, 2),
        label: '1',
        title: 'Hồ Gươm',
        colorIndex: 0,
        selected: true,
        calloutSubtitle: 'Hà Nội',
        calloutMeta: 'Ngày 1 · T7, 26/12',
      );
      const b = MapPin(
        id: 'p',
        position: MapLatLng(1, 2),
        label: '1',
        title: 'Hồ Gươm',
        colorIndex: 0,
        selected: true,
        calloutSubtitle: 'Hà Nội',
        calloutMeta: 'Ngày 2 · CN, 27/12',
      );
      expect(a, isNot(base));
      expect(a, isNot(b));
      expect(a.hashCode, isNot(base.hashCode));
      expect(a.hasCallout, isTrue);
    });

    test('thiếu một trong hai trường: không có thẻ (phiếu §6)', () {
      const m = MapPin(
        id: 'p',
        position: MapLatLng(1, 2),
        label: '1',
        title: 'x',
        colorIndex: 0,
        selected: true,
        calloutMeta: 'Ngày 1',
      );
      expect(m.hasCallout, isFalse);
    });

    test('ghim chưa chọn không có thẻ dù có chữ', () {
      const m = MapPin(
        id: 'p',
        position: MapLatLng(1, 2),
        label: '1',
        title: 'x',
        colorIndex: 0,
        calloutSubtitle: 'a',
        calloutMeta: 'b',
      );
      expect(m.hasCallout, isFalse);
    });
  });
}
