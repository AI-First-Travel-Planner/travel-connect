// TASK-183 · TC-T183-8 đến 10: phân trang hai danh sách theo dõi khi danh sách trên máy chủ đổi giữa chừng.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';
import 'package:travel_connect/features/profile/state/follow_list_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_follow_repository.dart';

void main() {
  late FakeFollowRepository repo;
  late ProviderContainer container;
  late AsyncNotifierProvider<FollowListController, FollowListState> provider;

  Future<void> open(FollowListKind kind, FakeFollowRepository fake) async {
    repo = fake;
    container = ProviderContainer(overrides: communityOverrides(repo, FakeCommunityNavigator()), retry: (_, _) => null);
    addTearDown(container.dispose);
    provider = followListControllerProvider((accountId: 'me', kind: kind));
    addTearDown(container.listen(provider, (_, _) {}).close);
    await container.read(provider.future);
  }

  FollowListState state() => container.read(provider).requireValue;
  FollowListController controller() => container.read(provider.notifier);
  List<String> ids() => [for (final p in state().people) p.accountId];
  List<int> offsets() => [for (final r in repo.reads) r.offset];

  Future<void> loadAll() async {
    for (var i = 0; state().hasMore; i++) {
      expect(i, lessThan(10), reason: 'tải mãi không hết');
      await controller().loadMore();
    }
  }

  final all45 = [for (var i = 1; i <= 45; i++) 'u$i'];

  test('TC-T183-8: bỏ theo dõi 3 người rồi tải tiếp thì đủ 45 người, không trùng', () async {
    await open(FollowListKind.following, FakeFollowRepository(following: fakePeople(45, following: true)));
    expect(ids(), all45.take(20));
    for (final id in ['u1', 'u5', 'u20']) {
      expect(await controller().setFollowing(id, false), isNull);
    }
    expect(ids(), all45.take(20), reason: 'dòng vừa bỏ theo dõi vẫn giữ chỗ');

    await loadAll();

    expect(ids(), all45);
    expect(offsets(), [0, 17, 37]);
  });

  test('TC-T183-9: bỏ theo dõi lúc đang tải trang sau thì bỏ kết quả cũ, tải lại đúng chỗ', () async {
    await open(FollowListKind.following, FakeFollowRepository(following: fakePeople(45, following: true)));
    final gate = repo.listGate = Completer<void>();
    final loading = controller().loadMore();
    await pumpEventQueue();
    await controller().setFollowing('u2', false);
    repo.listGate = null;
    gate.complete();
    await loading;

    expect(offsets(), [0, 20, 19]);
    await loadAll();
    expect(ids(), all45);
  });

  test('TC-T183-9: lệnh theo dõi đang gửi thì chờ xong mới tải trang sau', () async {
    await open(FollowListKind.following, FakeFollowRepository(following: fakePeople(45, following: true)));
    final gate = repo.writeGate = Completer<void>();
    final write = controller().setFollowing('u2', false);
    final loading = controller().loadMore();
    await pumpEventQueue();
    expect(offsets(), [0]);
    expect(state().loadingMore, isTrue);

    gate.complete();
    await write;
    await loading;
    expect(offsets(), [0, 19]);
    await loadAll();
    expect(ids(), all45);
  });

  test('máy chủ đã bỏ theo dõi nhưng mất phản hồi thì tải tiếp vẫn đủ người (AC-T183-4)', () async {
    await open(FollowListKind.following, FakeFollowRepository(following: fakePeople(45, following: true)));
    repo
      ..writeLost = true
      ..writeFailure = const OfflineFailure();
    expect(await controller().setFollowing('u1', false), isA<OfflineFailure>());

    await loadAll();

    expect(ids(), all45);
  });

  test('TC-T183-10: người theo dõi: theo dõi lại giữa chừng không đổi vị trí, người mới chỉ làm trùng dòng', () async {
    await open(FollowListKind.followers, FakeFollowRepository(followers: fakePeople(45)));
    for (final id in ['u1', 'u2', 'u3']) {
      await controller().setFollowing(id, true);
    }
    repo.followers.insert(0, fakePeople(99).last);

    await loadAll();

    expect(offsets(), [0, 20, 39]);
    expect(ids(), all45);
  });

  test('trang sau chỉ có người đã tải thì tự tải tiếp, không dừng sớm (§6 mục 4)', () async {
    await open(FollowListKind.followers, FakeFollowRepository(followers: fakePeople(45)));
    repo.followers.insertAll(0, fakePeople(120).skip(100));

    await loadAll();

    expect(ids(), all45);
  });

  test('danh sách rỗng thì không tải thêm', () async {
    await open(FollowListKind.followers, FakeFollowRepository());
    expect(state().hasMore, isFalse);
    await controller().loadMore();
    expect(offsets(), [0]);
    expect(repo.reads.single.accountId, 'me');
  });
}
