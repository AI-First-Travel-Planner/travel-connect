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
      'memo': 'liên hệ a.b+c@mail.com hoặc +84 901 234 567',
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

  test('TC-T196-21: từ khoá tìm trong trò chuyện bị che, tham số khác giữ nguyên', () {
    final url = redactor.url(Uri.parse('https://api.test/api/app/v1/chat/search?q=minh%20anh&limit=50'));
    expect(url, 'https://api.test/api/app/v1/chat/search?q=***&limit=50');
  });

  test('TASK-037 · mã tham gia, link mời, tên người trong chuyến và người mời bị che; mã lỗi, tên nơi vẫn đọc được', () {
    final members = redactor.body(
      '{"success":true,"data":{"myRole":"owner","members":[{"id":"m1","role":"named_only","name":"Bà ngoại",'
      '"profile":null,"isMe":false,"joinedAt":"2026-12-31T02:00:00Z"}]}}',
      isRequest: false,
    )!;
    expect(members, isNot(contains('Bà ngoại')));
    expect(members, contains('"role": "named_only"'));

    final code = redactor.body(
      '{"success":true,"data":{"code":"K7M29Q","joinUrl":"https://x.test/j/K7M29Q","expiresAt":"2027-01-07T02:00:00Z"}}',
      isRequest: false,
    )!;
    expect(code, isNot(contains('K7M29Q')));
    expect(code, contains('expiresAt'));

    expect(redactor.body({'name': 'Bà ngoại'}, isRequest: true), isNot(contains('Bà ngoại')));
    expect(redactor.body({'code': 'K7M29Q'}, isRequest: true), isNot(contains('K7M29Q')));
    final mine = redactor.body({'id': 'r1', 'ownerName': 'Minh Anh', 'username': 'minhanh'}, isRequest: false)!;
    expect(mine, isNot(contains('Minh Anh')));
    expect(mine, isNot(contains('minhanh')));

    expect(redactor.body({'error': {'code': 'TRIP_JOIN_CODE_INVALID'}}, isRequest: false), contains('TRIP_JOIN_CODE_INVALID'));
    expect(redactor.body({'id': 'p1', 'name': 'Chùa Cầu'}, isRequest: false), contains('Chùa Cầu'));
  });

  test('TASK-037 · câu thông báo có tên người, tên hội thoại bị che; tên nơi, tên phương án vẫn đọc được', () {
    final notice = redactor.body(
      '{"data":[{"id":"n1","type":"trip.invitation.received","title":"Minh Anh mời bạn đi cùng",'
      '"body":"Đà Nẵng, 01/02","actor":null,"target":{"kind":"trip_invitations"}}]}',
      isRequest: false,
    )!;
    expect(notice, isNot(contains('Minh Anh')));
    expect(notice, isNot(contains('Đà Nẵng')));
    expect(notice, contains('trip.invitation.received'));

    final chat = redactor.body(
      {'id': 'c1', 'kind': 'direct', 'title': 'Hà Trần', 'participants': const <Object?>[]},
      isRequest: false,
    )!;
    expect(chat, isNot(contains('Hà Trần')));

    expect(redactor.body({'id': 'o1', 'title': 'Nhịp chậm'}, isRequest: false), contains('Nhịp chậm'));
  });

  test('TASK-037 · mã tham gia và tên người dùng nằm trong đường dẫn cũng bị che', () {
    expect(
      redactor.url(Uri.parse('https://api.test/api/app/v1/community/profiles/by-username/minhanh')),
      'https://api.test/api/app/v1/community/profiles/by-username/***',
    );
    for (final link in ['https://x.test/j/K7M29Q', 'travelconnect://j/K7M29Q']) {
      expect(redactor.text('mở $link rồi'), isNot(contains('K7M29Q')), reason: link);
    }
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

  test('khoá nhạy cảm đứng trước giá trị nhiều phần: che trọn, không sót phần đuôi', () {
    const inputs = {
      'Phone: 0901 234 567': '234',
      'phone: +84 901 234 567': '901',
      'location: 15.8771, 108.3260': '108',
      'address: 12 Nguyễn Trãi, Hội An': 'Trãi',
      'password: my pass': 'pass\n',
      'otp: 123456': '123456',
    };
    for (final MapEntry(key: input, value: secret) in inputs.entries) {
      expect('${redactor.text(input)}\n', isNot(contains(secret)), reason: input);
      expect(redactor.body({'bio': input}, isRequest: true), isNot(contains(secret.trim() == 'pass' ? 'my pass' : secret)), reason: input);
    }
  });

  test('số điện thoại viết nhiều kiểu', () {
    for (final phone in ['84901234567', '(090) 123 4567', 'sdt0901234567', '0901234567-Lan', '02838221234', '0901.234.567']) {
      expect(redactor.text('gọi $phone nhé'), isNot(contains('4567')), reason: phone);
      expect(redactor.text('gọi $phone nhé'), isNot(contains('1234')), reason: phone);
    }
  });

  test('không che nhầm UUID có đoạn giống số điện thoại, số thập phân', () {
    const text = '019b2c3d-0123-7456-8901-a0912345678b 0.123456789 250.000.000';
    expect(redactor.text(text), text);
  });

  test('chữ thô có % sai mã không ném lỗi', () {
    expect(redactor.body('error=100%', isRequest: false), 'error=100%');
  });

  test('FormData và object lạ không in giá trị nhạy cảm', () {
    expect(redactor.body(FormData.fromMap({'a': 1}), isRequest: true), '<FormData>');
  });

  test('BUG-046 che lời đánh giá, bình luận và tên người viết ở hai chiều, giữ số sao', () {
    final response = redactor.body(
      '{"success":true,"data":{"stars":4,"content":"Đi với Minh Anh, rất vui","author":{"accountId":"a1",'
      '"displayName":"Hoài An"}}}',
      isRequest: false,
    )!;
    final request = redactor.body({'stars': 4, 'content': 'Đi với Minh Anh, rất vui'}, isRequest: true)!;
    for (final secret in ['Minh Anh', 'rất vui', 'Hoài An']) {
      expect(response, isNot(contains(secret)), reason: secret);
      expect(request, isNot(contains(secret)), reason: secret);
    }
    expect(response, contains('"stars": 4'));
    expect(response, contains('"accountId": "a1"'));
  });

  test('BUG-046 chữ tự do: che trọn câu có dấu phẩy; content-type vẫn đọc được', () {
    expect(redactor.text('content: Đi với Minh Anh, rất vui'), 'content: ***');
    expect(redactor.text('displayName: Hoài An'), 'displayName: ***');
    expect(redactor.headers({'content-type': 'application/json'}), {'content-type': 'application/json'});
  });

  test('BUG-058 che tên người dùng ở hai chiều và trong chữ tự do', () {
    final response = redactor.body(
      '{"success":true,"data":{"accountId":"a1","username":"binh_ng","followers":3}}',
      isRequest: false,
    )!;
    expect(response, isNot(contains('binh_ng')));
    expect(response, contains('"accountId": "a1"'));
    expect(response, contains('"followers": 3'));
    expect(redactor.body({'username': 'binh_ng'}, isRequest: true), isNot(contains('binh_ng')));
    expect(redactor.text('username: binh_ng'), 'username: ***');
  });

  test('BUG-058 che tên người dùng trong đường dẫn, phần còn lại vẫn đọc được', () {
    const base = 'https://api.test/api/app/v1/community';
    expect(redactor.url(Uri.parse('$base/profiles/by-username/binh_ng')), '$base/profiles/by-username/***');
    expect(redactor.url(Uri.parse('$base/usernames/binh_ng/availability')), '$base/usernames/***/availability');
    expect(redactor.text('GET $base/usernames/b%C3%ACnh/availability lỗi'), 'GET $base/usernames/***/availability lỗi');
    expect(redactor.url(Uri.parse('$base/profiles/a1/followers')), '$base/profiles/a1/followers');
  });

  // TASK-049 TC-15 (AC-15): chia sẻ chuyến. linkToken là khoá xem chuyến, caption là lời kể của chủ chuyến.
  test('TC-15 chia sẻ chuyến: che linkToken, linkUrl, caption ở hai chiều, giữ level', () {
    final response = redactor.body(
      '{"success":true,"data":{"tripId":"t1","level":"link","linkToken":"Vf3kQ9rT2x8LmN4pYw",'
      '"linkUrl":"https://web.example.test/s/Vf3kQ9rT2x8LmN4pYw","caption":"Ăn là chính",'
      '"showDates":false,"showCost":true}}',
      isRequest: false,
    )!;
    final request = redactor.body({'level': 'public', 'caption': 'Ăn là chính'}, isRequest: true)!;
    for (final out in [response, request]) {
      expect(out, isNot(contains('Vf3kQ9rT2x8LmN4pYw')));
      expect(out, isNot(contains('Ăn là chính')));
    }
    expect(response, contains('"level": "link"'));
    expect(response, contains('"caption": "***"'));
    expect(request, contains('"level": "public"'));
  });

  test('TASK-034: từ khoá tìm tour và địa chỉ ảnh ký bị che, mã điểm đến và trang vẫn đọc được', () {
    final url = redactor.url(
      Uri.parse('https://api.test/api/app/v1/tour/tours?destinationId=d1&q=l%E1%BA%B7n&limit=20&offset=0'),
    );
    expect(url, 'https://api.test/api/app/v1/tour/tours?destinationId=d1&q=***&limit=20&offset=0');

    final body = redactor.body(
      '{"success":true,"data":[{"id":"t1","coverImage":{"url":"https://media.example.com/a.jpg?X-Goog-Signature=bi-mat",'
      '"width":400,"height":400}}]}',
      isRequest: false,
    )!;
    expect(body, isNot(contains('bi-mat')));
    expect(body, contains('"id": "t1"'));
  });
}
