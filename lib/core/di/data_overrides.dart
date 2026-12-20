import '../shared/trip_list/state/trip_list_controller.dart';
import '../shared/trip_list/data/fake_trip_manage_repository.dart';
import '../mock/mock_scenario.dart';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../mock/fixture_loader.dart';
import '../network/api_client.dart';
import '../network/api_interceptors.dart';

/// Địa chỉ máy chủ theo flavor. Chưa có giá trị vì chưa gọi API nào (TASK-002 §11 A2).
const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

// Provider nền: mặc định ném lỗi để quên override là biết ngay, không chạy nhầm.
final accessTokenSourceProvider = Provider<AccessTokenSource>(
  (ref) => throw UnimplementedError('accessTokenSourceProvider chưa được override'),
);

final fixtureLoaderProvider = Provider<FixtureLoader>(
  (ref) => throw UnimplementedError('fixtureLoaderProvider chưa được override'),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => throw UnimplementedError('apiClientProvider chưa được override'),
);

/// ApiClient dùng chung cho cả hai bản: domain đã nối backend gọi qua đây dù domain khác còn giả.
final _apiClientOverride = apiClientProvider.overrideWith((ref) {
  final client = ApiClient(baseUrl: _apiBaseUrl, tokens: ref.watch(accessTokenSourceProvider));
  ref.onDispose(client.close);
  return client;
});

/// ĐIỂM ĐỔI DUY NHẤT giữa dữ liệu giả và backend. Chỉ file này được biết `fake_*` và `remote_*`;
/// đổi một domain sang backend là sửa một dòng ở [remoteOverrides].
///
/// Bản dev (`main_dev.dart`): token giả theo account.md §5, fixture có độ trễ 400 ms.
final List<Override> fakeOverrides = [
  tripManageRepositoryProvider.overrideWith(
    (ref, source) => FakeTripManageRepository(
      source: source,
      loader: ref.watch(fixtureLoaderProvider),
      tokens: ref.watch(accessTokenSourceProvider),
      scenario: () => ref.read(mockScenarioProvider),
    ),
  ),
  accessTokenSourceProvider.overrideWithValue(const StaticAccessTokenSource('mock:user-a')),
  fixtureLoaderProvider.overrideWithValue(FixtureLoader(rootBundle, const Duration(milliseconds: 400))),
  _apiClientOverride,
];

/// Bản thật (`main.dart`): không đọc fixture (master plan §2 luật 3).
final List<Override> remoteOverrides = [
  // Chưa có backend: các màn cũ tiếp tục dùng chuyến trong phiên.
  tripManageRepositoryProvider.overrideWith(
    (ref, source) => FakeTripManageRepository(source: source, scenario: () => ref.read(mockScenarioProvider)),
  ),
  // chưa có backend: TASK-011 thay bằng token Firebase
  accessTokenSourceProvider.overrideWithValue(const StaticAccessTokenSource(null)),
  _apiClientOverride,
];
