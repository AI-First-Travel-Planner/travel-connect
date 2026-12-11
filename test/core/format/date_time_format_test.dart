// TASK-001 · TC-03, TC-04, TC-05 (formatDayCount) — định dạng ngày giờ theo MASTER §8.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/format/date_time_format.dart';

void main() {
  group('Ngày (TC-03)', () {
    test('2026-12-01 → 01/12/2026',
        () => expect(formatCalendarDate('2026-12-01'), '01/12/2026'));
    test('kèm thứ: 2026-12-01 là thứ Ba → T3, 01/12/2026', () {
      expect(formatCalendarDateWithWeekday('2026-12-01'), 'T3, 01/12/2026');
    });
    test('kèm thứ: 2026-12-05 → T7, 05/12/2026', () {
      expect(formatCalendarDateWithWeekday('2026-12-05'), 'T7, 05/12/2026');
    });
    test('kèm thứ: 2026-12-06 → CN, 06/12/2026', () {
      expect(formatCalendarDateWithWeekday('2026-12-06'), 'CN, 06/12/2026');
    });
    test('tháng 13 → FormatException', () {
      expect(() => formatCalendarDate('2026-13-01'), throwsFormatException);
    });
    test('30/02 không tồn tại → FormatException', () {
      expect(() => formatCalendarDate('2026-02-30'), throwsFormatException);
    });
    test('sai dạng dd/MM/yyyy → FormatException', () {
      expect(() => formatCalendarDate('01/12/2026'), throwsFormatException);
    });
  });

  group('Giờ (TC-04)', () {
    test('08:00 → 08:00', () => expect(formatLocalTime('08:00'), '08:00'));
    test('21:30 → 21:30', () => expect(formatLocalTime('21:30'), '21:30'));
    test('00:00 → 00:00', () => expect(formatLocalTime('00:00'), '00:00'));
    test('8:00 → FormatException',
        () => expect(() => formatLocalTime('8:00'), throwsFormatException));
    test('24:00 → FormatException',
        () => expect(() => formatLocalTime('24:00'), throwsFormatException));
    test('12:60 → FormatException',
        () => expect(() => formatLocalTime('12:60'), throwsFormatException));
    test('không phụ thuộc múi giờ máy: không dùng DateTime.now/toLocal/toUtc',
        () {
      final src =
          File('lib/core/format/date_time_format.dart').readAsStringSync();
      expect(src, isNot(contains('DateTime.now')));
      expect(src, isNot(contains('toLocal')));
      expect(src, isNot(contains('toUtc')));
    });
  });

  group('Số ngày (TC-05)', () {
    test('3 → "3 ngày"', () => expect(formatDayCount(3), '3 ngày'));
  });
}
