// TASK-119 · TC-T119-7, TC-T119-8 · AC-T119-3, AC-T119-6: nhóm số điện thoại theo §6.2.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/features/place/presentation/widgets/place_info_table.dart';

void main() {
  test('TC-T119-7 · số đúng dạng contract được nhóm theo từng luật', () {
    const cases = {
      '+84912345678': '+84 912 345 678',
      '+842412345678': '+84 24 1234 5678',
      '+842838223652': '+84 28 3822 3652',
      '+842363821234': '+84 236 382 1234',
      '19001234': '1900 1234',
      '1800123456': '1800 123 456',
    };
    cases.forEach((input, expected) {
      expect(formatPlacePhone(input), expected, reason: input);
    });
  });

  test('TC-T119-8 · số không khớp luật nào: trả nguyên chuỗi, không đoán', () {
    const unmatched = [
      '+6591234567',
      '+8491234567',
      '0912345678',
      '19001234567',
      '+84 912 345 678',
      '+84412345678',
      '+84212345678',
      '+849123456789',
      '190012345',
      '18011234',
    ];
    for (final input in unmatched) {
      expect(formatPlacePhone(input), input, reason: input);
    }
  });
}
