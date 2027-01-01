// TASK-187 · Trạng thái màn "Tìm bạn bè" (RD-03o): chờ dừng gõ, phím Tìm, kết quả về muộn, trang sau, hết phiên.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/people/state/find_person_controller.dart';

import '../../support/fake_community_navigator.dart';

AuthorRef person(String username, {String name = 'Bình Nguyễn', bool isFollowing = false}) =>
    AuthorRef(accountId: 'u-$username', displayName: name, username: username, isFollowing: isFollowing);

/// Bản mẫu ghi lại chữ và vị trí đã hỏi, cho đặt lỗi và giữ lời gọi. Tìm theo tên người dùng có chứa chữ đã gõ.
class FindRepo extends MockCommunityRepository {
  FindRepo({this.people = const []}) : super(latency: Duration.zero);

  List<AuthorRef> people;
  final finds = <String>[];
  final offsets = <int>[];
  final hold = <String, Completer<void>>{};
  Failure? fail;

  @override
  Future<Result<CommunityPage<AuthorRef>>> searchPeople(String query, {int limit = 20, int offset = 0}) async {
    finds.add(query);
    offsets.add(offset);
    final found = [for (final p in people) if (p.username!.contains(query)) p];
    await hold[query]?.future;
    if (fail case final f?) return Err(f);
    return Ok(CommunityPage(items: found.skip(offset).take(limit).toList(), total: found.length));
  }

  @override
  Future<Result<({bool isFollowing, int? followerCount})>> setFollowing(String accountId, bool following) async =>
      Ok((isFollowing: following, followerCount: null));
}

ProviderContainer _container(FindRepo repo) {
  final container = communityContainer(repo);
  addTearDown(container.dispose);
  container.listen(findPersonControllerProvider, (_, _) {});
  return container;
}

FindPersonState _state(ProviderContainer c) => c.read(findPersonControllerProvider);
FindPersonController _controller(ProviderContainer c) => c.read(findPersonControllerProvider.notifier);
List<String?>? _found(ProviderContainer c) => _state(c).result?.value?.people.map((p) => p.username).toList();

