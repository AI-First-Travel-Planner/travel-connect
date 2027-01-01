import 'dart:convert';
import 'dart:typed_data';

/// Che giá trị nhạy cảm trước khi lưu vào bộ nhớ: giữ tên khoá, thay giá trị bằng [mask].
///
/// - [headerKeys], [exactKeys], [requestOnlyKeys]: khoá khớp nguyên tên, không phân biệt hoa thường, bỏ `-` và `_`.
/// - [keyPatterns]: khoá chứa mẫu, vd `accessToken`, `x-api-key`.
/// - [text]: che theo giá trị trong mọi chuỗi (email, số điện thoại, token, toạ độ), kể cả khoá lạ và chữ tự do.
class DebugLogRedactor {
  /// Tạo redactor; mọi danh sách đều cấu hình được.
  const DebugLogRedactor({
    this.headerKeys = defaultHeaderKeys,
    this.keyPatterns = defaultKeyPatterns,
    this.exactKeys = defaultExactKeys,
    this.requestOnlyKeys = const {'code'},
    this.maxBodyChars = 32 * 1024,
  });

  /// Giá trị thay thế.
  static const String mask = '***';

  /// Header credential mặc định.
  static const Set<String> defaultHeaderKeys = <String>{
    'authorization',
    'cookie',
    'set-cookie',
  };

  /// Pattern khoá mặc định.
  static const List<String> defaultKeyPatterns = <String>[
    'password',
    'token',
    'secret',
    'apikey',
  ];

  /// Email, điện thoại, vị trí (00-authority §D). Toạ độ của địa điểm cũng che vì không phân biệt được với vị trí
  /// của người dùng.
  static const Set<String> defaultExactKeys = {
    'email',
    // Email liên hệ (account-api §3.1, TASK-175): che theo khoá, vì email có dấu nháy hoặc chữ có dấu còn lộ phần đầu.
    'contactemail',
    'phone',
    'phonenumber',
    'address',
    'lat',
    'lng',
    'lon',
    'latitude',
    'longitude',
    'coordinate',
    'coordinates',
    'location',
    'geo',
    'otp',
    // URL ảnh ký mang quyền đọc ảnh (ADR-E11 mục 5, TASK-146). Liên kết công khai như sourceUrl không khớp nên vẫn giữ.
    'url',
    'thumburl',
    // `upload.fields`: tham số ký tải ảnh lên kho, bí mật ngắn hạn (media-api §2.1, TASK-151).
    'fields',
    // Link chia sẻ chuyến `{WEB_BASE_URL}/s/{linkToken}` mang quyền xem chuyến (community-api §3.3, BUG-032).
    'linkurl',
    // Lời kể của chủ chuyến trên bài Khám phá (community-api §3.3, TASK-049 AC-15).
    'caption',
    // Bài check-in: lời kể, số tiền, khoảng cách tới từng nơi (đủ để tính ra chỗ đứng) (community-api §2.12, TASK-190).
    'story',
    'costvnd',
    'distancemeters',
    // Khoản chi của chuyến: mô tả và mọi số tiền (expense-api §3, TASK-226). Che luôn mô tả, số tiền của route khác.
    'description',
    'amountvnd',
    'spentvnd',
    'totalspentvnd',
    'spendingbudgetvnd',
    'remainingvnd',
    // Chữ của tin nhắn và dòng xem trước (chat-api §1.4, TASK-136). Che luôn lời hỏi La Cà, giới thiệu địa điểm.
    'text',
    'preview',
    // Lời chào của La Cà có tên điểm đến (assistant-api §2.5, TASK-208).
    'greeting',
    // Từ khoá tìm trong trò chuyện (chat-api §1.4, TASK-196). Che luôn từ khoá tìm địa điểm, điểm đến.
    'q',
    // Lời đánh giá, bình luận và tên người viết (community-api §3.2, §3.6, §3.10, BUG-046).
    'content',
    'displayname',
    // Ghi chú của hoạt động có thể chứa thông tin cá nhân (itinerary-api §3.15, TASK-029).
    'note',
    // Tên người dùng là PII (community-api §3.1, BUG-058). Đi cùng nhau thêm tên Trưởng nhóm, tên chuyến, link có mã tham
    // gia (collab-api §3, TASK-037).
    'username',
    'ownername',
    'triptitle',
    'joinurl',
    // Vé nối WebSocket, ai có vé thì nhận được tin nhắn (realtime-api §1, TASK-199).
    'ticket',
  };

