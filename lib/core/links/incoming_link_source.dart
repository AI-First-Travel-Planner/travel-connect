import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _tripLink = RegExp(r'^travelconnect://s/([A-Za-z0-9_-]{1,128})$');

/// Token trong `travelconnect://s/{linkToken}` (TASK-195 FR-T195-2). Sai dạng thì `null`.
String? tripLinkTokenOf(String link) => _tripLink.firstMatch(link)?[1];

/// Đường dẫn mở app từ bên ngoài. Token mang quyền xem chuyến: không ghi nhật ký (NFR-02).
abstract interface class IncomingLinkSource {
  /// Token của link chia sẻ chuyến: link đã mở app rồi tới các link nhận khi app đang chạy, mỗi link một lần.
  Stream<String> get tripTokens;
}

/// Kênh ở `MainActivity`: native giữ đường dẫn tới khi `take`, có đường dẫn mới thì gọi `arrived`.
class ChannelIncomingLinkSource implements IncomingLinkSource {
  const ChannelIncomingLinkSource();

  static const _channel = MethodChannel('vn.travelconnect.app/links');

  @override
  Stream<String> get tripTokens {
    final tokens = StreamController<String>();
    Future<void> take() async {
      final link = await _take();
      final token = link == null ? null : tripLinkTokenOf(link);
      if (token != null) tokens.add(token);
    }

    tokens
      ..onListen = () {
        _channel.setMethodCallHandler((call) async {
          if (call.method == 'arrived') await take();
        });
        unawaited(take());
      }
      ..onCancel = () => _channel.setMethodCallHandler(null);
    return tokens.stream;
  }

  Future<String?> _take() async {
    try {
      return await _channel.invokeMethod<String>('take');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}

final incomingLinkSourceProvider = Provider<IncomingLinkSource>((_) => const ChannelIncomingLinkSource());
