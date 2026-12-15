// TASK-001 · TC-02 — định dạng tiền VND theo MASTER §8 (hậu tố " đ", chốt 10/12/2026).
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/format/money_format.dart';

void main() {
  group('formatVnd (TC-02)', () {
    test('0 → "0 đ"', () => expect(formatVnd(0), '0 đ'));
    test('999 → "999 đ"', () => expect(formatVnd(999), '999 đ'));
    test('1000 → "1.000 đ"', () => expect(formatVnd(1000), '1.000 đ'));
    test('7000000 → "7.000.000 đ"',
        () => expect(formatVnd(7000000), '7.000.000 đ'));
    test('2400000 → "2.400.000 đ" (AC-F24.8)',
        () => expect(formatVnd(2400000), '2.400.000 đ'));
    test('1250000 → "1.250.000 đ"',
        () => expect(formatVnd(1250000), '1.250.000 đ'));
    test('số âm → ArgumentError',
        () => expect(() => formatVnd(-1), throwsArgumentError));
  });
}
