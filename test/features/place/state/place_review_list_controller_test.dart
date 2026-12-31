// TASK-186 · TC-T186-3, 4, 5, 21, 23: tải trang, đọc lại và đổi tài khoản của danh sách đánh giá.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/place/domain/place_review.dart';
import 'package:travel_connect/features/place/state/place_review_controller.dart';
import 'package:travel_connect/features/place/state/place_review_list_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_place_review_repository.dart';

final _provider = placeReviewListProvider('p1');

Future<ProviderContainer> _open(FakePlaceReviewRepository repo) async {
  final container = ProviderContainer(
    overrides: [
      placeReviewRepositoryProvider.overrideWithValue(repo),
      ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
    ],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  container.listen(_provider, (_, _) {});
  await pumpEventQueue();
  return container;
}

void main() {
  test('TC-T186-3 · 25 đánh giá, trang 2 trùng một: 24 dòng, không gọi offset=40', () async {
    final all = reviewEntries(24);
    final repo = FakePlaceReviewRepository()..entries = [...all.take(20), all.first, ...all.skip(20)];
    final container = await _open(repo);
    final notifier = container.read(_provider.notifier);
    expect(container.read(_provider).list?.items, hasLength(20));

    await notifier.loadMore();
    await notifier.loadMore();

    expect(container.read(_provider).list?.items, hasLength(24));
    expect(container.read(_provider).list?.total, 25);
    expect(repo.reviewOffsets, [0, 20]);
  });

  test('TC-T186-4 · tải tiếp hai lần liền: một lời gọi', () async {
    final repo = FakePlaceReviewRepository()..entries = reviewEntries(25);
    final container = await _open(repo);
    final notifier = container.read(_provider.notifier);

    await Future.wait([notifier.loadMore(), notifier.loadMore()]);

    expect(repo.reviewOffsets, [0, 20]);
  });

  test('TC-T186-5 · đang tải trang 2 thì gửi đánh giá xong: đọc lại từ đầu, bỏ trang 2 cũ', () async {
    final repo = FakePlaceReviewRepository()..entries = reviewEntries(25);
    final container = await _open(repo);
    final late = Completer<Result<CommunityPage<PlaceReviewEntry>>>();
    repo.onReviews = (offset, _) async =>
        offset == 20 ? late.future : Ok(CommunityPage(items: reviewEntries(1), total: 1));

    final loading = container.read(_provider.notifier).loadMore();
    await container.read(placeReviewActionsProvider).submit('p1', stars: 5);
    await pumpEventQueue();
    late.complete(Ok(CommunityPage(items: [reviewEntry('cu')], total: 25)));
    await loading;
    await pumpEventQueue();

    expect(container.read(_provider).list?.items.map((e) => e.id), ['r0']);
    expect(repo.reviewOffsets, [0, 20, 0]);
  });

  test('§6 luật 4 · đang đọc lại thì không tải trang sau', () async {
    final repo = FakePlaceReviewRepository()..entries = reviewEntries(25);
    final container = await _open(repo);
    final next = Completer<Result<CommunityPage<PlaceReviewEntry>>>();
    repo.onReviews = (_, _) => next.future;

    await container.read(placeReviewActionsProvider).submit('p1', stars: 5);
    await pumpEventQueue();
    expect(container.read(_provider).isReading, isTrue);
    expect(container.read(_provider).list?.items, hasLength(20), reason: 'giữ dữ liệu cũ');
    await container.read(_provider.notifier).loadMore();
    expect(repo.reviewOffsets, [0, 0]);

    next.complete(Ok(CommunityPage(items: reviewEntries(3), total: 3)));
    await pumpEventQueue();
    expect(container.read(_provider).list?.items, hasLength(3));
  });

  test('gửi lỗi thì không đọc lại; đánh giá nơi khác cũng không', () async {
    final repo = FakePlaceReviewRepository()..submitFailure = const OfflineFailure();
    final container = await _open(repo);
    await container.read(placeReviewActionsProvider).submit('p1', stars: 5);
    await container.read(placeReviewActionsProvider).submit('p2', stars: 5);
    await pumpEventQueue();
    expect(repo.reviewOffsets, [0]);
  });

  test('TC-T186-21 · trang 2 rỗng dù total còn: coi là hết', () async {
    final repo = FakePlaceReviewRepository()
      ..onReviews = (offset, _) async =>
          Ok(CommunityPage(items: offset == 0 ? reviewEntries(20) : const [], total: 45));
    final container = await _open(repo);
    final notifier = container.read(_provider.notifier);

    await notifier.loadMore();
    await notifier.loadMore();

    expect(repo.reviewOffsets, [0, 20]);
  });

  test('TC-T186-23 · đổi tài khoản lúc đang tải: bỏ kết quả và dữ liệu cũ, đọc lại một lần', () async {
    final repo = FakePlaceReviewRepository()..entries = reviewEntries(25);
    final container = await _open(repo);
    // Đã chặn trong phiên: đổi tài khoản đưa `hideRevision` về 0, không được gây thêm một lần đọc.
    await container.read(communityInteractionsProvider.notifier).setBlocked('u0', true);
    await pumpEventQueue();
    repo.reviewOffsets.clear();

    final oldPage = Completer<Result<CommunityPage<PlaceReviewEntry>>>();
    final newPage = Completer<Result<CommunityPage<PlaceReviewEntry>>>();
    repo.onReviews = (offset, _) => offset == 20 ? oldPage.future : newPage.future;
    final loading = container.read(_provider.notifier).loadMore();
    container.invalidate(communitySessionProvider);
    await pumpEventQueue();
    expect(container.read(_provider).list, isNull);

    oldPage.complete(Ok(CommunityPage(items: [reviewEntry('cu')], total: 25)));
    await loading;
    await pumpEventQueue();
    expect(container.read(_provider).list, isNull);

    newPage.complete(Ok(CommunityPage(items: [reviewEntry('moi')], total: 1)));
    await pumpEventQueue();
    expect(container.read(_provider).list?.items.map((e) => e.id), ['moi']);
    expect(repo.reviewOffsets, [20, 0]);
  });
}