void main() {
  testWidgets('TC-T187-4: gõ liền thì chỉ tìm tên cuối, sau 400 ms', (tester) async {
    final repo = FindRepo();
    final c = _container(repo);
    for (final text in ['an_1', 'an_12', 'an_123']) {
      _controller(c).setText(text);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 299));
    expect(repo.finds, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(repo.finds, ['an_123']);
  });

  test('TC-T187-5: kết quả của tên cũ về sau thì bỏ', () async {
    final slow = Completer<void>();
    final repo = FindRepo(people: [person('an_1'), person('binh_2')])..hold['an_1'] = slow;
    final c = _container(repo);
    _controller(c)
      ..setText('an_1')
      ..submit()
      ..setText('binh_2')
      ..submit();
    await pumpEventQueue();
    expect(_found(c), ['binh_2']);
    slow.complete();
    await pumpEventQueue();
    expect(repo.finds, ['an_1', 'binh_2']);
    expect(_found(c), ['binh_2']);
  });

  test('TC-T187-6: đang tìm thì hết phiên: về Chưa tìm, kết quả cũ về sau bị bỏ', () async {
    final slow = Completer<void>();
    final repo = FindRepo(people: [person('an_1')])..hold['an_1'] = slow;
    final c = _container(repo);
    _controller(c)
      ..setText('an_1')
      ..submit();
    await pumpEventQueue();
    expect(_state(c).result, isA<AsyncLoading<FoundPeople>>());
    c.invalidate(communitySessionProvider);
    await pumpEventQueue();
    expect(_state(c).result, isNull);
    expect(_state(c).query, isEmpty);
    slow.complete();
    await pumpEventQueue();
    expect(_state(c).result, isNull);
  });

  testWidgets('TC-T187-6: đang chờ dừng gõ thì hết phiên: không gửi tên đã gõ', (tester) async {
    final repo = FindRepo();
    final c = _container(repo);
    _controller(c).setText('an_1');
    c.invalidate(communitySessionProvider);
    expect(_state(c).result, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(repo.finds, isEmpty);
  });

  testWidgets('TC-T187-7: phím Tìm tìm ngay; bấm lại, chữ hoa, khoảng trắng cuối không gọi thêm', (tester) async {
    final slow = Completer<void>();
    final repo = FindRepo(people: [person('an_1')])..hold['an_1'] = slow;
    final c = _container(repo);
    _controller(c).setText('an_1');
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.finds, isEmpty);
    _controller(c).submit();
    expect(repo.finds, ['an_1']);
    _controller(c).submit();
    await tester.pump(const Duration(seconds: 1));
    slow.complete();
    await tester.pump();
    expect(_found(c), ['an_1']);
    _controller(c)
      ..submit()
      ..setText('AN_1')
      ..setText('AN_1 ')
      ..submit();
    expect(_found(c), ['an_1']);
    await tester.pump(const Duration(seconds: 1));
    expect(repo.finds, ['an_1']);
  });

  test('TC-T187-7: đang ở "Không thấy" hoặc Lỗi thì phím Tìm hỏi lại', () async {
    final repo = FindRepo();
    final c = _container(repo);
    _controller(c)
      ..setText('an_1')
      ..submit();
    await pumpEventQueue();
    expect(_found(c), isEmpty);
    repo.fail = const OfflineFailure();
    _controller(c).submit();
    await pumpEventQueue();
    expect(_state(c).result!.error, isA<OfflineFailure>());
    repo
      ..fail = null
      ..people = [person('an_1')];
    _controller(c).submit();
    await pumpEventQueue();
    expect(_found(c), ['an_1']);
    expect(repo.finds, hasLength(3));
  });

  test('TC-T187-16: chặn xong lúc đang tìm thì tìm lại, bỏ kết quả lượt cũ', () async {
    final slow = Completer<void>();
    final repo = FindRepo(people: [person('an_1')])..hold['an_1'] = slow;
    final c = _container(repo);
    _controller(c)
      ..setText('an_1')
      ..submit();
    await pumpEventQueue();
    repo.hold.clear();
    repo.people = const [];
    await c.read(communityInteractionsProvider.notifier).setBlocked('u-an_1', true);
    await pumpEventQueue();
    expect(repo.finds, ['an_1', 'an_1']);
    expect(_found(c), isEmpty);
    slow.complete();
    await pumpEventQueue();
    expect(_found(c), isEmpty);
  });

  test('TC-T187-12: dưới 2 ký tự không gọi máy chủ, chỉ báo khi bấm Tìm', () async {
    final repo = FindRepo();
    final c = _container(repo);
    for (final text in ['b', ' @b ', '@ b']) {
      _controller(c).setText('');
      _controller(c).setText(text);
      expect(_state(c).isTooShort, isFalse, reason: text);
      expect(_state(c).result, isNull);
      _controller(c).submit();
      expect(_state(c).isTooShort, isTrue, reason: text);
    }
    _controller(c)
      ..setText('')
      ..submit();
    expect(_state(c).isTooShort, isFalse);
    expect(_state(c).result, isNull);
    expect(repo.finds, isEmpty);
  });

  test('TC-T187-23: chữ gửi đi: có dấu, có khoảng trắng; bỏ một @ ở đầu; từ 2 đến 50 ký tự', () async {
    for (final (typed, sent) in [
      ('Bì', 'bì'),
      ('  Bình Nguyễn ', 'bình nguyễn'),
      (' @Binh_NG', 'binh_ng'),
      ('@@binh', '@binh'),
      ('ă' * 50, 'ă' * 50),
      // Dấu tách rời: máy chủ đếm 2 ký tự mỗi chữ.
      ('a\u0306' * 30, 'a\u0306' * 25),
    ]) {
      final repo = FindRepo();
      _controller(_container(repo))
        ..setText(typed)
        ..submit();
      await pumpEventQueue();
      expect(repo.finds, [sent], reason: typed);
    }
  });

  group('trang sau', () {
    List<AuthorRef> many(int count) => [for (var i = 0; i < count; i++) person('an_$i')];

    Future<(FindRepo, ProviderContainer)> searched(List<AuthorRef> people) async {
      final repo = FindRepo(people: people);
      final c = _container(repo);
      _controller(c)
        ..setText('an_')
        ..submit();
      await pumpEventQueue();
      return (repo, c);
    }

    test('TC-T187-24: tải tiếp theo số dòng đã nhận, mỗi người một lần, hết thì thôi', () async {
      final (repo, c) = await searched(many(45));
      expect(_found(c), hasLength(20));
      expect(_state(c).result!.value!.hasMore, isTrue);
      // Thứ tự trên máy chủ nhích một chỗ: người cuối trang đầu lại đứng đầu trang sau.
      repo.people = [person('an_moi'), ...repo.people];
      final more = _controller(c).loadMore();
      expect(_state(c).result!.value!.loadingMore, isTrue);
      await _controller(c).loadMore();
      await more;
      expect(repo.offsets, [0, 20]);
      expect(_found(c), hasLength(39));
      await _controller(c).loadMore();
      await _controller(c).loadMore();
      expect(repo.offsets, [0, 20, 40]);
      expect(_found(c), hasLength(45));
      expect(_state(c).result!.value!.hasMore, isFalse);
    });

    test('TC-T187-24: trang sau lỗi thì giữ phần đã có, tải lại được', () async {
      final (repo, c) = await searched(many(30));
      repo.fail = const OfflineFailure();
      await _controller(c).loadMore();
      expect(_found(c), hasLength(20));
      expect(_state(c).result!.value!.moreFailure, isA<OfflineFailure>());
      repo.fail = null;
      await _controller(c).loadMore();
      expect(_found(c), hasLength(30));
      expect(_state(c).result!.value!.moreFailure, isNull);
      expect(repo.offsets, [0, 20, 20]);
    });

    test('TC-T187-32: ẩn bài, ẩn người thì không tìm lại, giữ các trang đã tải', () async {
      final repo = FindRepo(people: [for (var i = 0; i < 25; i++) person('an_$i')]);
      final c = _container(repo);
      _controller(c)
        ..setText('an_')
        ..submit();
      await pumpEventQueue();
      await _controller(c).loadMore();
      final interactions = c.read(communityInteractionsProvider.notifier);
      expect(await interactions.setPostHidden('p-1', true), isNull);
      expect(await interactions.setAuthorHidden('u-an_1', true), isNull);
      await pumpEventQueue();
      expect(repo.offsets, [0, 20]);
      expect(_found(c), hasLength(25));
    });

    test('TC-T187-33: chặn, rồi bỏ chặn lúc đang xem trang sau thì mỗi lần tìm lại từ đầu', () async {
      final (repo, c) = await searched(many(25));
      await _controller(c).loadMore();
      expect(_found(c), hasLength(25));
      final interactions = c.read(communityInteractionsProvider.notifier);
      // Máy chủ không trả người đã chặn, bỏ chặn thì trả lại.
      repo.people = [for (final p in many(25)) if (p.username != 'an_1') p];
      expect(await interactions.setBlocked('u-an_1', true), isNull);
      await pumpEventQueue();
      expect(repo.offsets, [0, 20, 0]);
      expect(_found(c), isNot(contains('an_1')));
      repo.people = many(25);
      expect(await interactions.setBlocked('u-an_1', false), isNull);
      await pumpEventQueue();
      expect(repo.offsets, [0, 20, 0, 0]);
      expect(_found(c), contains('an_1'));
    });

    test('TC-T187-24: đổi chữ lúc trang sau đang về thì bỏ trang đó', () async {
      final (repo, c) = await searched([...many(30), person('binh_2')]);
      final slow = repo.hold['an_'] = Completer<void>();
      final more = _controller(c).loadMore();
      _controller(c)
        ..setText('binh_2')
        ..submit();
      slow.complete();
      await more;
      await pumpEventQueue();
      expect(_found(c), ['binh_2']);
    });
  });
}
