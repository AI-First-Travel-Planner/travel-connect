// TASK-019: sau khi app đọc chuyến đi từ staging, các test cũ về RD-11 vẫn cần chuyến trong phiên (AppState)
// hoặc fixture để giữ nguyên kỳ vọng. Helper này dựng lại đúng cách cũ bằng một ProviderScope lồng bên trong
// `appRoot(...)`: Riverpod không cho override một family hai lần trong cùng container, nhưng cho scope con.

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';

/// Bọc [child] để `tripManageRepositoryProvider` trả `FakeTripManageRepository`: chuyến trong phiên (`source`),
/// kèm fixture `trips_user_a.json` (độ trễ 400 ms như bản dev trước đây) khi [fixtures] là true.
/// TASK-181: RD-63 đọc ảnh điểm đến; danh sách rỗng ở scope con để không gọi mạng, ảnh vẫn là bản đóng gói.
Widget withLegacyTrips(Widget child, {bool fixtures = false}) => ProviderScope(
  overrides: [
    destinationPhotosProvider.overrideWith((ref) async => const []),
    tripManageRepositoryProvider.overrideWith(
      (ref, source) => FakeTripManageRepository(
        source: source,
        loader: fixtures ? FixtureLoader(rootBundle, const Duration(milliseconds: 400)) : null,
        tokens: fixtures ? const StaticAccessTokenSource('mock:user-a') : null,
        scenario: () => ref.read(mockScenarioProvider),
      ),
    ),
  ],
  child: child,
);
