// Trang chủ chào bằng tên từ hồ sơ (BUG-012) nên test dựng Trang chủ hoặc cả app cần ProviderScope, nối tên như app thật
// với repository hồ sơ giả, tránh gọi máy chủ thật.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:travel_connect/app/app.dart' show AppTripSource;
import 'package:travel_connect/core/di/data_overrides.dart' show displayNameOverride;
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

// BUG-028: Trang chủ đọc qua repository; test cũ giữ dữ liệu trong phiên ở phần dựng.
final legacyTripOverride = tripManageRepositoryProvider.overrideWith(
  (ref, source) => FakeTripManageRepository(source: source),
);

// Test bố cục giữ nguyên ngày mẫu, tiêm hôm nay để chuyến đó chưa đi xong.
Override legacyTripsAt(DateTime today) => tripManageRepositoryProvider.overrideWith(
  (ref, source) => FakeTripManageRepository(
    source: source is AppTripSource ? AppTripSource(source.state, today: today) : source,
  ),
);

Widget withFakeProfile(Widget child, {List<Override> overrides = const []}) => ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        displayNameOverride,
        legacyTripOverride,
        ...overrides,
      ],
      retry: (_, _) => null,
      child: child,
    );
