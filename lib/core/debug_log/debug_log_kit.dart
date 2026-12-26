import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import '../di/debug_hooks.dart';
import 'capture/console_capture.dart';
import 'capture/debug_log_interceptor.dart';
import 'capture/error_capture.dart';
import 'capture/screen_tracker.dart';
import 'export/log_exporter.dart';
import 'logger/debug_logger.dart';
import 'shake/shake_detector.dart';
import 'shake/shake_detector_wrapper.dart';
import 'ui/debug_log_overlay.dart';

/// Màn log mở bằng lắc máy. Chỉ `main_dev.dart` và `main_staging.dart` được import.
class DebugLogKit implements DebugHooks {
  DebugLogKit({required String flavorName, this.shakeDetector}) : _exporter = LogExporter(flavorName: flavorName);

  /// Ngưỡng lắc riêng; bỏ trống thì dùng mặc định của [ShakeDetector].
  final ShakeDetector? shakeDetector;

  final LogExporter _exporter;

  @override
  void install() {
    ConsoleCapture.install(DebugLogger.instance);
    ErrorCapture.install(DebugLogger.instance);
    DebugLogOverlay.configure(exporter: _exporter);
  }

  @override
  final List<Interceptor> dioInterceptors = [DebugLogInterceptor()];

  final ScreenTracker _screens = ScreenTracker(DebugLogger.instance);

  @override
  late final List<NavigatorObserver> navigatorObservers = [_screens];

  @override
  void onRootScreenChanged() => _screens.rootChanged();

  @override
  Widget wrap(Widget child, {required GlobalKey<NavigatorState> navigatorKey}) =>
      ShakeDetectorWrapper(navigatorKey: navigatorKey, detector: shakeDetector, child: child);

  @override
  void onSessionReset() => DebugLogger.instance.clear();
}
