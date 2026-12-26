import 'package:flutter/foundation.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';

/// Móc bắt lỗi toàn cục — **nối** vào handler đang có, không thay thế.
///
/// Zone (`runZonedGuarded`) thuộc về `bootstrap`; lỗi zone đi vào qua
/// [DebugLogger.recordError] với `source: 'zone'` (xem `DebugLogKit`).
abstract final class ErrorCapture {
  static bool _installed = false;

  /// Cài một lần; gọi lần hai là no-op.
  static void install(DebugLogger logger) {
    if (_installed) return;
    _installed = true;

    final previousFlutter = FlutterError.onError;
    FlutterError.onError = (details) {
      logger
        ..recordError(
          details.exception,
          details.stack,
          source: 'flutter',
          context: details.context?.toDescription(),
        )
        // Handler gốc in lại lỗi qua `debugPrint` ⇒ tắt console capture lúc
        // đó, không thì một lỗi thành hai entry.
        ..muteConsoleDuring(
          () => (previousFlutter ?? FlutterError.presentError)(details),
        );
    };

    final dispatcher = PlatformDispatcher.instance;
    final previousPlatform = dispatcher.onError;
    dispatcher.onError = (error, stack) {
      logger.recordError(error, stack, source: 'platform');
      return previousPlatform?.call(error, stack) ?? false;
    };
  }
}
