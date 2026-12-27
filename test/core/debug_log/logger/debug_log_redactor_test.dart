import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/logger/debug_log_redactor.dart';

void main() {
  const redactor = DebugLogRedactor();

  group('headers', () {
    test('Authorization · Cookie · Set-Cookie bị che, không phân biệt hoa '
        'thường, KHOÁ vẫn giữ', () {
      final out = redactor.headers({
        'Authorization': 'Bearer abc.def',
        'cookie': 'sid=1',
        'SET-COOKIE': ['a=1', 'b=2'],
        'Accept': 'application/json',
      });
      expect(out, {
        'Authorization': '***',
        'cookie': '***',
        'SET-COOKIE': '***',
        'Accept': 'application/json',
      });
    });

    test('pattern token/secret/apiKey/password khớp theo "chứa", bỏ -/_', () {
      final out = redactor.headers({
        'X-Api-Key': 'k',
        'x-refresh-token': 't',
        'X-Client-Secret': 's',
        'X-Correlation-Id': 'c-1',
      });
      expect(out['X-Api-Key'], '***');
      expect(out['x-refresh-token'], '***');
      expect(out['X-Client-Secret'], '***');
      expect(out['X-Correlation-Id'], 'c-1');
    });

    test('giá trị list gộp bằng ", "', () {
      expect(
        redactor.headers({
          'accept': ['a', 'b'],
        }),
        {'accept': 'a, b'},
      );
    });
  });

  group('body', () {
    test('Map lồng + List: che theo khoá ở mọi tầng, JSON thụt 2 cách', () {
      final text = redactor.body(<String, Object?>{
        'user': {'name': 'A', 'password': 'p@ss', 'accessToken': 't'},
        'items': [
          {'apiKey': 'k', 'n': 1},
        ],
      }, isRequest: true);
      expect(text, contains('\n  "user": {'));
      final decoded = jsonDecode(text ?? '') as Map<String, Object?>;
      expect(decoded['user'], {
        'name': 'A',
        'password': '***',
        'accessToken': '***',
      });
      expect(decoded['items'], [
        {'apiKey': '***', 'n': 1},
      ]);
    });

    test('khoá khớp nguyên tên, không phân biệt hoa thường; phoneMasked giữ', () {
      const custom = DebugLogRedactor(exactKeys: {'dob', 'phone'});
      final decoded = jsonDecode(
        custom.body({'phone': 'x', 'Phone': 'x', 'phoneMasked': '090***567', 'dob': '1990-01-01'}, isRequest: false)!,
      );
      expect(decoded, {'phone': '***', 'Phone': '***', 'phoneMasked': '090***567', 'dob': '***'});
    });

    test('requestOnlyKeys chỉ che ở request (OTP `code` ≠ `error.code`)', () {
      const custom = DebugLogRedactor(requestOnlyKeys: {'code'});
      expect(custom.body({'code': '123456'}, isRequest: true), contains('***'));
      expect(
        custom.body({'code': 'AUTH_OTP_INVALID'}, isRequest: false),
        contains('AUTH_OTP_INVALID'),
      );
    });

    test('chuỗi JSON được parse lại để che', () {
      final text = redactor.body('{"password":"x","a":1}', isRequest: true);
      expect(text, contains('"password": "***"'));
      expect(text, contains('"a": 1'));
    });

    test('form-urlencoded: che theo khoá', () {
      expect(
        redactor.body('user=a&password=b', isRequest: true),
        'user=a&password=***',
      );
    });

    test('chuỗi thô không phải JSON giữ nguyên', () {
      expect(redactor.body('plain text', isRequest: false), 'plain text');
    });

    test('binary không bao giờ in nội dung', () {
      expect(
        redactor.body(Uint8List(42), isRequest: false),
        '<binary 42 bytes>',
      );
    });

    test('object lạ trong Map không đi qua toString()', () {
      final text = redactor.body({'x': _Patient()}, isRequest: false);
      expect(text, isNot(contains('Nguyễn')));
      expect(text, contains('<_Patient>'));
    });

    test('cắt ở maxBodyChars', () {
      const small = DebugLogRedactor(maxBodyChars: 10);
      expect(
        small.body('0123456789ABCDEF', isRequest: false),
        '0123456789\n… <truncated 6 chars>',
      );
    });
  });

  test('url: che giá trị query nhạy cảm, giữ khoá', () {
    final url = redactor.url(
      Uri.parse('https://api/x?token=abc&page=2'),
    );
    expect(url, contains('token=***'));
    expect(url, contains('page=2'));
  });
}

class _Patient {
  @override
  String toString() => 'Patient(name: Nguyễn Văn A)';
}
