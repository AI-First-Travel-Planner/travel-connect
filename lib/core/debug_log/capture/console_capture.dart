import 'package:flutter/foundation.dart';

import '../logger/debug_logger.dart';
import '../model/debug_log_entry.dart';

/// Chép mọi dòng `debugPrint` vào log; dòng gốc vẫn in như cũ.
abstract final class ConsoleCapture {
  static bool _installed = false;

  /// Cài một lần; gọi lần hai không làm gì.
  static void install(DebugLogger logger) {
    if (_installed) return;
    _installed = true;
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) logger.log(message, level: DebugLogLevel.debug, tag: 'debugPrint');
      original(message, wrapWidth: wrapWidth);
    };
  }
}
