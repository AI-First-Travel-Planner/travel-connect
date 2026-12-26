import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Chỗ nối giữa app và màn log lắc máy. App chỉ biết interface này; bản cài đặt ở `lib/core/debug_log/` chỉ được
/// import từ `main_dev.dart` và `main_staging.dart`, nhờ vậy bản prod (`main.dart`) không chứa mã đó
/// (khoá bằng `production_excludes_debug_log_test.dart`).
abstract interface class DebugHooks {
  /// Bắt console và lỗi. Gọi trước `runApp`.
  void install();

  /// Interceptor gắn cuối `ApiClient`.
  List<Interceptor> get dioInterceptors;

  /// Gắn vào `MaterialApp.navigatorObservers` để log biết màn nào đang mở.
  List<NavigatorObserver> get navigatorObservers;

  /// Bọc cây dưới `MaterialApp.builder`; [navigatorKey] là navigator gốc.
  Widget wrap(Widget child, {required GlobalKey<NavigatorState> navigatorKey});

  /// Màn gốc vừa đổi (giới thiệu, đăng nhập, Trang chủ) mà không có route mới.
  void onRootScreenChanged();

  /// Dữ liệu tài khoản trên máy vừa bị xoá: xoá luôn log.
  void onSessionReset();
}

/// `null` ở bản prod và trong test.
final debugHooksProvider = Provider<DebugHooks?>((_) => null);
