import 'package:flutter/material.dart';
import 'package:travel_connect/core/debug_log/capture/screen_tracker.dart';
import 'package:travel_connect/core/debug_log/export/log_exporter.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_screen.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_style.dart';

/// Mở màn log. Đang mở thì lần gọi sau là no-op — lắc liên tục không chồng màn.
abstract final class DebugLogOverlay {
  /// Route đang mở. Đọc trạng thái từ CHÍNH route, không giữ cờ riêng:
  /// Navigator có thể bị dựng lại ⇒ future của `push` không
  /// bao giờ xong ⇒ cờ `bool` kẹt `true` và lắc không mở được nữa.
  static Route<void>? _route;
  static LogExporter _exporter = const LogExporter(flavorName: '-');

  /// Màn đang hiển thị.
  static bool get isOpen => _route?.isActive ?? false;

  /// Cấu hình một lần lúc cài.
  static void configure({required LogExporter exporter}) => _exporter = exporter;

  /// Mở trên [navigator] (wrapper nằm trên Navigator nên đi bằng key).
  static Future<void> openOn(NavigatorState? navigator) async {
    if (isOpen || navigator == null) return;
    final route = MaterialPageRoute<void>(
      settings: const RouteSettings(name: ScreenTracker.logRoutePrefix),
      builder: (_) => Theme(
        data: DebugLogStyle.theme(),
        child: DebugLogScreen(logger: DebugLogger.instance, exporter: _exporter),
      ),
    );
    _route = route;
    await navigator.push(route);
  }
}
