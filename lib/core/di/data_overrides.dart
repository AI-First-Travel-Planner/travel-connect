import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../features/auth/data/account_service.dart';
import '../../features/auth/data/auth_api.dart';
import '../../features/auth/data/fake_auth_repository.dart';
import '../../features/auth/data/remote_auth_repository.dart';
import '../../features/auth/data/unconfigured_identity_client.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/identity_client.dart';
import '../mock/fixture_loader.dart';
import '../mock/mock_scenario.dart';
import '../network/api_client.dart';
import '../network/api_interceptors.dart';
import '../shared/trip_list/data/fake_trip_manage_repository.dart';
import '../shared/trip_list/state/trip_list_controller.dart';

/// Địa chỉ máy chủ theo flavor (vd staging Railway: `https://travel-backend-staging-50a365ac.up.railway.app`).
const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

// Provider nền: mặc định ném lỗi để quên override là biết ngay, không chạy nhầm.
final accessTokenSourceProvider = Provider<AccessTokenSource>(
  (ref) => throw UnimplementedError('accessTokenSourceProvider chưa được override'),
);

final identityClientProvider = Provider<IdentityClient>(
  (ref) => throw UnimplementedError('identityClientProvider chưa được override'),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError('authRepositoryProvider chưa được override'),
);

/// Bật ở bản thật: màn đăng nhập gọi [authRepositoryProvider] (Firebase + backend). Bản dev giữ luồng giả
/// của `LocalAccountService`, nên mặc định tắt.
final liveAuthEnabledProvider = Provider<bool>((ref) => false);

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
/// Bản dev (`main_dev.dart`): giữ dữ liệu giả, token giả theo account.md §5, fixture có độ trễ 400 ms.
final List<Override> fakeOverrides = [
  tripManageRepositoryProvider.overrideWith(
    (ref, source) => FakeTripManageRepository(
      source: source,
      loader: ref.watch(fixtureLoaderProvider),
      tokens: ref.watch(accessTokenSourceProvider),
      scenario: () => ref.read(mockScenarioProvider),
    ),
  ),
  authRepositoryProvider.overrideWith((ref) => FakeAuthRepository(LocalAccountService())),
  accessTokenSourceProvider.overrideWithValue(const StaticAccessTokenSource('mock:user-a')),
  fixtureLoaderProvider.overrideWithValue(FixtureLoader(rootBundle, const Duration(milliseconds: 400))),
  _apiClientOverride,
];

/// Bản thật (`main.dart`): nối `travel-backend`, không đọc fixture (master plan §2 luật 3).
/// [identity] là danh tính đăng nhập: `main.dart` truyền `FirebaseIdentityClient` khi Firebase khởi tạo được,
/// ngược lại dùng [UnconfiguredIdentityClient] (báo "chưa cấu hình").
List<Override> remoteOverridesWith(IdentityClient identity) => [
      // Chưa có backend chuyến đi: các màn cũ tiếp tục dùng chuyến trong phiên.
      tripManageRepositoryProvider.overrideWith(
        (ref, source) => FakeTripManageRepository(source: source, scenario: () => ref.read(mockScenarioProvider)),
      ),
      identityClientProvider.overrideWithValue(identity),
      liveAuthEnabledProvider.overrideWithValue(true),
      accessTokenSourceProvider.overrideWith(
        (ref) => IdentityAccessTokenSource(ref.watch(identityClientProvider)),
      ),
      authRepositoryProvider.overrideWith(
        (ref) => RemoteAuthRepository(
          api: AuthApi(ref.watch(apiClientProvider)),
          identity: ref.watch(identityClientProvider),
        ),
      ),
      _apiClientOverride,
    ];

/// Bản thật khi chưa gắn Firebase (test và trường hợp thiếu cấu hình).
final List<Override> remoteOverrides = remoteOverridesWith(const UnconfiguredIdentityClient());
