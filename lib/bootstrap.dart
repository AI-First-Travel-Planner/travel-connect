import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'app/app.dart';

/// Chạy app với bộ provider được chọn: `fakeOverrides` (dev) hoặc `remoteOverrides` (thật).
void bootstrap(List<Override> overrides) {
  runApp(ProviderScope(overrides: overrides, child: const TravelConnectApp()));
}
