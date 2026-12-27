import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/format/log_format.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';

DebugLogEntry _net(
  NetworkDetail n, {
  int id = 1,
  DebugLogLevel level = DebugLogLevel.info,
}) => DebugLogEntry(
  id: id,
  timestamp: DateTime(2026, 9, 15, 10, 22, 31, 120),
  level: level,
  category: DebugLogCategory.network,
  title: n.url,
  detail: n.url,
  tag: 'dio',
  network: n,
);

const _base = 'https://api.test';

void main() {
  group('curl', () {
    test('method · URL · header (đã che) · body JSON gọn một dòng', () {
      const n = NetworkDetail(
        method: 'POST',
        url: '$_base/content/x?lang=vi',
        requestHeaders: {
          'Authorization': '***',
          'Content-Type': 'application/json',
          'content-length': '12',
        },
        requestBody: '{\n  "a": 1,\n  "b": "x"\n}',
      );
      expect(
        LogFormat.curl(n),
        "curl -X POST '$_base/content/x?lang=vi' \\\n"
        "  -H 'Authorization: ***' \\\n"
        "  -H 'Content-Type: application/json' \\\n"
        '  --data-raw \'{"a":1,"b":"x"}\'',
      );
    });

    test('nháy đơn trong giá trị được escape kiểu shell', () {
      const n = NetworkDetail(
        method: 'GET',
        url: "$_base/x?q=it's",
        requestHeaders: {},
      );
      expect(LogFormat.curl(n), "curl -X GET '$_base/x?q=it'\\''s'");
    });

    test(
      'body vẫn vào cURL (đã redact trước khi lưu)',
      () {
        const n = NetworkDetail(
          method: 'PUT',
          url: '$_base/account/me',
          requestHeaders: {},
          requestBody: '{"fullName":"Nguyễn Văn A"}',
        );
        final curl = LogFormat.curl(n);
        expect(curl, contains('Nguyễn Văn A'));
        expect(curl, isNot(contains('<omitted')));
      },
    );
  });

  group('exportMarkdown', () {
    final header = {'App': 'Travel Connect Stag', 'Flavor': 'staging'};
    final exportedAt = DateTime(2026, 9, 15, 10, 24, 5, 12);

    test('bảng thông tin máy + mỗi entry một <details>, cũ nhất trước', () {
      final newer = _net(
        const NetworkDetail(
          method: 'GET',
          url: '$_base/content/b',
          requestHeaders: {},
          statusCode: 200,
          durationMs: 142,
        ),
        id: 2,
      );
      final older = _net(
        const NetworkDetail(
          method: 'GET',
          url: '$_base/content/a',
          requestHeaders: {},
          statusCode: 200,
          durationMs: 9,
        ),
      );
      final md = LogFormat.exportMarkdown(
        entries: [newer, older],
        header: header,
        exportedAt: exportedAt,
      );
      expect(md, startsWith('# Travel Connect — debug log\n'));
      expect(md, contains('| Flavor | staging |'));
      expect(md, contains('| Exported | 2026-09-15 10:24:05.012 |'));
      expect(md, contains('| Entries | 2 (oldest first) |'));
      expect('<details>'.allMatches(md).length, 2);
      expect('</details>'.allMatches(md).length, 2);
      expect(
        md,
        contains(
          '<summary>#1 · 10:22:31.120 · INFO · GET 200 · 9 ms · '
          '/content/a</summary>',
        ),
      );
      expect(md.indexOf('content/a'), lessThan(md.indexOf('content/b')));
    });

    test('body hai chiều đều thành khối ```json', () {
      final public = _net(
        const NetworkDetail(
          method: 'GET',
          url: '$_base/content/x',
          requestHeaders: {},
          statusCode: 200,
          responseBody: '{\n  "id": "pl-01"\n}',
        ),
      );
      final private = _net(
        const NetworkDetail(
          method: 'POST',
          url: '$_base/trip/trips',
          requestHeaders: {},
          requestBody: '{\n  "tripId": "t-1"\n}',
          statusCode: 422,
          responseBody:
              '{\n  "error": {\n    "code": "TRIP_VERSION_CONFLICT",\n'
              '    "message": "Chuyến đã được sửa ở máy khác"\n  }\n}',
        ),
        id: 2,
        level: DebugLogLevel.warning,
      );
      final md = LogFormat.exportMarkdown(
        entries: [public, private],
        header: header,
        exportedAt: exportedAt,
      );
      expect(
        md,
        contains('**Response body**\n\n```json\n{\n  "id": "pl-01"\n}\n```'),
      );
      expect(md, contains('"tripId": "t-1"'));
      expect(md, contains('TRIP_VERSION_CONFLICT'));
      expect(md, contains('Chuyến đã được sửa ở máy khác'));
      expect(md, isNot(contains('<omitted')));
    });

    test('fence dài hơn chuỗi backtick trong nội dung (body chat AI)', () {
      final e = DebugLogEntry(
        id: 1,
        timestamp: DateTime(2026),
        level: DebugLogLevel.info,
        category: DebugLogCategory.console,
        title: 'md',
        detail: 'trước\n```dart\ncode\n```\nsau',
      );
      final md = LogFormat.entryMarkdown(e, collapsible: true);
      expect(md, contains('````\ntrước\n```dart'));
      expect(md, contains('```\nsau\n````'));
    });

    test('<summary> escape < > &', () {
      final e = DebugLogEntry(
        id: 1,
        timestamp: DateTime(2026),
        level: DebugLogLevel.error,
        category: DebugLogCategory.error,
        title: 'Type: a<b> & c',
        detail: 'a<b> & c',
        errorType: 'Type',
      );
      expect(
        LogFormat.entryMarkdown(e, collapsible: true),
        contains('Type: a&lt;b&gt; &amp; c</summary>'),
      );
    });

    test('ô bảng escape |', () {
      final md = LogFormat.exportMarkdown(
        entries: const [],
        header: {'Device': 'a|b'},
        exportedAt: exportedAt,
      );
      expect(md, contains(r'| Device | a\|b |'));
    });

    test('copy entry (không collapsible) dùng tiêu đề ###, không thẻ HTML', () {
      final md = LogFormat.entryMarkdown(
        _net(
          const NetworkDetail(
            method: 'GET',
            url: '$_base/content/a',
            requestHeaders: {},
          ),
        ),
      );
      expect(md, startsWith('### #1 · 10:22:31.120 · INFO · GET pending'));
      expect(md, isNot(contains('<details>')));
    });
  });

  test('exportFileName = applogs_yyyyMMdd_HHmmss.txt', () {
    expect(
      LogFormat.exportFileName(DateTime(2026, 9, 5, 7, 3, 9)),
      'applogs_20260905_070309.txt',
    );
  });
}
