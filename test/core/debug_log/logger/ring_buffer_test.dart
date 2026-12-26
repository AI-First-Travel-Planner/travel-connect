import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/logger/ring_buffer.dart';

void main() {
  group('RingBuffer', () {
    test('giữ đúng thứ tự cũ → mới khi chưa đầy', () {
      final buffer = RingBuffer<int>(3)
        ..add(1)
        ..add(2);
      expect(buffer.toList(), [1, 2]);
      expect(buffer.length, 2);
    });

    test('đầy thì đè phần tử CŨ NHẤT, length không vượt capacity', () {
      final buffer = RingBuffer<int>(3);
      for (var i = 1; i <= 5; i++) {
        buffer.add(i);
      }
      expect(buffer.toList(), [3, 4, 5]);
      expect(buffer.length, 3);
      expect(buffer[0], 3);
      expect(buffer[2], 5);
    });

    test('500 slot nhận 10.000 phần tử vẫn chỉ giữ 500 mới nhất', () {
      final buffer = RingBuffer<int>(500);
      for (var i = 0; i < 10000; i++) {
        buffer.add(i);
      }
      final items = buffer.toList();
      expect(items.length, 500);
      expect(items.first, 9500);
      expect(items.last, 9999);
    });

    test('updateLatestWhere sửa đúng phần tử, kể cả sau khi vòng lại', () {
      final buffer = RingBuffer<int>(3);
      for (var i = 1; i <= 4; i++) {
        buffer.add(i);
      }
      expect(buffer.updateLatestWhere((x) => x == 3, (x) => x * 10), isTrue);
      expect(buffer.toList(), [2, 30, 4]);
    });

    test('updateLatestWhere trả false khi phần tử đã bị đè', () {
      final buffer = RingBuffer<int>(2)
        ..add(1)
        ..add(2)
        ..add(3);
      expect(buffer.updateLatestWhere((x) => x == 1, (x) => 99), isFalse);
      expect(buffer.toList(), [2, 3]);
    });

    test('clear rồi add lại bắt đầu từ đầu', () {
      final buffer = RingBuffer<int>(2)
        ..add(1)
        ..add(2)
        ..add(3)
        ..clear();
      expect(buffer.isEmpty, isTrue);
      buffer.add(7);
      expect(buffer.toList(), [7]);
    });

    test('index ngoài phạm vi ném RangeError', () {
      final buffer = RingBuffer<int>(2)..add(1);
      expect(() => buffer[1], throwsRangeError);
    });
  });
}
