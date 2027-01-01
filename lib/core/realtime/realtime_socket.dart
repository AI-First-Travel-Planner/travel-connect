import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

/// Một kết nối WebSocket đã mở. Nơi duy nhất import `web_socket_channel` (ADR-AP-06).
abstract interface class RealtimeConnection {
  /// Khung chữ máy chủ gửi; kết thúc khi kết nối đóng. Không phát lỗi.
  Stream<String> get frames;

  /// Mã đóng của máy chủ, có sau khi [frames] kết thúc; `null` là rớt mạng.
  int? get closeCode;

  void send(String frame);

  /// Đóng bình thường (`1000`).
  void close();
}

/// Trả `null` khi không nối được. Không ném lỗi và không kèm lý do: lỗi bắt tay của thư viện có cả URL chứa vé.
typedef RealtimeConnector = Future<RealtimeConnection?> Function(Uri url);

const _connectTimeout = Duration(seconds: 15);

Future<RealtimeConnection?> connectRealtimeSocket(Uri url) async {
  WebSocketChannel? channel;
  try {
    channel = WebSocketChannel.connect(url);
    await channel.ready.timeout(_connectTimeout);
    return _ChannelConnection(channel);
  } catch (_) {
    if (channel != null) _close(channel);
    return null;
  }
}

void _close(WebSocketChannel channel) => unawaited(channel.sink.close(1000).then<void>((_) {}, onError: (_) {}));

class _ChannelConnection implements RealtimeConnection {
  _ChannelConnection(this._channel);

  final WebSocketChannel _channel;

  @override
  late final Stream<String> frames =
      _channel.stream.handleError((_) {}).where((frame) => frame is String).cast<String>();

  @override
  int? get closeCode => _channel.closeCode;

  @override
  void send(String frame) => _channel.sink.add(frame);

  @override
  void close() => _close(_channel);
}
