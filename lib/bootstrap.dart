import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'app/app.dart';
import 'core/di/data_overrides.dart';

/// Gốc app: `ProviderScope` với bộ provider được chọn và tắt tự thử lại của Riverpod 3.
/// Mặc định Riverpod thử lại provider lỗi tới 10 lần (khoảng 38 giây); rule 04 chỉ cho thử lại có chủ đích, không vòng lặp.
Widget appRoot(List<Override> overrides, {Widget? child}) {
  return ProviderScope(overrides: overrides, retry: (_, _) => null, child: child ?? const _LiveApp());
}

/// App thật: bản có backend (`liveAuthEnabledProvider`) đưa `AuthRepository` cho màn đăng nhập,
/// bản dữ liệu giả để trống và giữ luồng giả.
class _LiveApp extends ConsumerWidget {
  const _LiveApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(liveAuthEnabledProvider);
    return TravelConnectApp(authRepository: live ? ref.watch(authRepositoryProvider) : null);
  }
}

/// Chạy app với bộ provider được chọn: `fakeOverrides` (dev) hoặc `remoteOverrides` (thật).
void bootstrap(List<Override> overrides) {
  runApp(appRoot(overrides));
}
