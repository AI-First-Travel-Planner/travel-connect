import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/logger/debug_log_redactor.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';

/// Phần che riêng của Travel Connect (00-authority §D): token, mật khẩu, email, số điện thoại, vị trí.
void main() {
  const redactor = DebugLogRedactor();
  const jwt = 'eyJhbGciOiJSUzI1NiJ9.eyJzdWIiOiJ1LTEifQ.c2lnbmF0dXJl';

  test('nội dung trả về: che email, điện thoại, toạ độ theo khoá, giữ phần cần để gỡ lỗi', () {
    final out = redactor.body(
      '{"success":true,"data":{"id":"u-1","email":"a@b.vn","emailVerified":true,"phoneNumber":"0901234567",'
      '"place":{"name":"Chùa Cầu","lat":15.877,"lng":108.326,"coordinates":{"x":1},"location":[108.3,15.8]}}}',
      isRequest: false,
    )!;
    for (final secret in ['a@b.vn', '0901234567', '15.877', '108.326', '108.3', '"x"']) {
      expect(out, isNot(contains(secret)), reason: secret);
    }
    expect(out, contains('"emailVerified": true'));
    expect(out, contains('Chùa Cầu'));
    expect(out, contains('"id": "u-1"'));
  });

  test('che theo giá trị dù khoá lạ: email, điện thoại, JWT, cặp toạ độ', () {
    final out = redactor.body({
      'note': 'liên hệ a.b+c@mail.com hoặc +84 901 234 567',
      'raw': jwt,
      'near': 'ở 15.8771, 108.3260',
    }, isRequest: false)!;
    for (final secret in ['a.b+c@mail.com', '901 234 567', 'eyJ', '15.8771', '108.3260']) {
      expect(out, isNot(contains(secret)), reason: secret);
    }
    expect(out, contains('liên hệ'));
  });

  test('không che nhầm mã tra cứu, ngày giờ, số tiền', () {
    const text = '0191f0a2-7c1d-7b3e-9a41-012345678901 2026-12-26T10:42:07.120Z 1250000 1.250.000 đ';
    expect(redactor.text(text), text);
  });

  test('địa chỉ gọi: che toạ độ, email trong query; đường dẫn chứa email cũng che', () {
    final url = redactor.url(Uri.parse('https://api.test/u/a%40b.vn?lat=15.8&lng=108.3&q=a%40b.vn&page=2'));
    expect(url, 'https://api.test/u/***?lat=***&lng=***&q=***&page=2');
  });

  test('mã OTP chỉ che ở chiều gửi, mã lỗi trả về vẫn đọc được', () {
    expect(redactor.body({'code': '123456'}, isRequest: true), isNot(contains('123456')));
    expect(redactor.body({'code': 'AUTH_TOKEN_EXPIRED'}, isRequest: false), contains('AUTH_TOKEN_EXPIRED'));
  });

  test('JSON hỏng vẫn bị che', () {
    final out = redactor.body('{"accessToken":"abc123","email":"a@b.vn"', isRequest: false)!;
    expect(out, isNot(contains('abc123')));
    expect(out, isNot(contains('a@b.vn')));
  });

  test('JSON hỏng: khoá toạ độ, điện thoại cũng bị che', () {
    final out = redactor.body('{"lat":15.877,"coordinates":[7.25,9.75],"phone":"12345"', isRequest: false)!;
    expect(out, isNot(contains('15.877')));
    expect(out, isNot(contains('12345')));
    expect(out, isNot(contains('9.75')));
  });

  test('console và lỗi: chữ tự do bị che trước khi lưu', () {
    final logger = DebugLogger()
      ..log('đăng nhập a@b.vn, Bearer abc.def, password=s3cret')
      ..recordError(StateError('token: xyz789 của a@b.vn'), StackTrace.fromString('#0 a@b.vn'), source: 'platform');
    for (final e in logger.entries) {
      final all = '${e.title}\n${e.detail}\n${e.stackTrace}\n${e.searchText}';
      for (final secret in ['a@b.vn', 'abc.def', 's3cret', 'xyz789']) {
        expect(all, isNot(contains(secret)), reason: secret);
      }
    }
  });

  test('FormData và object lạ không in giá trị nhạy cảm', () {
    expect(redactor.body(FormData.fromMap({'a': 1}), isRequest: true), '<FormData>');
  });
}
