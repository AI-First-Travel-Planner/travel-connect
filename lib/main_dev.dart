import 'package:flutter/widgets.dart';

import 'bootstrap.dart';
import 'core/di/data_overrides.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/firebase/firebase_identity_client.dart';
import 'features/auth/data/unconfigured_identity_client.dart';

/// Bản dev: đăng nhập qua Firebase + backend như bản thật, chuyến đi đọc fixture.
/// `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/staging.json`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await initFirebase();
  bootstrap(
    devOverridesWith(
      firebaseReady ? FirebaseIdentityClient() : const UnconfiguredIdentityClient(),
    ),
  );
}
