import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'shake_detector.dart';

/// Thông tin máy và bản app cho phần đầu tệp chia sẻ.
class DeviceInfo {
  const DeviceInfo({this.model = '-', this.osVersion = '-', this.appVersion = '-'});

  final String model;
  final String osVersion;

  /// `1.0.0+10`.
  final String appVersion;
}

/// Cầu nối Android (`android/app/src/debugTools/`), chỉ có ở bản dev và staging. Máy không có cảm biến hoặc
/// không phải Android thì luồng rỗng, không ném lỗi.
class DebugToolsChannel {
  const DebugToolsChannel();

  static const _shake = EventChannel('vn.travelconnect.app/debug_tools/shake');
  static const _device = MethodChannel('vn.travelconnect.app/debug_tools/device');

  /// Mẫu gia tốc thô, Android gửi `[x, y, z, epochMs]`.
  Stream<AccelSample> samples() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return const Stream.empty();
    return _shake
        .receiveBroadcastStream()
        .handleError((Object _) {}, test: (e) => e is PlatformException)
        .map(_parse)
        .where((s) => s != null)
        .cast<AccelSample>();
  }

  Future<DeviceInfo> deviceInfo() async {
    try {
      final info = await _device.invokeMapMethod<String, String>('info');
      return DeviceInfo(
        model: info?['model'] ?? '-',
        osVersion: info?['osVersion'] ?? '-',
        appVersion: info?['appVersion'] ?? '-',
      );
    } on PlatformException {
      return const DeviceInfo();
    } on MissingPluginException {
      return const DeviceInfo();
    }
  }

  static AccelSample? _parse(Object? event) => switch (event) {
        [final num x, final num y, final num z, final num epochMs] => AccelSample(
            x.toDouble(),
            y.toDouble(),
            z.toDouble(),
            DateTime.fromMillisecondsSinceEpoch(epochMs.toInt()),
          ),
        _ => null,
      };
}