  /// Địa chỉ, tên, lời viết, tin nhắn (và mật khẩu) không có nháy thì có thể chứa dấu cách, dấu phẩy: che tới hết dòng.
  static const Set<String> _wholeLineKeys = {
    'address',
    'location',
    'caption',
    'text',
    'preview',
    'story',
    'description',
    'greeting',
    'content',
    'displayname',
    'ownername',
    'triptitle',
    'note',
  };

  /// Khoá có giá trị là URL: che tới khoảng trắng vì query có `&`, `;`.
  static const Set<String> _urlKeys = {'url', 'thumburl', 'linkurl', 'joinurl'};

  /// Token của link chia sẻ chuyến (mang quyền xem chuyến, TASK-195), mã tham gia ở `/j/` (TASK-037) và tên người dùng
  /// (BUG-058) nằm ngay trong đường dẫn. `/s/` gồm cả `https://…/s/`, `travelconnect://s/`, `intent://s/` (TASK-235).
  static final RegExp _secretSegment =
      RegExp(r'''(/by-link/|/by-username/|/usernames/|/s/|/j/)[^\s/?#&"'<>,;)\]}]+''');
  static final RegExp _bearer = RegExp(r'''\bBearer\s+[^\s,"']+''', caseSensitive: false);
  static final RegExp _jwt = RegExp(r'\beyJ[\w-]+\.[\w-]+(?:\.[\w-]*)?');
  static final RegExp _email = RegExp(r'[\w.+-]+(?:@|%40)[\w-]+(?:\.[\w-]+)+');

  /// Nhánh đầu nhận UUID để bỏ qua: vài đoạn của UUID trông như số điện thoại.
  static final RegExp _phone = RegExp(
    r'\b[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}\b'
    r'|((?<![\d.])(?:\+?84(?:[ .()-]{0,2}\d){8,10}|\(?0(?!\.\d{4})(?:[ .()-]{0,2}\d){9,10})(?!\w))',
  );
  static final RegExp _latLng = RegExp(r'-?\d{1,3}\.\d{3,}\s*,\s*-?\d{1,3}\.\d{3,}');
  static final RegExp _key = RegExp(r'''(["']?)([A-Za-z][\w-]*)\1\s*[:=]\s*''');
  static final RegExp _restOfLine = RegExp(r'''[^"'\[{\n][^\n]*''');
  static final RegExp _untilSpace = RegExp(r'''[^\s"'\[{]\S*''');
  /// Giá trị có nháy bỏ qua nháy đã thoát bằng `\` (BUG-033), nếu không phần sau `\"` lộ ra.
  static final RegExp _value = RegExp(
    r'''"(?:[^"\\]|\\.)*(?:"|\\)?|'(?:[^'\\]|\\.)*(?:'|\\)?|[^\s,;&}\])]+''',
  );

  /// Header che theo tên chính xác (so chữ thường).
  final Set<String> headerKeys;

  /// Pattern khoá (so chữ thường, bỏ `-`/`_`).
  final List<String> keyPatterns;

  /// Khoá che ở cả hai chiều. Ghi chữ thường, không `-` hay `_`.
  final Set<String> exactKeys;

  /// Khoá chỉ che ở chiều gửi: `code` gửi đi có thể là mã OTP, còn trả về là mã lỗi cần đọc.
  final Set<String> requestOnlyKeys;

  /// Trần độ dài một body đã lưu — chặn bộ nhớ: tối đa
  /// `capacity × 2 × maxBodyChars` ký tự cho cả buffer.
  final int maxBodyChars;

  /// Che trong chữ tự do: cặp `khoá: giá trị` có khoá nhạy cảm, rồi các giá trị nhận ra được.
  /// Che theo giá trị trước: che theo khoá trước sẽ cắt đôi số điện thoại, cặp toạ độ và để sót phần đuôi.
  String text(String raw) => _maskPairs(_maskValue(raw.replaceAll(_bearer, 'Bearer $mask')));

