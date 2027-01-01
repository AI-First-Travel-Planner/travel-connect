import '../network/api_client.dart';
import '../result/result.dart';

abstract final class RealtimePaths {
  static const tickets = '/api/app/v1/realtime/tickets';
  static const socket = '/api/app/v1/realtime/socket';
}

/// Xin vé nối WebSocket (`realtime-api.md` §2.1). Vé là bí mật, sống 30 giây, dùng một lần: không giữ, không ghi log.
class RealtimeTicketApi {
  const RealtimeTicketApi(this._client);

  final ApiClient _client;

  /// Trả địa chỉ nối đã gắn vé.
  Future<Result<Uri>> issue(String deviceId) => _client.postWithoutIdempotency(
        RealtimePaths.tickets,
        body: {'deviceId': deviceId},
        parse: (data) {
          final json = data as Map<String, dynamic>;
          return _socketUrl(json['url'] as String).replace(queryParameters: {'ticket': json['ticket'] as String});
        },
      );

  /// Chỉ gửi vé tới đúng máy chủ app đang gọi, qua WSS (§1). Sai thì ném lỗi, [ApiClient] coi là lỗi máy chủ.
  Uri _socketUrl(String raw) {
    final url = Uri.parse(raw);
    final api = Uri.parse(_client.dio.options.baseUrl);
    final trusted = url.isScheme('wss') &&
        api.isScheme('https') &&
        url.host == api.host &&
        (url.hasPort ? url.port : 443) == api.port &&
        url.path == RealtimePaths.socket &&
        url.userInfo.isEmpty &&
        !url.hasQuery &&
        !url.hasFragment;
    if (!trusted) throw const FormatException('địa chỉ socket không hợp lệ');
    return url;
  }
}
