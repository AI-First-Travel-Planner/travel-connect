import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Kết quả kiểm khoá bản đồ (TASK-031 FR-T031-6).
enum MapKeyStatus {
  /// Kiểu bản đồ và một ô mẫu tải được.
  ok,

  /// Ô mẫu trả 401 hoặc 403: khoá bị từ chối, thử lại không đổi được kết quả.
  keyRejected,

  /// Không có mạng, quá giờ, 404, 429, 5xx, kiểu bản đồ hỏng hoặc không có `tiles`.
  unavailable,
}

typedef MapKeyProber = Future<MapKeyStatus> Function(String key);

const _vietmapStyleBase = 'https://maps.vietmap.vn/maps/styles/';

/// Địa chỉ kiểu bản đồ sáng Vietmap (`tm`). `{key}` được thay bằng khoá `public tile`. Bước kiểm khoá luôn dùng kiểu này.
const vietmapStyleUrlTemplate =
    '${_vietmapStyleBase}tm/style.json?apikey={key}';

/// Địa chỉ kiểu bản đồ theo công tắc tối: `tm` khi sáng, `dm` ("SEA Map Dark", kiểm 27/12/2026) khi tối.
/// Hai hằng số này là nơi duy nhất chứa địa chỉ kiểu.
String vietmapStyleUrl(String key, {bool dark = false}) =>
    '$_vietmapStyleBase${dark ? 'dm' : 'tm'}/style.json?apikey=${Uri.encodeQueryComponent(key)}';

/// Ô cố định dùng để thử khoá.
const _probeTile = (z: 5, x: 25, y: 14);

/// SDK Vietmap không báo lỗi tải: khoá sai thì `style.json` vẫn trả 200 và ô trả 401 mà SDK vẫn báo nạp xong.
/// Lớp này tự hỏi hai yêu cầu để biết khoá có dùng được không.
///
/// Dùng `dart:io` trực tiếp, không dùng client `dio` của app: client đó gắn `Authorization` của người dùng,
/// không được gửi cho Vietmap. Không ghi URL hay khoá vào log, báo lỗi, ngoại lệ.
class MapKeyProbe {
  MapKeyProbe({
    this.styleUrlTemplate = vietmapStyleUrlTemplate,
    this.timeout = const Duration(seconds: 5),
    this.insecureHosts = const {},
  });

  final String styleUrlTemplate;
  final Duration timeout;

  /// Tên máy được phép dùng `http` cho URL ô. Mặc định rỗng: chỉ nhận `https`. Chỉ test đặt vòng lặp cục bộ.
  final Set<String> insecureHosts;

  Future<MapKeyStatus> check(String key) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final styleUrl = Uri.parse(
        styleUrlTemplate.replaceFirst('{key}', Uri.encodeQueryComponent(key)),
      );
      final style = await _get(client, styleUrl, readBody: true);
      if (style.status != 200) {
        return MapKeyStatus.unavailable;
      }

      final template = _firstTileTemplate(style.body);
      if (template == null) {
        return MapKeyStatus.unavailable;
      }
      final tileUrl = template
          .replaceAll('{z}', '${_probeTile.z}')
          .replaceAll('{x}', '${_probeTile.x}')
          .replaceAll('{y}', '${_probeTile.y}');
      final uri = Uri.tryParse(tileUrl);
      if (uri == null || !_isAllowedScheme(uri)) {
        return MapKeyStatus.unavailable;
      }

      final tile = await _get(client, uri, readBody: false);
      if (tile.status == 401 || tile.status == 403) {
        return MapKeyStatus.keyRejected;
      }
      if (tile.status >= 200 && tile.status < 300) {
        return MapKeyStatus.ok;
      }
      return MapKeyStatus.unavailable;
    } catch (_) {
      // Mọi lỗi (mạng, quá giờ, JSON hỏng) đều là "không dùng được lúc này"; không đưa nguyên văn ra ngoài vì có thể chứa URL.
      return MapKeyStatus.unavailable;
    } finally {
      client.close(force: true);
    }
  }

  /// Một hạn chót cho cả yêu cầu (kết nối, tiêu đề, thân), không cho từng pha. Quá giờ thì ném `TimeoutException`
  /// và `check` đóng kết nối ngay.
  Future<({int status, String body})> _get(
    HttpClient client,
    Uri uri, {
    required bool readBody,
  }) {
    return (() async {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (!readBody) {
        await response.drain<void>();
        return (status: response.statusCode, body: '');
      }
      final body = await response.transform(utf8.decoder).join();
      return (status: response.statusCode, body: body);
    })().timeout(timeout);
  }

  /// Mẫu URL ô đến từ máy chủ nên chỉ nhận `https`; `http` chỉ cho tên máy trong [insecureHosts].
  bool _isAllowedScheme(Uri uri) {
    if (uri.isScheme('https')) {
      return true;
    }
    return uri.isScheme('http') && insecureHosts.contains(uri.host);
  }

  /// Mẫu URL ô của nguồn vector đầu tiên có `tiles`.
  String? _firstTileTemplate(String body) {
    final json = jsonDecode(body);
    if (json is! Map) return null;
    final sources = json['sources'];
    if (sources is! Map) return null;
    for (final source in sources.values) {
      if (source is! Map || source['type'] != 'vector') {
        continue;
      }
      final tiles = source['tiles'];
      if (tiles is List && tiles.isNotEmpty && tiles.first is String) {
        return tiles.first as String;
      }
    }
    return null;
  }
}