  /// Chỉ bỏ qua phần giá trị khi khoá nhạy cảm: `Bad state: token: x` phải xét tiếp `token` sau `state`.
  String _maskPairs(String raw) {
    final out = StringBuffer();
    var last = 0;
    for (final key in _key.allMatches(raw)) {
      if (key.start < last || !isSensitiveKey(key[2]!)) continue;
      final name = _normalize(key[2]!);
      final wholeLine = _wholeLineKeys.contains(name) || name.contains('password');
      // URL ký có `&`, `;` trong phần query: che tới khoảng trắng, nếu không chữ ký còn sót lại.
      final free = wholeLine ? _restOfLine : (_urlKeys.contains(name) ? _untilSpace : null);
      // Giá trị `{…}`, `[…]` có thể lồng nhau: đếm ngoặc thay vì dừng ở ngoặc đóng đầu tiên (BUG-035).
      final bracket = key.end < raw.length && (raw[key.end] == '{' || raw[key.end] == '[');
      final value = bracket ? null : (free?.matchAsPrefix(raw, key.end) ?? _value.matchAsPrefix(raw, key.end));
      if (!bracket && value == null) continue;
      out
        ..write(raw.substring(last, key.end))
        ..write(mask);
      last = bracket ? _bracketEnd(raw, key.end) : value!.end;
    }
    return (out..write(raw.substring(last))).toString();
  }

  /// Vị trí ngay sau ngoặc đóng khớp với ngoặc mở ở [start]. Ngoặc trong chuỗi có nháy không tính, nháy thoát
  /// bằng `\` không đóng chuỗi. Thiếu ngoặc đóng thì tới hết [raw].
  static int _bracketEnd(String raw, int start) {
    var depth = 0;
    String? quote;
    for (var i = start; i < raw.length; i++) {
      final c = raw[i];
      if (quote != null) {
        if (c == r'\') {
          i++;
        } else if (c == quote) {
          quote = null;
        }
        continue;
      }
      switch (c) {
        case '"' || "'":
          quote = c;
        case '{' || '[':
          depth++;
        case '}' || ']':
          if (--depth == 0) return i + 1;
      }
    }
    return raw.length;
  }

  static final RegExp _separators = RegExp('[-_]');
  static const JsonEncoder _pretty = JsonEncoder.withIndent(
    '  ',
    _unencodable,
  );

  /// Khoá [key] có phải khoá nhạy cảm không.
  bool isSensitiveKey(String key, {bool isRequest = false}) {
    final normalized = _normalize(key);
    if (exactKeys.contains(normalized)) return true;
    if (isRequest && requestOnlyKeys.contains(normalized)) return true;
    return keyPatterns.any((p) => normalized.contains(_normalize(p)));
  }

  /// Header đã che, giá trị list gộp bằng `, `.
  Map<String, String> headers(Map<String, Object?> raw) => <String, String>{
    for (final MapEntry(:key, :value) in raw.entries)
      key: _isSensitiveHeader(key) ? mask : _maskValue(_headerValue(value)),
  };

  /// URL với giá trị query nhạy cảm đã che.
  ///
  /// Sửa trên chuỗi query gốc thay vì `replace(queryParameters:)`: cách đó
  /// mã hoá lại mọi tham số ⇒ `***` thành `%2A%2A%2A` và tham số không nhạy
  /// cảm cũng đổi mặt so với request thật.
  String url(Uri uri) {
    final base = _maskValue(uri.hasQuery ? uri.toString().split('?').first : uri.toString());
    if (uri.query.isEmpty) return base;
    final query = uri.query
        .split('&')
        .map((pair) {
          final eq = pair.indexOf('=');
          final rawKey = eq < 0 ? pair : pair.substring(0, eq);
          final key = Uri.decodeQueryComponent(rawKey);
          final value = eq < 0
              ? ''
              : Uri.decodeQueryComponent(pair.substring(eq + 1));
          final masked = isSensitiveKey(key) || _maskValue(value) != value;
          return masked ? '$rawKey=$mask' : pair;
        })
        .join('&');
    return '$base?$query';
  }

