// TASK-184 · TC-T184-7, 8, 9, 33, 38: điểm chung theo nơi, lệnh gửi, xoá, Hoàn tác không phụ thuộc trang.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/place/domain/place_review.dart';
import 'package:travel_connect/features/place/state/place_review_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_place_review_repository.dart';

ProviderContainer _container(FakePlaceReviewRepository repo) {
  final container = ProviderContainer(
    overrides: [
      placeReviewRepositoryProvider.overrideWithValue(repo),
      ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
    ],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  return container;
}

/// Mở trang của [placeId]: nghe provider như màn RD-06, đợi đọc xong.
Future<ProviderSubscription<PlaceReviews?>> _open(ProviderContainer container, [String placeId = 'p1']) async {
  final sub = container.listen(placeReviewProvider(placeId), (_, _) {});
  await pumpEventQueue();
  return sub;
}

void main() {
  test('mở trang: đọc điểm chung một lần', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview());
    final container = _container(repo);
    final sub = container.listen(placeReviewProvider('p1'), (_, _) {});
    expect(sub.read(), isNull, reason: 'đang tải thì chưa biết');
    await pumpEventQueue();

    expect(sub.read()?.overall?.count, 18);
    expect(sub.read()?.overall?.averageStars, 4.3);
    expect(sub.read()?.mine?.stars, 4);
    expect(repo.calls, ['summary:p1']);
  });

  test('đọc lúc mở trang lỗi: không biết gì, không tự thử lại', () async {
    final repo = FakePlaceReviewRepository()..onSummary = (_) async => const Err(NetworkFailure());
    final sub = await _open(_container(repo));

    expect(sub.read(), isNull);
    expect(repo.summaryCalls, 1);
  });

  test('TC-T184-7 · gửi xong: đánh giá vừa gửi và điểm chung mới', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3);
    final container = _container(repo);
    final sub = await _open(container);

    repo.summary = const PlaceReviewSummary(count: 19, averageStars: 4.4);
    final result = await container.read(placeReviewActionsProvider).submit('p1', stars: 5, content: 'Đẹp');
    await pumpEventQueue();

    expect(result, isA<ReviewDone>());
    expect(sub.read()?.overall?.averageStars, 4.4);
    expect(sub.read()?.overall?.count, 19);
    expect(sub.read()?.mine?.stars, 5);
    expect(sub.read()?.mine?.content, 'Đẹp');
    expect(repo.calls, ['summary:p1', 'put:p1:5:Đẹp', 'summary:p1']);
  });

  test('TC-T184-8 · gửi xong mà đọc lại lỗi: còn phần của mình, không giữ điểm cũ', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3);
    final container = _container(repo);
    final sub = await _open(container);

    repo.onSummary = (_) async => const Err(NetworkFailure());
    await container.read(placeReviewActionsProvider).submit('p1', stars: 5);
    await pumpEventQueue();

    expect(sub.read()?.mine?.stars, 5);
    expect(sub.read()?.overall, isNull);
  });

  test('gửi lỗi: trả lỗi, giữ nguyên trạng thái, không đọc lại', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3)..submitFailure = const OfflineFailure();
    final container = _container(repo);
    final sub = await _open(container);

    final result = await container.read(placeReviewActionsProvider).submit('p1', stars: 5);

    expect((result as ReviewFailed).failure, isA<OfflineFailure>());
    expect(sub.read()?.mine, isNull);
    expect(sub.read()?.overall?.count, 18);
    expect(repo.summaryCalls, 1);
  });

  test('TC-T184-9 · đổi tài khoản lúc đang gửi: kết quả cũ không vào phiên mới', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3)..gate = Completer<void>();
    final container = _container(repo);
    final sub = await _open(container);

    final sending = container.read(placeReviewActionsProvider).submit('p1', stars: 5);
    await pumpEventQueue();
    // Bản giả ghi đánh giá vào `summary`; người sau phải đọc điểm riêng của họ.
    repo.onSummary = (_) async => const Ok(PlaceReviewSummary(count: 18, averageStars: 4.3));
    container.invalidate(communitySessionProvider);
    await pumpEventQueue();
    final readsOfNewSession = repo.summaryCalls;
    repo.gate!.complete();

    expect(await sending, isA<ReviewDropped>());
    await pumpEventQueue();
    expect(sub.read()?.mine, isNull);
    expect(repo.summaryCalls, readsOfNewSession, reason: 'không đọc lại vì lệnh của phiên cũ');
  });

  test('TC-T184-33 · xoá xong rồi đổi tài khoản: Hoàn tác không gửi gì', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview());
    final container = _container(repo);
    await _open(container);

    final removed = await container.read(placeReviewActionsProvider).remove('p1', placeReview());
    container.invalidate(communitySessionProvider);
    final undone = await (removed as ReviewDone).undo!();

    expect(undone, isA<ReviewDropped>());
    expect(repo.puts, isEmpty);
  });

  test('TC-T184-38 · lần đọc cũ về muộn không ghi đè đánh giá vừa khôi phục', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview());
    final container = _container(repo);
    final sub = await _open(container);

    final late = Completer<Result<PlaceReviewSummary>>();
    repo.onSummary = (call) async =>
        call == 2 ? late.future : const Ok(PlaceReviewSummary(count: 20, averageStars: 4.5));
    final removed = await container.read(placeReviewActionsProvider).remove('p1', placeReview());
    await pumpEventQueue();
    expect(sub.read()?.mine, isNull);

    await (removed as ReviewDone).undo!();
    await pumpEventQueue();
    late.complete(const Ok(PlaceReviewSummary(count: 17, averageStars: 4.2)));
    await pumpEventQueue();

    expect(sub.read()?.mine?.stars, 4);
    expect(sub.read()?.mine?.content, 'Cảnh đẹp');
    expect(sub.read()?.overall?.count, 20);
  });

  test('máy chủ không còn đánh giá: coi như đã xoá, không có Hoàn tác', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview())..removeFound = false;
    final container = _container(repo);
    final sub = await _open(container);

    final removed = await container.read(placeReviewActionsProvider).remove('p1', placeReview());

    expect((removed as ReviewDone).undo, isNull);
    expect(sub.read()?.mine, isNull);
  });

  test('đã rời trang: lệnh và Hoàn tác vẫn chạy, không đọc lại điểm', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview());
    final container = _container(repo);
    final sub = await _open(container);
    final actions = container.read(placeReviewActionsProvider);

    final removed = await actions.remove('p1', placeReview());
    sub.close();
    await pumpEventQueue();
    final reads = repo.summaryCalls;

    expect(await (removed as ReviewDone).undo!(), isA<ReviewDone>());
    expect(repo.puts, ['put:p1:4:Cảnh đẹp']);
    expect(repo.summaryCalls, reads);
  });

  test('hai lệnh của một nơi chạy lần lượt, lệnh sau là kết quả cuối', () async {
    final repo = FakePlaceReviewRepository()..gate = Completer<void>();
    final container = _container(repo);
    final sub = await _open(container);
    final actions = container.read(placeReviewActionsProvider);

    final first = actions.submit('p1', stars: 2);
    final second = actions.submit('p1', stars: 5);
    await pumpEventQueue();
    expect(repo.puts, ['put:p1:2:'], reason: 'lệnh sau chờ lệnh trước xong');

    repo.gate!.complete();
    await Future.wait([first, second]);
    await pumpEventQueue();
    expect(repo.puts, ['put:p1:2:', 'put:p1:5:']);
    expect(sub.read()?.mine?.stars, 5);
  });

  test('còn lệnh đang chạy thì khối bị khoá, xong hoặc lỗi thì mở lại', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3)..gate = Completer<void>();
    final container = _container(repo);
    final sub = await _open(container);
    final actions = container.read(placeReviewActionsProvider);
    expect(sub.read()?.isSending, isFalse);

    final sending = actions.submit('p1', stars: 5);
    expect(sub.read()?.isSending, isTrue);
    repo.gate!.complete();
    await sending;
    expect(sub.read()?.isSending, isFalse);

    repo.submitFailure = const OfflineFailure();
    await actions.submit('p1', stars: 1);
    expect(sub.read()?.isSending, isFalse);
    expect(sub.read()?.mine?.stars, 5);
  });

  test('mở lại trang lúc lệnh cũ còn chạy: khối vẫn khoá tới khi xong', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3)..gate = Completer<void>();
    final container = _container(repo);
    final first = await _open(container);
    final sending = container.read(placeReviewActionsProvider).submit('p1', stars: 5);
    first.close();
    await pumpEventQueue();

    final again = await _open(container);
    expect(again.read()?.isSending, isTrue);
    repo.gate!.complete();
    await sending;
    expect(again.read()?.isSending, isFalse);
    expect(again.read()?.mine?.stars, 5);
  });

  test('TASK-186 · chặn trong phiên: đọc lại điểm chung một lần, giữ điểm cũ trong lúc chờ', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview());
    final container = _container(repo);
    final sub = await _open(container);
    final next = Completer<Result<PlaceReviewSummary>>();
    repo.onSummary = (_) => next.future;

    await container.read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
    await pumpEventQueue();
    expect(sub.read()?.overall?.count, 18);
    expect(repo.summaryCalls, 2);

    next.complete(Ok(PlaceReviewSummary(count: 17, averageStars: 4.4, myReview: placeReview())));
    await pumpEventQueue();
    expect(sub.read()?.overall?.count, 17);
    expect(sub.read()?.mine?.stars, 4);
  });

  test('TASK-186 · đọc lại điểm chung lỗi: ẩn điểm, còn đánh giá của mình', () async {
    final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview());
    final container = _container(repo);
    final sub = await _open(container);
    repo.onSummary = (_) async => const Err(NetworkFailure());

    await container.read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
    await pumpEventQueue();
    expect(sub.read()?.overall, isNull);
    expect(sub.read()?.mine?.stars, 4);
  });

  test('hai nơi không dùng chung kết quả (§6 luật 8)', () async {
    final repo = FakePlaceReviewRepository();
    final container = _container(repo);
    final p1 = await _open(container);
    final p2 = await _open(container, 'p2');

    await container.read(placeReviewActionsProvider).submit('p1', stars: 3);

    expect(p1.read()?.mine?.stars, 3);
    expect(p2.read()?.mine, isNull);
  });
}
