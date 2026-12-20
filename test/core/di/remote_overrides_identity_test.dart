import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/identity_client.dart';

class _FakeIdentity implements IdentityClient {
  @override
  Future<String?> idToken({bool forceRefresh = false}) async => 'token-gia';

  @override
  Future<Result<IdentitySession>> signUpWithEmail(String email, String password) => throw UnimplementedError();

  @override
  Future<Result<IdentitySession>> signInWithEmail(String email, String password) => throw UnimplementedError();

  @override
  Future<Result<IdentitySession?>> signInWithGoogle() => throw UnimplementedError();

  @override
  Future<Result<void>> deleteCurrentUser() => throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

void main() {
  group('remoteOverridesWith', () {
    test('dùng đúng danh tính được truyền vào', () {
      final identity = _FakeIdentity();
      final container = ProviderContainer(overrides: remoteOverridesWith(identity));
      addTearDown(container.dispose);

      expect(container.read(identityClientProvider), same(identity));
    });

    test('nguồn token của ApiClient lấy từ danh tính đó', () async {
      final container = ProviderContainer(overrides: remoteOverridesWith(_FakeIdentity()));
      addTearDown(container.dispose);

      expect(await container.read(accessTokenSourceProvider).token(), 'token-gia');
    });

    test('bản thật bật nối đăng nhập backend, bản giả thì tắt', () {
      final remote = ProviderContainer(overrides: remoteOverridesWith(_FakeIdentity()));
      final fake = ProviderContainer(overrides: fakeOverrides);
      addTearDown(remote.dispose);
      addTearDown(fake.dispose);

      expect(remote.read(liveAuthEnabledProvider), isTrue);
      expect(fake.read(liveAuthEnabledProvider), isFalse);
    });

    test('remoteOverrides mặc định vẫn là bản chưa cấu hình, token null', () async {
      final container = ProviderContainer(overrides: remoteOverrides);
      addTearDown(container.dispose);

      expect(await container.read(accessTokenSourceProvider).token(), isNull);
    });
  });
}
