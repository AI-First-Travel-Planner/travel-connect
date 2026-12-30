// TASK-185 · TC-T185-3, 4, 5, 14, 15, 24: tải trang, đọc lại và đổi tài khoản của lịch trình công khai.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/features/place/state/place_shared_trips_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_place_shared_trip_repository.dart';

final _provider = placeSharedTripsProvider('p1');

Future<ProviderContainer> _open(FakePlaceSharedTripRepository repo) async {
  final container = ProviderContainer(
    overrides: [
      placeSharedTripRepositoryProvider.overrideWithValue(repo),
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
  test('TC-T185-3 · 25 chuyến: gọi 0 rồi 20, đủ thì thôi', () async {
    final repo = FakePlaceSharedTripRepository(sharedTrips(25));
    final container = await _open(repo);
    final notifier = container.read(_provider.notifier);
    expect(container.read(_provider).list?.items, hasLength(20));
    expect(container.read(_provider).list?.total, 25);

    await notifier.loadMore();
    await notifier.loadMore();

    expect(container.read(_provider).list?.items, hasLength(25));
    expect(repo.offsets, [0, 20]);
  });

  test('TC-T185-4 · trang sau có chuyến trùng: bỏ trùng, không gọi offset=40', () async {
    final trips = sharedTrips(24);
    final repo = FakePlaceSharedTripRepository([...trips.take(20), trips.first, ...trips.skip(20)]);
    final container = await _open(repo);
    final notifier = container.read(_provider.notifier);

    await notifier.loadMore();
    await notifier.loadMore();

    expect(container.read(_provider).list?.items, hasLength(24));
    expect(container.read(_provider).list?.total, 25);
    expect(repo.offsets, [0, 20]);
  });

  test('TC-T185-5 · tải tiếp hai lần liền: một lời gọi', () async {
    final repo = FakePlaceSharedTripRepository(sharedTrips(25));
    final container = await _open(repo);
    final notifier = container.read(_provider.notifier);

    await Future.wait([notifier.loadMore(), notifier.loadMore()]);

    expect(repo.offsets, [0, 20]);
  });

  test('TC-T185-14 · trang sau rỗng dù total còn: coi là hết', () async {
    final repo = FakePlaceSharedTripRepository(sharedTrips(20))
      ..onFetch = (offset, _) async =>
          Ok(CommunityPage(items: offset == 0 ? sharedTrips(20) : const [], total: 45));
    final container = await _open(repo);
    final notifier = container.read(_provider.notifier);

    await notifier.loadMore();
    await notifier.loadMore();

    expect(repo.offsets, [0, 20]);
    expect(container.read(_provider).list?.hasMore, isFalse);
  });

  test('trang sau lỗi: giữ dòng đã có, tải tiếp lần nữa thì gọi lại đúng offset', () async {
    final repo = FakePlaceSharedTripRepository(sharedTrips(25));
    final container = await _open(repo);
    final notifier = container.read(_provider.notifier);

    repo.onFetch = (_, _) async => const Err(OfflineFailure());
    await notifier.loadMore();
    expect(container.read(_provider).list?.items, hasLength(20));
    expect(container.read(_provider).list?.moreFailure, isA<OfflineFailure>());

    repo.onFetch = null;
    await notifier.loadMore();
    expect(container.read(_provider).list?.items, hasLength(25));
    expect(container.read(_provider).list?.moreFailure, isNull);
    expect(repo.offsets, [0, 20, 20]);
  });

  test('TC-T185-15 · đổi tài khoản lúc trang 2 đang tải: bỏ kết quả cũ, ẩn số cũ, đọc lại một lần', () async {
    final repo = FakePlaceSharedTripRepository(sharedTrips(25));
    final container = await _open(repo);
    // Đã có lần ẩn trong phiên: đổi tài khoản đưa `hideRevision` về 0, không được gây thêm một lần đọc.
    await container.read(communityInteractionsProvider.notifier).setPostHidden('t0', true);
    await pumpEventQueue();
    repo.offsets.clear();

    final oldPage = Completer<Result<CommunityPage<SharedTripSummary>>>();
    final newPage = Completer<Result<CommunityPage<SharedTripSummary>>>();
    repo.onFetch = (offset, _) => offset == 20 ? oldPage.future : newPage.future;
    final loading = container.read(_provider.notifier).loadMore();
    container.invalidate(communitySessionProvider);
    await pumpEventQueue();
    expect(container.read(_provider).list, isNull, reason: 'không giữ số của tài khoản cũ');

    oldPage.complete(Ok(CommunityPage(items: [sharedTrip('cu')], total: 25)));
    await loading;
    await pumpEventQueue();
    expect(container.read(_provider).list, isNull);

    newPage.complete(Ok(CommunityPage(items: [sharedTrip('moi')], total: 1)));
    await pumpEventQueue();
    expect(container.read(_provider).list?.items.map((t) => t.id), ['moi']);
    expect(repo.offsets, [20, 0]);
  });

  test('TC-T185-24 · bài của mình đổi: đọc lại từ đầu, giữ số cũ trong lúc chờ', () async {
    final repo = FakePlaceSharedTripRepository(sharedTrips(2));
    final container = await _open(repo);
    final next = Completer<Result<CommunityPage<SharedTripSummary>>>();
    repo.onFetch = (_, _) => next.future;

    container.read(sharedPostRevisionProvider.notifier).bump();
    await pumpEventQueue();
    expect(container.read(_provider).list?.total, 2);
    expect(container.read(_provider).isReading, isTrue);

    next.complete(Ok(CommunityPage(items: sharedTrips(3), total: 3)));
    await pumpEventQueue();
    expect(container.read(_provider).list?.total, 3);
    expect(container.read(_provider).isReading, isFalse);
    expect(repo.offsets, [0, 0]);
  });

  test('§6 luật 5 · đọc lại từ đầu lúc trang 2 đang tải: bỏ trang 2', () async {
    final repo = FakePlaceSharedTripRepository(sharedTrips(25));
    final container = await _open(repo);
    final late = Completer<Result<CommunityPage<SharedTripSummary>>>();
    repo.onFetch = (offset, _) async => offset == 20 ? late.future : Ok(CommunityPage(items: sharedTrips(1), total: 1));

    final loading = container.read(_provider.notifier).loadMore();
    container.read(sharedPostRevisionProvider.notifier).bump();
    await pumpEventQueue();
    late.complete(Ok(CommunityPage(items: [sharedTrip('cu')], total: 25)));
    await loading;
    await pumpEventQueue();

    expect(container.read(_provider).list?.items.map((t) => t.id), ['t0']);
    expect(container.read(_provider).list?.isLoadingMore, isFalse);
  });
}
