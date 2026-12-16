import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../presentation/email_link_screen.dart';

/// Liên kết xác minh email mở lại Travel Connect: travelconnect://auth/verify?token=...
class EmailDeepLink {
  const EmailDeepLink(this.kind, this.token);

  final EmailLinkKind kind;
  final String token;

  /// Đọc liên kết từ URI; trả null khi không phải liên kết của Travel Connect.
  static EmailDeepLink? parse(String? uri) {
    if (uri == null) return null;
    final link = Uri.tryParse(uri);
    if (link == null || link.scheme != 'travelconnect') return null;
    final token = link.queryParameters['token'];
    if (token == null || token.isEmpty) return null;
    final kind = link.pathSegments.contains('reset') ? EmailLinkKind.reset : EmailLinkKind.verify;
    return EmailDeepLink(kind, token);
  }
}

/// Nhận liên kết từ hệ điều hành (Android hiện tại; nền khác chưa nối).
class DeepLinkService {
  DeepLinkService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('travel_connect/deep_link');

  final MethodChannel _channel;
  final _links = StreamController<EmailDeepLink>.broadcast();
  bool _listening = false;

  bool get _supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Liên kết đã mở ứng dụng lần đầu, nếu có.
  Future<EmailDeepLink?> initialLink() async {
    if (kIsWeb) return _webLink(Uri.base);
    if (!_supported) return null;
    try {
      return EmailDeepLink.parse(await _channel.invokeMethod<String>('getInitialLink'));
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Trên web, liên kết trong email mở tab mới: /?kind=verify&token=...
  EmailDeepLink? _webLink(Uri uri) {
    final token = uri.queryParameters['token'];
    if (token == null || token.isEmpty) return null;
    final kind = uri.queryParameters['kind'] == 'reset' ? EmailLinkKind.reset : EmailLinkKind.verify;
    return EmailDeepLink(kind, token);
  }

  /// Liên kết mở tới khi ứng dụng đang chạy.
  Stream<EmailDeepLink> links() {
    if (_supported && !_listening) {
      _listening = true;
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onLink') {
          final link = EmailDeepLink.parse(call.arguments as String?);
          if (link != null) _links.add(link);
        }
        return null;
      });
    }
    return _links.stream;
  }

  void dispose() {
    _links.close();
  }
}
