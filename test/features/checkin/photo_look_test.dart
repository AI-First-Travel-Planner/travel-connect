// TASK-194 · TC-T194-1 → 3: bộ lọc của ảnh check-in và phép màu.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/features/checkin/domain/photo_look.dart';
import 'package:travel_connect/features/checkin/domain/photo_painter.dart';

/// Màu sau khi áp [filter], chưa làm tròn.
List<double> _apply(PhotoFilter filter, int r, int g, int b) {
  final m = photoColorMatrix(filter);
  return [for (var row = 0; row < 3; row++) m[row * 5] * r + m[row * 5 + 1] * g + m[row * 5 + 2] * b + m[row * 5 + 4]];
}

void main() {
  test('TC-T194-1: Đen trắng cho ba kênh bằng nhau, theo độ sáng', () {
    expect(_apply(PhotoFilter.mono, 200, 100, 50), everyElement(closeTo(118, 1)));
  });

  test('TC-T194-2: Gốc không đổi màu nào', () {
    for (final (r, g, b) in [(0, 0, 0), (200, 100, 50), (255, 255, 255)]) {
      expect(_apply(PhotoFilter.original, r, g, b), [r, g, b]);
    }
  });

  test('TC-T194-3: 14 bộ lọc, đúng nhóm và thứ tự', () {
    List<PhotoFilter> of(PhotoFilterGroup group) => [
      for (final filter in PhotoFilter.values)
        if (filter.group == group) filter,
    ];
    expect(PhotoFilterGroup.values, [
      PhotoFilterGroup.travel,
      PhotoFilterGroup.tone,
      PhotoFilterGroup.film,
      PhotoFilterGroup.mono,
    ]);
    expect(of(PhotoFilterGroup.travel), [PhotoFilter.sea, PhotoFilter.dalat, PhotoFilter.oldTown, PhotoFilter.food]);
    expect(of(PhotoFilterGroup.tone), [PhotoFilter.warm, PhotoFilter.cool, PhotoFilter.vivid, PhotoFilter.clear]);
    expect(of(PhotoFilterGroup.film), [PhotoFilter.oldFilm, PhotoFilter.faded, PhotoFilter.night]);
    expect(of(PhotoFilterGroup.mono), [PhotoFilter.mono, PhotoFilter.highContrast, PhotoFilter.sepia]);
    expect(PhotoFilter.values, hasLength(15));
    expect(PhotoFilter.original.group, isNull);
  });

  // Tính riêng từng bước theo công thức của CSS filter trên màu (150, 120, 90), không bước nào chạm 0 hay 255.
  const expected = {
    PhotoFilter.sea: (173.4, 122.0, 87.5),
    PhotoFilter.dalat: (151.0, 132.5, 101.2),
    PhotoFilter.oldTown: (167.8, 127.4, 80.3),
    PhotoFilter.food: (178.8, 127.3, 75.8),
    PhotoFilter.warm: (160.9, 127.5, 88.9),
    PhotoFilter.cool: (145.2, 127.9, 94.9),
    PhotoFilter.vivid: (170.5, 116.4, 62.4),
    PhotoFilter.clear: (168.4, 136.2, 104.1),
    PhotoFilter.oldFilm: (165.1, 140.9, 110.3),
    PhotoFilter.faded: (153.3, 137.4, 121.5),
    PhotoFilter.night: (132.9, 96.0, 59.1),
    PhotoFilter.mono: (124.2, 124.2, 124.2),
    PhotoFilter.highContrast: (122.9, 122.9, 122.9),
    PhotoFilter.sepia: (146.0, 136.8, 120.3),
  };
  test('§5: đúng công thức của từng bộ lọc', () {
    expect(expected.keys, PhotoFilter.values.skip(1));
    for (final MapEntry(key: filter, value: (r, g, b)) in expected.entries) {
      final color = _apply(filter, 150, 120, 90);
      for (final (i, channel) in [r, g, b].indexed) {
        expect(color[i], closeTo(channel, 0.1), reason: '$filter kênh $i');
      }
    }
  });
}
