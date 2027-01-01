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

  // TASK-146: URL ảnh ký là chuỗi mang quyền đọc ảnh, không được nằm trong nhật ký.
  group('URL ảnh ký', () {
    test('TC-T146-1, 2 khoá url và thumbUrl bị che; liên kết công khai thì không', () {
      for (final key in ['url', 'URL', 'Url', 'thumbUrl']) {
        expect(redactor.isSensitiveKey(key), isTrue, reason: key);
      }
      for (final key in ['sourceUrl', 'licenseUrl', 'providerUrl', 'urlPath']) {
        expect(redactor.isSensitiveKey(key), isFalse, reason: key);
      }
    });

    test('TC-T146-3 photos[].url trong body phản hồi', () {
      final out = redactor.body({
        'data': {
          'photos': [
            {'url': 'https://x/a?sig=abc', 'width': 100},
          ],
        },
      }, isRequest: false);
      expect(out, contains('"url": "***"'));
      expect(out, contains('"width": 100'));
      expect(out, isNot(contains('sig=abc')));
    });

    test('TC-T146-4 sourceUrl giữ nguyên', () {
      final out = redactor.body({
        'data': {
          'photos': [
            {'sourceUrl': 'https://commons.wikimedia.org/x'},
          ],
        },
      }, isRequest: false);
      expect(out, contains('https://commons.wikimedia.org/x'));
    });

    test('TC-T146-5 body request', () {
      expect(redactor.body({'url': 'https://x/?t=1'}, isRequest: true), contains('"url": "***"'));
    });

    test('TC-T146-7 chuỗi tự do: che cả phần sau dấu &', () {
      expect(redactor.text('url: https://x/a?s=1'), 'url: ***');
      expect(redactor.text('thumbUrl=https://x/a?Expires=1&Signature=abc rồi hết'), 'thumbUrl=*** rồi hết');
    });

    test('TC-T146-7 tham số query url', () {
      final out = redactor.url(Uri.parse('https://x/p?url=https://y/a&n=1')).toString();
      expect(out, contains('url=***'));
      expect(out, contains('n=1'));
      expect(out, isNot(contains('y/a')));
    });
  });

  // BUG-032: link chia sẻ chuyến (community-api §3.3) mang quyền xem chuyến, không được nằm trong nhật ký.
  group('link chia sẻ chuyến', () {
    const link = 'https://web.test/s/AbC_123-xyz';

    test('AC-1 khoá linkUrl bị che ở mọi cách viết; sourceUrl vẫn giữ (AC-4)', () {
      for (final key in ['linkUrl', 'LINKURL', 'link_url', 'link-url']) {
        expect(redactor.isSensitiveKey(key), isTrue, reason: key);
      }
      expect(redactor.isSensitiveKey('sourceUrl'), isFalse);
    });

    test('AC-1 body phản hồi TripShare: che linkUrl và linkToken, giữ level', () {
      final out = redactor.body({
        'data': {'level': 'link', 'linkToken': 'AbC_123-xyz', 'linkUrl': link},
      }, isRequest: false)!;
      expect(out, contains('"linkUrl": "***"'));
      expect(out, contains('"level": "link"'));
      expect(out, isNot(contains('AbC_123-xyz')));
    });

    test('AC-1 body request', () {
      expect(redactor.body({'linkUrl': link}, isRequest: true), contains('"linkUrl": "***"'));
    });

    test('AC-2 chữ tự do: che tới khoảng trắng', () {
      expect(redactor.text('linkUrl: $link rồi hết'), 'linkUrl: *** rồi hết');
      expect(redactor.text('linkUrl=$link?a=1&b=2;c rồi hết'), 'linkUrl=*** rồi hết');
    });

    test('AC-3 tham số query linkUrl', () {
      final out = redactor.url(Uri.parse('https://x/p?linkUrl=${Uri.encodeQueryComponent(link)}&n=1'));
      expect(out, contains('linkUrl=***'));
      expect(out, contains('n=1'));
      expect(out, isNot(contains('AbC_123')));
    });
  });

  // TASK-195: token trong đường dẫn cũng mang quyền xem chuyến.
  group('TC-T195-15 token của link chia sẻ trong đường dẫn', () {
    const base = 'https://api.test/api/app/v1/community/shared-trips';

    test('URL by-link: che token, giữ phần còn lại', () {
      expect(redactor.url(Uri.parse('$base/by-link/tok-1')), '$base/by-link/***');
      expect(redactor.url(Uri.parse('$base/by-link/tok-1?n=1')), '$base/by-link/***?n=1');
    });

    test('chữ tự do có đường dẫn app và đường dẫn by-link', () {
      expect(redactor.text('mở travelconnect://s/tok-1 rồi'), 'mở travelconnect://s/*** rồi');
      expect(redactor.text('GET $base/by-link/tok-1 lỗi'), 'GET $base/by-link/*** lỗi');
      expect(redactor.text('(uri: "travelconnect://s/tok-1")'), isNot(contains('tok-1')));
    });

    test('TC-T235-14: link chia sẻ trong chữ tự do ở cả ba dạng, giữ phần còn lại', () {
      expect(redactor.text('dán https://a.test/s/tok-1?x=1 rồi'), 'dán https://a.test/s/***?x=1 rồi');
      expect(redactor.text('mở intent://s/tok-1#Intent'), 'mở intent://s/***#Intent');
      expect(redactor.text('mở travelconnect://s/tok-1'), 'mở travelconnect://s/***');
      expect(redactor.url(Uri.parse('https://a.test/s/tok-1')), 'https://a.test/s/***');
    });

    test('token trông như số điện thoại vẫn che hết', () {
      expect(redactor.text('travelconnect://s/ab-0912345678-cd'), 'travelconnect://s/***');
    });

    test('mở chuyến theo id thì không che', () {
      expect(redactor.url(Uri.parse('$base/c0001')), '$base/c0001');
      expect(redactor.text('GET $base/c0001'), 'GET $base/c0001');
    });
  });

  // BUG-033: giá trị có nháy mà chứa nháy thoát không được để lộ phần sau.
  group('chữ tự do có nháy thoát', () {
    test('AC-1 nháy kép chứa \\"', () {
      expect(redactor.text(r'caption: "Ăn \"ngon\" lắm" rồi'), 'caption: *** rồi');
      expect(redactor.text(r'token="a\"b c" xong'), 'token=*** xong');
    });

    test("AC-2 nháy đơn chứa \\'", () {
      expect(redactor.text(r"password: 'a\'b c' xong"), 'password: *** xong');
    });

    test('AC-3 không có nháy đóng: che tới hết chuỗi', () {
      expect(redactor.text(r'secret: "a\"b c'), 'secret: ***');
    });

    test('AC-4 không có nháy thoát: như cũ', () {
      expect(redactor.text('token: "abc" còn lại'), 'token: *** còn lại');
      expect(redactor.text("token: 'abc' còn lại"), 'token: *** còn lại');
    });
  });

  // BUG-035: giá trị ngoặc lồng nhau phải che tới ngoặc đóng khớp.
  group('chữ tự do có ngoặc lồng nhau', () {
    test('AC-1 {…} và […] lồng nhau', () {
      expect(redactor.text('token: {"a":{"b":1},"c":"x"} rồi'), 'token: *** rồi');
      expect(redactor.text('secret: [[1,2],[3,4]] xong'), 'secret: *** xong');
      expect(redactor.text('token: {"a":[1,{"b":2}],"c":3} rồi'), 'token: *** rồi');
    });

    test('AC-2 ngoặc và nháy thoát nằm trong chuỗi không tính', () {
      expect(redactor.text('token: {"a":"}","c":"x"} rồi'), 'token: *** rồi');
      expect(redactor.text(r'token: {"a":"\"}","c":"x"} rồi'), 'token: *** rồi');
    });

    test('AC-3 không có ngoặc đóng khớp: che tới hết chuỗi', () {
      expect(redactor.text('secret: {"a":{"b":1} còn'), 'secret: ***');
    });

    test('AC-4 không lồng nhau: như cũ', () {
      expect(redactor.text('token: {"a":1} còn'), 'token: *** còn');
      expect(redactor.text('secret: [1,2] còn'), 'secret: *** còn');
    });
  });

  // TASK-190 · TC-T190-23: nội dung bài check-in (community-api §2.12).
  group('bài check-in', () {
    test('body: story, costVnd, distanceMeters đều bị che', () {
      const post = {'story': 'Quán ở đầu ngõ, giá 50k', 'costVnd': 60000, 'distanceMeters': 180, 'rating': 4};
      for (final body in [post, jsonEncode(post)]) {
        for (final isRequest in [true, false]) {
          expect(jsonDecode(redactor.body(body, isRequest: isRequest)!), {
            'story': '***',
            'costVnd': '***',
            'distanceMeters': '***',
            'rating': 4,
          });
        }
      }
    });

    test('chữ thô: lời kể che trọn dòng', () {
      expect(redactor.text('story: Quán ở đầu ngõ, giá 50k'), 'story: ***');
      expect(redactor.text('costVnd: 60000, distanceMeters: 180 rồi'), 'costVnd: ***, distanceMeters: *** rồi');
    });
  });

  // TASK-226 §6 luật 10: khoản chi là dữ liệu riêng của nhóm (expense-api §3.2).
  group('chi tiêu', () {
    test('body: mô tả và mọi số tiền đều bị che, cả hai chiều', () {
      const saved = {
        'expense': {'id': 'e-1', 'amountVnd': 450000, 'category': 'food', 'description': 'Khám bệnh, mua thuốc'},
        'summary': {
          'totalSpentVnd': 450000,
          'expenseCount': 1,
          'budget': {'spendingBudgetVnd': 5000000, 'usedPercent': 9, 'remainingVnd': 4550000, 'threshold': 'none'},
          'byDay': [
            {'date': '2027-01-10', 'spentVnd': 450000},
          ],
        },
      };
      for (final body in [saved, jsonEncode(saved)]) {
        for (final isRequest in [true, false]) {
          expect(jsonDecode(redactor.body(body, isRequest: isRequest)!), {
            'expense': {'id': 'e-1', 'amountVnd': '***', 'category': 'food', 'description': '***'},
            'summary': {
              'totalSpentVnd': '***',
              'expenseCount': 1,
              'budget': {'spendingBudgetVnd': '***', 'usedPercent': 9, 'remainingVnd': '***', 'threshold': 'none'},
              'byDay': [
                {'date': '2027-01-10', 'spentVnd': '***'},
              ],
            },
          });
        }
      }
    });

    test('chữ thô: mô tả che trọn dòng', () {
      expect(redactor.text('description: Khám bệnh, mua thuốc'), 'description: ***');
    });
  });

  // TASK-136: chữ của tin nhắn không được vào bảng log (chat-api §1.4).
  group('TC-T136-28 tin nhắn', () {
    test('thân gửi: che chữ, giữ mã tin', () {
      final out = jsonDecode(redactor.body('{"clientMessageId":"c1","text":"Chào"}', isRequest: true)!);
      expect(out, {'clientMessageId': 'c1', 'text': '***'});
    });

    test('thân trả về: che chữ và dòng xem trước ở mọi tầng', () {
      final out = jsonDecode(redactor.body({
        'data': {
          'messages': [
            {
              'seq': 42,
              'text': 'Chào',
              'replyTo': {'seq': 40, 'preview': 'Đi đâu?'},
            },
          ],
          'lastMessage': {'preview': 'Chào'},
        },
      }, isRequest: false)!);
      expect(out, {
        'data': {
          'messages': [
            {
              'seq': 42,
              'text': '***',
              'replyTo': {'seq': 40, 'preview': '***'},
            },
          ],
          'lastMessage': {'preview': '***'},
        },
      });
    });

    test('chữ tự do: che tới hết dòng', () {
      expect(redactor.text('text: Chào bạn nhé, mai đi'), 'text: ***');
      expect(redactor.text('preview: Chào bạn nhé'), 'preview: ***');
    });
  });

  // Từ khoá, tên và tên người dùng không vào nhật ký (community-api §2.1 "tìm người").
  group('TC-T187-28 tìm người', () {
    test('URL: che từ khoá, giữ limit và offset', () {
      final out = redactor.url(Uri.https('x.example', '/api/app/v1/community/profiles/search', {
        'q': 'bình nguyễn',
        'limit': '20',
        'offset': '0',
      }));
      expect(out, isNot(contains('nguy')));
      expect(out, contains('limit=20'));
      expect(out, contains('offset=0'));
    });

    test('thân trả về: che tên, tên người dùng, ảnh; giữ mã và isFollowing', () {
      final out = jsonDecode(redactor.body({
        'data': [
          {
            'accountId': 'a1',
            'displayName': 'Bình Nguyễn',
            'username': 'binh_ng',
            'avatar': {'mediaId': 'm1', 'url': 'https://x.example/l', 'thumbUrl': 'https://x.example/s'},
            'isFollowing': true,
          },
        ],
      }, isRequest: false)!);
      expect(out, {
        'data': [
          {
            'accountId': 'a1',
            'displayName': '***',
            'username': '***',
            'avatar': {'mediaId': 'm1', 'url': '***', 'thumbUrl': '***'},
            'isFollowing': true,
          },
        ],
      });
    });
  });

  test('TC-T192-29: ảnh của nơi check-in: che URL ký, giữ nguồn để ghi công', () {
    final out = jsonDecode(redactor.body({
      'data': {
        'nearbyPlaces': [
          {
            'placeId': 'p1',
            'coverPhoto': {'url': 'https://img.example/a?sig=1', 'author': 'An', 'sourceUrl': 'https://src.example/a'},
          },
        ],
      },
    }, isRequest: false)!);
    expect(out, {
      'data': {
        'nearbyPlaces': [
          {
            'placeId': 'p1',
            'coverPhoto': {'url': '***', 'author': 'An', 'sourceUrl': 'https://src.example/a'},
          },
        ],
      },
    });
  });

  // TASK-208: lời chào của La Cà có tên điểm đến (assistant-api §2.5).
  group('TC-T208-27 lời chào La Cà', () {
    test('thân JSON: che lời chào, giữ conversationId và hasMore', () {
      final out = jsonDecode(redactor.body({
        'data': {'conversationId': 'c1', 'greeting': 'Chào bạn, chuyến Đà Nẵng nhé', 'hasMore': true},
      }, isRequest: false)!);
      expect(out, {
        'data': {'conversationId': 'c1', 'greeting': '***', 'hasMore': true},
      });
    });

    test('chữ tự do: lời chào có dấu phẩy che tới hết dòng', () {
      expect(redactor.text('greeting: Chào bạn, chuyến Đà Nẵng nhé'), 'greeting: ***');
    });
  });

  group('TASK-029 · ghi chú của hoạt động (itinerary-api v0.21 §3.15)', () {
    test('che ở thân PATCH, PUT và phản hồi; giữ version, ngân sách', () {
      for (final isRequest in [true, false]) {
        final out = jsonDecode(redactor.body({
          'version': 4,
          'budgetVnd': 450000,
          'note': 'Gọi chị Lan, phòng 302',
          'days': [
            {'activities': [{'id': 'a-1', 'note': 'Vé để ở balo'}]},
          ],
        }, isRequest: isRequest)!);
        expect(out, {
          'version': 4,
          'budgetVnd': 450000,
          'note': '***',
          'days': [
            {'activities': [{'id': 'a-1', 'note': '***'}]},
          ],
        });
      }
    });

    test('chữ tự do: che tới hết dòng', () {
      expect(redactor.text('note: Gọi chị Lan, phòng 302'), 'note: ***');
    });
  });

  group('TASK-175 · email liên hệ (account-api §2.14, §3.1)', () {
    const redactor = DebugLogRedactor();

    test('TC-T175-31 · phản hồi và body PUT không còn customToken, email', () {
      final logged = [
        redactor.body({'email': 'an@example.com'}, isRequest: true),
        redactor.body(
          jsonEncode({
            'success': true,
            'data': {
              'customToken': 'eyJ-khong-phai-jwt',
              'verificationEmailSent': true,
              'account': {'id': 'acc-1', 'contactEmail': 'an@example.com', 'contactEmailVerification': 'unverified'},
            },
          }),
          isRequest: false,
        ),
      ].join('\n');
      expect(logged, isNot(contains('an@example.com')));
      expect(logged, isNot(contains('eyJ-khong-phai-jwt')));
      expect(logged, contains('"contactEmailVerification": "unverified"'));
    });

    test('TC-T175-38 · contactEmail có dấu nháy, chữ có dấu: che cả giá trị', () {
      for (final email in ["o'brien@example.com", 'nguyễn@example.com']) {
        final out = jsonDecode(redactor.body({'contactEmail': email}, isRequest: false)!);
        expect(out, {'contactEmail': '***'});
      }
    });
  });
}

class _Patient {
  @override
  String toString() => 'Patient(name: Nguyễn Văn A)';
}
