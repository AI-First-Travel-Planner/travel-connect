import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:travel_connect/core/debug_log/logger/debug_log_redactor.dart';
import 'package:travel_connect/core/debug_log/logger/ring_buffer.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';

/// Nơi gom mọi dòng log: buffer vòng có trần, chỉ trong bộ nhớ, che dữ liệu trước khi lưu.
///
/// Báo thay đổi qua [ChangeNotifier], **gộp trong một microtask**: log có thể
/// tới giữa lúc build (debugPrint trong `build`, FlutterError khi layout) —
/// notify đồng bộ lúc đó là `setState() called during build`.
class DebugLogger extends ChangeNotifier {
  /// Tạo logger riêng (test). App dùng [instance].
  ///
  /// [clock] để test/golden có mốc giờ tất định — mặc định `DateTime.now`.
  DebugLogger({
    int capacity = defaultCapacity,
    this.redactor = const DebugLogRedactor(),
    DateTime Function()? clock,
  }) : _buffer = RingBuffer<DebugLogEntry>(capacity),
       _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Trần mặc định.
  static const int defaultCapacity = 500;

  /// Singleton của app.
  static final DebugLogger instance = DebugLogger();

  RingBuffer<DebugLogEntry> _buffer;

  /// Redactor dùng cho network (interceptor đọc).
  DebugLogRedactor redactor;

  /// Mã màn đang ở trên cùng; `ScreenTracker` cập nhật.
  int? currentScreen;

  int _nextId = 1;
  bool _notifyScheduled = false;
  int _consoleMute = 0;
  Object? _lastRecordedError;

  /// Trần buffer hiện tại.
  int get capacity => _buffer.capacity;

  /// Bản chụp, **mới nhất trước**.
  List<DebugLogEntry> get entries => _buffer.toList().reversed.toList();

  /// Số entry đang giữ.
  int get length => _buffer.length;

  /// Đổi trần/redactor. Đổi trần thì giữ lại các entry mới nhất vừa đủ.
  void configure({int? capacity, DebugLogRedactor? redactor}) {
    if (redactor != null) this.redactor = redactor;
    if (capacity != null && capacity != _buffer.capacity) {
      final kept = _buffer.toList();
      _buffer = RingBuffer<DebugLogEntry>(capacity);
      kept
          .skip(kept.length > capacity ? kept.length - capacity : 0)
          .forEach(
            _buffer.add,
          );
      _scheduleNotify();
    }
  }

  /// Ghi một dòng console.
  void log(
    String message, {
    DebugLogLevel level = DebugLogLevel.info,
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (_consoleMute > 0) return;
    // Lỗi vừa ghi qua [recordError] mà được in lại thì bỏ bản console.
    if (error != null && identical(error, _lastRecordedError)) return;
    final firstLine = message.split('\n').first;
    _add(
      level: level,
      category: DebugLogCategory.console,
      title: firstLine.isEmpty && error != null
          ? '${error.runtimeType}'
          : firstLine,
      detail: error == null ? message : '$message\n\n$error',
      tag: tag,
      errorType: error == null ? null : '${error.runtimeType}',
      stackTrace: stackTrace?.toString(),
    );
  }

  /// [log] mức verbose.
  void v(String message, {String? tag}) =>
      log(message, level: DebugLogLevel.verbose, tag: tag);

  /// [log] mức debug.
  void d(String message, {String? tag}) =>
      log(message, level: DebugLogLevel.debug, tag: tag);

  /// [log] mức info.
  void i(String message, {String? tag}) => log(message, tag: tag);

  /// [log] mức warning.
  void w(String message, {String? tag}) =>
      log(message, level: DebugLogLevel.warning, tag: tag);

  /// [log] mức error.
  void e(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) => log(
    message,
    level: DebugLogLevel.error,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );

  /// Ghi một exception chưa bắt.
  void recordError(
    Object error,
    StackTrace? stackTrace, {
    required String source,
    String? context,
  }) {
    _lastRecordedError = error;
    final message = '$error';
    _add(
      level: DebugLogLevel.error,
      category: DebugLogCategory.error,
      title: '${error.runtimeType}: ${message.split('\n').first}',
      detail: context == null ? message : '$context\n\n$message',
      tag: source,
      errorType: '${error.runtimeType}',
      stackTrace: stackTrace?.toString(),
    );
  }

  /// Mở một entry network (chưa có response). Trả id để [completeNetwork].
  int startNetwork(NetworkDetail request) => _add(
    level: DebugLogLevel.info,
    category: DebugLogCategory.network,
    title: request.url,
    detail: '${request.method} ${request.url}',
    tag: 'dio',
    network: request,
  ).id;

  /// Điền response/lỗi vào entry [id] bằng [complete] (nhận phần request đã
  /// lưu). Entry đã bị đè vì buffer đầy ⇒ bỏ qua.
  void completeNetwork(
    int id,
    NetworkDetail Function(NetworkDetail request) complete,
  ) {
    final updated = _buffer.updateLatestWhere((e) => e.id == id, (old) {
      final request = old.network;
      if (request == null) return old;
      final done = complete(request);
      return old.copyWith(level: _networkLevel(done), network: done);
    });
    if (updated) _scheduleNotify();
  }

  static DebugLogLevel _networkLevel(NetworkDetail n) => switch (n.statusCode) {
    final int s when s >= 500 => DebugLogLevel.error,
    final int s when s >= 400 => DebugLogLevel.warning,
    null when n.errorType != null => DebugLogLevel.error,
    _ => DebugLogLevel.info,
  };

  /// Xoá hết (nút "clear" + reset phiên khi logout).
  void clear() {
    _buffer.clear();
    _scheduleNotify();
  }

  /// Chạy [action] mà không ghi console — tránh nhân đôi khi handler lỗi gốc
  /// in lại chính lỗi vừa ghi qua `debugPrint`.
  void muteConsoleDuring(void Function() action) {
    _consoleMute++;
    try {
      action();
    } finally {
      _consoleMute--;
    }
  }

  DebugLogEntry _add({
    required DebugLogLevel level,
    required DebugLogCategory category,
    required String title,
    required String detail,
    String? tag,
    String? errorType,
    String? stackTrace,
    NetworkDetail? network,
  }) {
    final entry = DebugLogEntry(
      id: _nextId++,
      timestamp: _clock(),
      level: level,
      category: category,
      title: network == null ? redactor.text(title) : title,
      detail: network == null ? redactor.text(detail) : detail,
      tag: tag,
      errorType: errorType,
      stackTrace: stackTrace == null ? null : redactor.text(stackTrace),
      network: network,
      screen: currentScreen,
    );
    _buffer.add(entry);
    _scheduleNotify();
    return entry;
  }

  void _scheduleNotify() {
    if (_notifyScheduled) return;
    _notifyScheduled = true;
    scheduleMicrotask(() {
      _notifyScheduled = false;
      notifyListeners();
    });
  }
}
