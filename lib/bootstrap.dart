import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'app/app.dart';

/// Gốc app: `ProviderScope` với bộ provider được chọn và tắt tự thử lại của Riverpod 3.
/// Mặc định Riverpod thử lại provider lỗi tới 10 lần (khoảng 38 giây); rule 04 chỉ cho thử lại có chủ đích, không vòng lặp.
Widget appRoot(List<Override> overrides, {Widget child = const TravelConnectApp()}) {
  return ProviderScope(overrides: overrides, retry: (_, _) => null, child: child);
}

/// Chạy app với bộ provider được chọn: `fakeOverrides` (dev) hoặc `remoteOverrides` (thật).
void bootstrap(List<Override> overrides) {
  runApp(appRoot(overrides));
}
