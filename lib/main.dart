import 'package:flutter/widgets.dart';

import 'bootstrap.dart';
import 'core/di/data_overrides.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/firebase/firebase_identity_client.dart';
import 'features/auth/data/unconfigured_identity_client.dart';

/// Bản prod. Staging chạy `main_staging.dart`, dev chạy `main_dev.dart`; hai bản đó có thêm màn log.
/// Không import `core/debug_log/` ở đây.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await initFirebase();
  bootstrap(
    remoteOverridesWith(
      firebaseReady ? FirebaseIdentityClient() : const UnconfiguredIdentityClient(),
    ),
  );
}
