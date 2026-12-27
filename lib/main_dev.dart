import 'package:flutter/widgets.dart';

import 'bootstrap.dart';
import 'core/debug_log/debug_log_kit.dart';
import 'core/di/data_overrides.dart';
import 'core/di/sample_overrides.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/firebase/firebase_identity_client.dart';
import 'features/auth/data/unconfigured_identity_client.dart';

/// Bản dev: đăng nhập và chuyến đi đều qua Firebase + backend staging như bản thật (TASK-019), không đọc fixture.
/// `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/staging.json`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Cài trước Firebase để lỗi khởi tạo cũng vào log.
  final debugLog = DebugLogKit(flavorName: 'dev')..install();
  final firebaseReady = await initFirebase();
  bootstrap(
    [
      ...devOverridesWith(
        firebaseReady ? FirebaseIdentityClient() : const UnconfiguredIdentityClient(),
      ),
      ...sampleOverrides,
    ],
    debugHooks: debugLog,
  );
}