  /// Body đã che, JSON thụt 2 cách khi parse được, cắt ở [maxBodyChars].
  String? body(Object? data, {required bool isRequest}) {
    if (data == null) return null;
    final out = switch (data) {
      final String s => _stringBody(s, isRequest: isRequest),
      TypedData(:final lengthInBytes) => '<binary $lengthInBytes bytes>',
      Stream<Object?>() => '<stream>',
      Map<Object?, Object?>() || List<Object?>() => _pretty.convert(
        _redact(data, isRequest: isRequest),
      ),
      _ => '<${data.runtimeType}>',
    };
    return _truncate(out);
  }

  /// Đi đệ quy Map/List, che theo khoá và theo giá trị.
  Object? _redact(Object? node, {required bool isRequest}) => switch (node) {
    final Map<Object?, Object?> map => <String, Object?>{
      for (final MapEntry(:key, :value) in map.entries)
        '$key': isSensitiveKey('$key', isRequest: isRequest) || _isPrivateIn(map, '$key', isRequest: isRequest)
            ? mask
            : _redact(value, isRequest: isRequest),
    },
    final List<Object?> list => [
      for (final item in list) _redact(item, isRequest: isRequest),
    ],
    final String value => text(value),
    _ => node,
  };

  /// Khoá thường chỉ riêng tư ở vài đối tượng của `collab-api` (TASK-037): `name` của thành viên chuyến, và khi là trường
  /// duy nhất gửi đi lúc thêm người chỉ có tên; `code` là mã tham gia khi đi cùng `joinUrl`, còn lại là mã lỗi.
  /// `title`, `body` của thông báo (`notification-api` §3.1) và `title` của hội thoại (`chat-api`) có tên người.
  static bool _isPrivateIn(Map<Object?, Object?> map, String key, {required bool isRequest}) => switch (key) {
    'name' => map.containsKey('isMe') || (isRequest && map.length == 1),
    'code' => map.containsKey('joinUrl'),
    'title' => map.containsKey('target') || map.containsKey('participants'),
    'body' => map.containsKey('target'),
    _ => false,
  };

  String _stringBody(String raw, {required bool isRequest}) {
    final trimmed = raw.trimLeft();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      try {
        return _pretty.convert(
          _redact(jsonDecode(raw), isRequest: isRequest),
        );
      } on FormatException {
        // Không phải JSON hợp lệ ⇒ rơi xuống nhánh chuỗi thô.
      }
    }
    if (_looksFormEncoded(raw)) {
      try {
        return Uri.splitQueryString(raw).entries
          .map((e) {
            final sensitive = isSensitiveKey(e.key, isRequest: isRequest);
            return '${e.key}=${sensitive ? mask : _maskValue(e.value)}';
          })
          .join('&');
      } on ArgumentError {
        // Mã % sai: coi như chữ thô.
      }
    }
    return text(raw);
  }

  bool _isSensitiveHeader(String key) =>
      headerKeys.contains(key.toLowerCase()) || isSensitiveKey(key);

  String _maskValue(String value) => value
      .replaceAllMapped(_secretSegment, (m) => '${m[1]}$mask')
      .replaceAll(_jwt, mask)
      .replaceAll(_email, mask)
      .replaceAll(_latLng, mask)
      .replaceAllMapped(_phone, (m) => m[1] == null ? m[0]! : mask);

  String _truncate(String text) {
    if (text.length <= maxBodyChars) return text;
    final cut = text.length - maxBodyChars;
    return '${text.substring(0, maxBodyChars)}\n… <truncated $cut chars>';
  }

  static String _headerValue(Object? value) => switch (value) {
    final List<Object?> list => list.join(', '),
    null => '',
    _ => '$value',
  };

  static String _normalize(String key) =>
      key.toLowerCase().replaceAll(_separators, '');

  static bool _looksFormEncoded(String raw) =>
      RegExp(r'^[\w.%+-]+=\S*$').hasMatch(raw);

  /// Không gọi `toString()` của đối tượng lạ: có thể in nguyên dữ liệu cá nhân.
  static Object? _unencodable(Object? value) => '<${value.runtimeType}>';
}
