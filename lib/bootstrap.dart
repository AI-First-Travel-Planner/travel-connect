import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'app/app.dart';
import 'core/design_system/tokens/app_icons.dart';
import 'core/design_system/tokens/app_typography.dart';
import 'core/di/data_overrides.dart';
import 'core/di/debug_hooks.dart';
import 'core/export/pdf_document_builder.dart';

/// Gốc app: `ProviderScope` với bộ provider được chọn và tắt tự thử lại của Riverpod 3.
/// Mặc định Riverpod thử lại provider lỗi tới 10 lần (khoảng 38 giây); rule 04 chỉ cho thử lại có chủ đích, không vòng lặp.
Widget appRoot(List<Override> overrides, {Widget? child}) {
  return ProviderScope(overrides: overrides, retry: (_, _) => null, child: child ?? const _LiveApp());
}

/// App thật: màn đăng nhập luôn nhận `AuthRepository` nối Firebase + backend.
class _LiveApp extends ConsumerWidget {
  const _LiveApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TravelConnectApp(
      authRepository: ref.watch(authRepositoryProvider),
      debugHooks: ref.watch(debugHooksProvider),
    );
  }
}

/// Chạy app với bộ provider được chọn: `devOverridesWith` hoặc `remoteOverridesWith` (cùng nối backend staging).
/// [debugHooks] là màn log lắc máy, chỉ bản dev và staging truyền vào.
void bootstrap(List<Override> overrides, {DebugHooks? debugHooks}) {
  debugHooks?.install();
  AppIcons.registerLicense();
  AppTypography.registerLicense();
  PdfFonts.registerLicense();
  runApp(appRoot([...overrides, if (debugHooks != null) debugHooksProvider.overrideWithValue(debugHooks)]));
}
