import 'package:flutter/services.dart';

/// Kênh ở `MainActivity`, có ở mọi flavor.
const _channel = MethodChannel('vn.travelconnect.app/app_info');

/// `versionName` của gói dạng `X.Y.Z`, bỏ phần `+build`. Không đọc được thì `null`.
Future<String?> readAppVersion() async {
  try {
    final name = await _channel.invokeMethod<String>('versionName');
    final version = name?.split('+').first.trim();
    return version == null || version.isEmpty ? null : version;
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}
