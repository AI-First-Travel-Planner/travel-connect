// TASK-224 · TC-T224-13: cổng tên người dùng cho phim nhìn lại.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/account_display_name.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show usernameOverride;
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

void main() {
  Future<String?> username(FakeProfileRepository repo) async {
    final container = ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWithValue(repo), usernameOverride],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    container.listen(accountUsernameProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    return container.read(accountUsernameProvider);
  }

  FakeProfileRepository withName(String? name) =>
      FakeProfileRepository(profile: MyProfile(accountId: FakeProfileRepository.demoAccountId, username: name));

  test('TC-T224-13 · đang tải, lỗi, chỉ có dấu cách thì không có; có tên thì trả đúng', () async {
    final loading = withName('minhanh')..fetchGate = Completer<void>();
    expect(await username(loading), isNull);
    expect(await username(withName('minhanh')..fetchFailure = const OfflineFailure()), isNull);
    expect(await username(withName('   ')), isNull);
    expect(await username(withName('minhanh')), 'minhanh');
  });
}
