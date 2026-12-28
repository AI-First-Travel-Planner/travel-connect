// TASK-120 · TC-03: giờ gợi ý do app tự tính khi máy chủ chỉ gửi cảnh báo (FR-T120-4).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/features/itinerary/domain/start_time_suggestion.dart';

import '../../../support/fake_server_itinerary.dart';

void main() {
  test('TC-03 (a): trùng giờ với A 09:00–11:00, nơi mở 08:00–17:00 → 11:00', () {
    final a = serverActivity('a', 'A', 540, 660);
    final b = serverActivity('b', 'B', 600, 660);

    expect(suggestStartTime(b, [a, b]), 660);
  });

  test('TC-03 (b): cả giờ mở cửa đều trùng nơi khác → null', () {
    final a = serverActivity('a', 'A', 480, 1020);
    final b = serverActivity('b', 'B', 600, 660);

    expect(suggestStartTime(b, [a, b]), isNull);
  });
}
