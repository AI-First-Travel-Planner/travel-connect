// Trang chủ chào bằng tên từ hồ sơ (BUG-012) nên test dựng Trang chủ hoặc cả app cần ProviderScope, nối tên như app thật
// với repository hồ sơ giả, tránh gọi máy chủ thật.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show displayNameOverride;
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

Widget withFakeProfile(Widget child) => ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(FakeProfileRepository()), displayNameOverride],
      retry: (_, _) => null,
      child: child,
    );
