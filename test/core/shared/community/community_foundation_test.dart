import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';

import '../../../support/fake_community_navigator.dart';

T ok<T>(Result<T> r) => (r as Ok<T>).value;

void main() {
  late MockCommunityRepository repo;
  setUp(() => repo = MockCommunityRepository(latency: Duration.zero));

  Future<List<FeedPost>> feed(FeedTab tab) async => ok(await repo.fetchFeed(tab)).items;

  group('bảng tin', () {
    test('Dành cho bạn: mới trước', () async {
      final posts = await feed(FeedTab.forYou);
      expect(posts.first.id, 'p3');
      for (var i = 1; i < posts.length; i++) {
        expect(posts[i].publishedAt.isAfter(posts[i - 1].publishedAt), isFalse);
      }
    });

    test('nơi đang ở: trong 15 km, gần trước', () async {
      expect((await feed(FeedTab.nearby)).map((p) => p.id), ['p5', 'p2', 'p6', 'p8', 'p1']);
    });

    test('Bạn bè: rỗng khi chưa theo dõi ai, theo dõi thì có bài', () async {
      expect(await feed(FeedTab.following), isEmpty);
      await repo.setFollowing('u-minh-anh', true);
      expect((await feed(FeedTab.following)).map((p) => p.id), ['t1', 'p2', 'p5']);
    });

    test('phân trang theo limit, offset', () async {
      final page = ok(await repo.fetchFeed(FeedTab.forYou, limit: 2, offset: 1));
      expect(page.items, hasLength(2));
      expect(page.total, 13);
    });
  });

  group('bình luận', () {
    test('trả lời một câu trả lời thì vào nhóm của câu gốc', () async {
      final c = ok(await repo.addComment('p2', content: ' Cảm ơn bạn ', replyToCommentId: 'p2.1', idempotencyKey: 'k1'));
      expect(c.parentCommentId, 'p2.0');
      expect(c.content, 'Cảm ơn bạn');
      expect(c.canDelete, isTrue);
    });

    test('gửi lại cùng khoá không viết hai lần', () async {
      final a = ok(await repo.addComment('p4', content: 'Đẹp', idempotencyKey: 'k'));
      final b = ok(await repo.addComment('p4', content: 'Đẹp', idempotencyKey: 'k'));
      expect(b.id, a.id);
      expect(ok(await repo.fetchComments('p4')).total, 1);
    });

    test('xoá câu gốc thì mất câu trả lời', () async {
      await repo.deleteComment('p2', 'p2.0');
      expect(ok(await repo.fetchPost('p2')).commentCount, 2);
    });
  });

  test('chép chuyến lần hai trả chuyến cũ', () async {
    Future<({String tripId, bool isNew})> copy() async =>
        ok(await repo.copyTrip('t1', startDate: '2027-01-10', budgetVnd: 1, idempotencyKey: 'k'));
    final first = await copy();
    final second = await copy();
    expect((first.isNew, second.isNew), (true, false));
    expect(second.tripId, first.tripId);
  });

  test('chuyến không cho xem ngày và chi phí thì để null; ngày trống không có hoạt động', () async {
    final trip = ok(await repo.fetchSharedTrip('mine'));
    expect((trip.summary.startDate, trip.summary.totalCostVnd), (null, null));
    expect(trip.days!.last.activities, isEmpty);
  });

  group('trạng thái dùng chung', () {
    test('thích: đổi ngay, bấm lại thì bỏ', () async {
      final c = communityContainer(repo);
      addTearDown(c.dispose);
      final post = ok(await repo.fetchPost('p1'));
      final actions = c.read(communityInteractionsProvider.notifier);
      final pending = actions.toggleLike(post);
      expect(c.read(communityInteractionsProvider).likeCount(post), 8);
      await pending;
      await actions.toggleLike(post);
      expect(c.read(communityInteractionsProvider).isLiked(post), isFalse);
      expect(c.read(communityInteractionsProvider).likeCount(post), 7);
    });

    test('lỗi thì trả lại như cũ và báo Failure', () async {
      final c = communityContainer(repo);
      addTearDown(c.dispose);
      final post = ok(await repo.fetchPost('p1'));
      repo.failWith = const OfflineFailure();
      final actions = c.read(communityInteractionsProvider.notifier);
      expect(await actions.toggleLike(post), isA<OfflineFailure>());
      expect(await actions.setAuthorHidden('u-quoc-huy', true), isA<OfflineFailure>());
      final state = c.read(communityInteractionsProvider);
      expect((state.isLiked(post), state.likeCount(post), state.isVisible(post)), (false, 7, true));
    });

    test('chặn thì bỏ theo dõi và ẩn bài; bỏ chặn không theo dõi lại', () async {
      final c = communityContainer(repo);
      addTearDown(c.dispose);
      final post = ok(await repo.fetchPost('p1'));
      final actions = c.read(communityInteractionsProvider.notifier);
      await actions.setFollowing('u-quoc-huy', true);
      await actions.setBlocked('u-quoc-huy', true);
      expect(c.read(communityInteractionsProvider).isVisible(post), isFalse);
      await actions.setBlocked('u-quoc-huy', false);
      final state = c.read(communityInteractionsProvider);
      expect(state.isVisible(post), isTrue);
      expect(state.isFollowing('u-quoc-huy', fallback: true), isFalse);
    });
  });
}
