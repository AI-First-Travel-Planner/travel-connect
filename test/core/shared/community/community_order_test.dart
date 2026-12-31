// Thứ tự giữa thao tác và lần tải lại: thao tác chậm, bấm ngược nhau, tải lại trong lúc đang ẩn.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/comments_controller.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/feed_controller.dart';

import '../../../support/fake_community_navigator.dart';

/// Giữ lệnh ghi tới khi [gate] mở, đếm số lần tải bảng tin.
class _SlowRepo extends MockCommunityRepository {
  _SlowRepo() : super(latency: Duration.zero);

  Completer<void>? gate;
  /// Giữ trang vừa đọc lại, như máy chủ trả lời chậm.
  Completer<void>? feedGate;
  int feedLoads = 0;
  final blocks = <bool>[];

  @override
  Future<Result<CommunityPage<FeedPost>>> fetchFeed(
    FeedTab tab, {
    String? destinationId,
    int limit = 20,
    int offset = 0,
  }) async {
    feedLoads++;
    final page = await super.fetchFeed(tab, limit: limit, offset: offset);
    await feedGate?.future;
    return page;
  }

  @override
  Future<Result<void>> setPostHidden(String postId, bool hidden) async {
    await gate?.future;
    return super.setPostHidden(postId, hidden);
  }

  @override
  Future<Result<({bool isFollowing, int? followerCount})>> setFollowing(String accountId, bool following) async {
    await gate?.future;
    return super.setFollowing(accountId, following);
  }

  @override
  Future<Result<void>> setBlocked(String accountId, bool blocked) async {
    blocks.add(blocked);
    await gate?.future;
    return super.setBlocked(accountId, blocked);
  }
}

void main() {
  late _SlowRepo repo;
  late ProviderContainer container;
  setUp(() {
    repo = _SlowRepo();
    container = communityContainer(repo);
    addTearDown(container.dispose);
  });

  CommunityInteractionsController actions() => container.read(communityInteractionsProvider.notifier);
  CommunityInteractions state() => container.read(communityInteractionsProvider);
  Future<List<String>> feed(FeedTab tab) async =>
      [for (final p in (await container.read(feedControllerProvider((tab: tab, destinationId: null)).future)).items) p.id];

  test('ẩn, kéo tải lại rồi Hoàn tác thì bài trở lại', () async {
    container.listen(feedControllerProvider((tab: FeedTab.forYou, destinationId: null)), (_, _) {});
    expect(await feed(FeedTab.forYou), contains('p3'));
    await actions().setPostHidden('p3', true);
    await container.read(feedControllerProvider((tab: FeedTab.forYou, destinationId: null)).notifier).refresh();
    expect(await feed(FeedTab.forYou), isNot(contains('p3')));

    await actions().setPostHidden('p3', false);
    await pumpEventQueue();
    expect(await feed(FeedTab.forYou), contains('p3'));
  });

  test('bỏ ẩn: chỉ tải lại bảng tin sau khi máy chủ ghi xong', () async {
    await actions().setPostHidden('p3', true);
    container.listen(feedControllerProvider((tab: FeedTab.forYou, destinationId: null)), (_, _) {});
    await feed(FeedTab.forYou);
    final before = repo.feedLoads;

    repo.gate = Completer<void>();
    final undo = actions().setPostHidden('p3', false);
    await pumpEventQueue();
    expect(repo.feedLoads, before);

    repo.gate!.complete();
    await undo;
    await pumpEventQueue();
    expect(await feed(FeedTab.forYou), contains('p3'));
  });

  test('theo dõi: tab Bạn bè chỉ tải lại sau khi máy chủ ghi xong', () async {
    container.listen(feedControllerProvider((tab: FeedTab.following, destinationId: null)), (_, _) {});
    expect(await feed(FeedTab.following), isEmpty);
    final before = repo.feedLoads;

    repo.gate = Completer<void>();
    final follow = actions().setFollowing('u-minh-anh', true);
    await pumpEventQueue();
    expect(repo.feedLoads, before);

    repo.gate!.complete();
    await follow;
    await pumpEventQueue();
    expect(await feed(FeedTab.following), isNotEmpty);
  });

  test('bỏ chặn khi lệnh chặn chưa xong thì gửi nối tiếp, không báo xong mà chưa làm', () async {
    repo.gate = Completer<void>();
    final block = actions().setBlocked('u-quoc-huy', true);
    final unblock = actions().setBlocked('u-quoc-huy', false);
    await pumpEventQueue();
    expect(repo.blocks, [true]);

    repo.gate!.complete();
    expect(await block, isNull);
    expect(await unblock, isNull);
    expect(repo.blocks, [true, false]);
    expect(state().isBlocked('u-quoc-huy', fallback: true), isFalse);
  });

  test('chặn rồi bỏ chặn thì tab Bạn bè không hiện lại bài của người đã thôi theo dõi', () async {
    container.listen(feedControllerProvider((tab: FeedTab.following, destinationId: null)), (_, _) {});
    await actions().setFollowing('u-minh-anh', true);
    await pumpEventQueue();
    expect(await feed(FeedTab.following), isNotEmpty);

    await actions().setBlocked('u-minh-anh', true);
    await actions().setBlocked('u-minh-anh', false);
    await pumpEventQueue();
    expect(await feed(FeedTab.following), isEmpty);
  });

  test('thích xong trong lúc đang tải lại thì kết quả tải cũ không xoá lượt thích', () async {
    container.listen(feedControllerProvider((tab: FeedTab.forYou, destinationId: null)), (_, _) {});
    await feed(FeedTab.forYou);
    final post = (await container.read(feedControllerProvider((tab: FeedTab.forYou, destinationId: null)).future)).items.firstWhere((p) => p.id == 'p3');
    repo.feedGate = Completer<void>();
    final refresh = container.read(feedControllerProvider((tab: FeedTab.forYou, destinationId: null)).notifier).refresh();
    await pumpEventQueue();
    await actions().toggleLike(post);
    actions().setCommentCount('p3', 7);
    repo.feedGate!.complete();
    await refresh;

    expect(state().isLiked(post), isTrue);
    expect(state().commentCount(post), 7);
  });

  test('kéo tải lại thì số bình luận theo máy chủ', () async {
    container.listen(feedControllerProvider((tab: FeedTab.forYou, destinationId: null)), (_, _) {});
    await feed(FeedTab.forYou);
    actions().setCommentCount('p3', 99);
    await container.read(feedControllerProvider((tab: FeedTab.forYou, destinationId: null)).notifier).refresh();

    final post = (await container.read(feedControllerProvider((tab: FeedTab.forYou, destinationId: null)).future)).items.firstWhere((p) => p.id == 'p3');
    expect(state().commentCount(post), post.commentCount);
  });

  test('báo cáo câu đang trả lời thì thôi trả lời câu đó', () async {
    final comments = commentsProvider('p2');
    container.listen(comments, (_, _) {});
    await pumpEventQueue();
    final target = container.read(comments).threads.first;
    container.read(comments.notifier).replyTo(target, isMine: false);
    expect(await container.read(comments.notifier).report(target.id, ReportReason.spam), isNull);
    expect(container.read(comments).replyingTo, isNull);
  });
}
