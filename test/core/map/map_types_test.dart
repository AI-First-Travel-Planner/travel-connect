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
}
