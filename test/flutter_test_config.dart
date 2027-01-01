import 'dart:async';

import 'package:travel_connect/core/widgets/motion_clock.dart';

/// Chuyển động lặp mãi làm `pumpAndSettle` không bao giờ dừng, nên mặc định tắt phần lặp khi chạy test.
/// Test kiểm chính phần lặp thì tự bật [MotionClock.debugLoops].
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  MotionClock.debugLoops = false;
  await testMain();
}
