// TASK-173 · TC-T173-1, 2: nhận ra số điện thoại trong ô "Email hoặc số điện thoại".

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/features/auth/domain/phone_number.dart';

void main() {
  group('TC-T173-1 · đưa số về +84 và 9 chữ số', () {
    for (final raw in [
      '0901234567',
      '090 123 4567',
      '(090) 123.4567',
      '84901234567',
      '+84-901-234-567',
      '  0901234567  ',
    ]) {
      test('"$raw"', () {
        final input = readAccountInput(raw);
        expect(input, isA<PhoneInput>());
        expect((input as PhoneInput).phoneNumber, '+84901234567');
      });
    }
  });

  group('TC-T173-2 · không phải số Việt Nam hợp lệ', () {
    test('thiếu hoặc thừa chữ số thì sai dạng', () {
      for (final raw in ['090123456', '09012345678', '901234567', '+8490123456', '0901+234567']) {
        expect(readAccountInput(raw), isA<InvalidPhoneInput>(), reason: raw);
      }
    });

    test('đầu + khác 84 thì ngoài Việt Nam', () {
      expect(readAccountInput('+14155550100'), isA<ForeignPhoneInput>());
    });

    test('có chữ hoặc @ thì là email, giữ nguyên chuỗi đã cắt khoảng trắng', () {
      expect((readAccountInput(' an@example.com ') as EmailInput).email, 'an@example.com');
      expect((readAccountInput('0901@x.vn') as EmailInput).email, '0901@x.vn');
    });

    test('toàn ký tự ngăn cách, không có chữ số thì không phải số', () {
      expect(readAccountInput('+()'), isA<EmailInput>());
    });

    test('trống', () {
      expect(readAccountInput(''), isA<EmptyAccountInput>());
      expect(readAccountInput('   '), isA<EmptyAccountInput>());
    });
  });

  test('hiện số dạng 090 123 4567, đọc lại được', () {
    expect(formatPhone('+84901234567'), '090 123 4567');
    expect((readAccountInput(formatPhone('+84901234567')) as PhoneInput).phoneNumber, '+84901234567');
  });

  test('TC-T174-13 · dạng che', () {
    expect(maskPhone('+84901234567'), '090•••4567');
    expect(maskPhone('+12025550123'), '•••0123');
  });
}
