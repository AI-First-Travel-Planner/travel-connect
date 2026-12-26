import 'package:flutter/widgets.dart';

import '../logger/debug_logger.dart';

/// Báo cho [DebugLogger] biết màn nào đang ở trên cùng, để mỗi mục log gắn với màn của nó.
///
/// Mỗi [PageRoute] là một màn, mỗi lần mở là một mã riêng. Tấm trượt, hộp thoại không phải
/// [PageRoute] nên tính vào màn bên dưới; màn log cũng vậy.
class ScreenTracker extends NavigatorObserver {
  ScreenTracker(this._logger);

  /// Tên route của màn log và màn chi tiết bắt đầu bằng chuỗi này.
  static const String logRoutePrefix = 'debug_log';

  final DebugLogger _logger;
  final List<(int, Route<dynamic>)> _screens = [];
  int _nextId = 1;

  static bool _isScreen(Route<dynamic>? route) =>
      route is PageRoute && !(route.settings.name?.startsWith(logRoutePrefix) ?? false);

  /// Route gốc đổi sang màn khác mà không có route mới: cấp mã mới cho nó.
  void rootChanged() {
    if (_screens.isEmpty) return;
    _screens[0] = (_nextId++, _screens[0].$2);
    _publish();
  }

  void _publish() => _logger.currentScreen = _screens.lastOrNull?.$1;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // Navigator mới dựng lại từ đầu: bỏ các màn của navigator cũ.
    if (previousRoute == null) _screens.clear();
    if (_isScreen(route)) _screens.add((_nextId++, route));
    _publish();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _drop(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _drop(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final at = _screens.indexWhere((s) => identical(s.$2, oldRoute));
    if (at >= 0) _screens.removeAt(at);
    if (newRoute != null && _isScreen(newRoute)) {
      _screens.insert(at >= 0 ? at : _screens.length, (_nextId++, newRoute));
    }
    _publish();
  }

  void _drop(Route<dynamic> route) {
    _screens.removeWhere((s) => identical(s.$2, route));
    _publish();
  }
}
