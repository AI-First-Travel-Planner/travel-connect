import 'package:flutter/material.dart';

import '../model/debug_log_entry.dart';

/// Chữ trên màn log. Không qua ARB: công cụ nội bộ, không vào bản prod.
abstract final class DebugLogStrings {
  static String title(int visible, int total) => visible == total ? 'Log ($total)' : 'Log ($visible/$total)';

  static const search = 'Tìm trong tiêu đề và nội dung';

  static const scopeScreen = 'Màn này';
  static const scopeApp = 'Cả app';

  static String chipAll(int n) => 'Tất cả $n';

  static String chip(DebugLogCategory c, int n) => switch (c) {
        DebugLogCategory.network => 'Backend $n',
        DebugLogCategory.error => 'Lỗi app $n',
        DebugLogCategory.console => 'Console $n',
      };

  static String minLevel(DebugLogLevel l) => switch (l) {
        DebugLogLevel.verbose => 'Mọi mức',
        DebugLogLevel.debug => 'Từ debug',
        DebugLogLevel.info => 'Từ thông tin',
        DebugLogLevel.warning => 'Từ cảnh báo (4xx)',
        DebugLogLevel.error => 'Chỉ lỗi (5xx, mất mạng)',
      };

  static const levelFilter = 'Lọc theo mức';
  static const export = 'Chia sẻ tệp .txt';

  static String exportFiltered(int n) => 'Chia sẻ phần đang lọc ($n)';

  static String exportAll(int n) => 'Chia sẻ tất cả ($n)';

  static const clear = 'Xoá hết';
  static const clearConfirm = 'Xoá toàn bộ log?';
  static const cancel = 'Huỷ';
  static const empty = 'Chưa có log';
  static const emptyScreen = 'Màn này chưa có log. Bấm "Cả app" để xem các màn khác.';
  static const evicted = 'Mục này không còn trong bộ nhớ';
  static const copied = 'Đã sao chép';
  static const copy = 'Sao chép';
  static const copyCurl = 'Sao chép cURL';
  static const copyAll = 'Sao chép mục';
  static const shareFailed = 'Chưa mở được bảng chia sẻ';
  static const pending = 'đang chờ';
  static const overview = 'Tổng quan';
  static const requestHeaders = 'Header gửi đi';
  static const requestBody = 'Nội dung gửi đi';
  static const responseHeaders = 'Header trả về';
  static const responseBody = 'Nội dung trả về';
  static const message = 'Thông báo';
  static const stackTrace = 'Stack trace';
}

/// Màn log luôn nền tối, tách khỏi giao diện app để dễ nhận ra.
abstract final class DebugLogStyle {
  static ThemeData theme() => ThemeData(brightness: Brightness.dark, useMaterial3: true);

  static Color level(ColorScheme cs, DebugLogLevel level) => switch (level) {
        DebugLogLevel.verbose => cs.outline,
        DebugLogLevel.debug => cs.secondary,
        DebugLogLevel.info => cs.primary,
        DebugLogLevel.warning => cs.tertiary,
        DebugLogLevel.error => cs.error,
      };

  static TextStyle mono(BuildContext context) =>
      (Theme.of(context).textTheme.bodySmall ?? const TextStyle()).copyWith(fontFamily: 'monospace');
}
