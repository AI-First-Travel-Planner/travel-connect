// TASK-187 · Trạng thái màn "Tìm bạn bè" (RD-03o): chờ dừng gõ, phím Tìm, kết quả về muộn, hết phiên (§3, §6, §10).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/username_rule.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/people/state/find_person_controller.dart';

import '../../support/fake_community_navigator.dart';

PersonProfile person(
  String username, {
  String? id,
  String name = 'Bình Nguyễn',
  bool isMe = false,
  bool isFollowing = false,
  bool isFollowedBy = false,
}) =>
    PersonProfile(
      accountId: id ?? 'u-$username',
      displayName: name,
      username: username,
      isMe: isMe,
      isFollowing: isFollowing,
      isFollowedBy: isFollowedBy,
    );

/// Bản mẫu ghi lại tên đã hỏi, cho đặt lỗi và giữ lời gọi.
class FindRepo extends MockCommunityRepository {
  FindRepo({this.people = const []}) : super(latency: Duration.zero);

  List<PersonProfile> people;
  final finds = <String>[];
  final hold = <String, Completer<void>>{};
  Failure? fail;

  @override
  Future<Result<PersonProfile?>> findByUsername(String username) async {
    finds.add(username);
    await hold[username]?.future;
    if (fail case final f?) return Err(f);
    return Ok(people.where((p) => p.username == username).firstOrNull);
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
String? _found(ProviderContainer c) => _state(c).result?.value?.username;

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
    expect(_found(c), 'binh_2');
    slow.complete();
    await pumpEventQueue();
    expect(repo.finds, ['an_1', 'binh_2']);
    expect(_found(c), 'binh_2');
  });

  test('TC-T187-6: đang tìm thì hết phiên: về Chưa tìm, kết quả cũ về sau bị bỏ', () async {
    final slow = Completer<void>();
    final repo = FindRepo(people: [person('an_1')])..hold['an_1'] = slow;
    final c = _container(repo);
    _controller(c)
      ..setText('an_1')
      ..submit();
    await pumpEventQueue();
    expect(_state(c).result, isA<AsyncLoading<PersonProfile?>>());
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
    expect(_found(c), 'an_1');
    _controller(c)
      ..submit()
      ..setText('AN_1')
      ..setText('AN_1 ')
      ..submit();
    expect(_found(c), 'an_1');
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
    expect(_state(c).result, const AsyncData<PersonProfile?>(null));
    repo.fail = const OfflineFailure();
    _controller(c).submit();
    await pumpEventQueue();
    expect(_state(c).result!.error, isA<OfflineFailure>());
    repo
      ..fail = null
      ..people = [person('an_1')];
    _controller(c).submit();
    await pumpEventQueue();
    expect(_found(c), 'an_1');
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
    expect(_state(c).result, const AsyncData<PersonProfile?>(null));
    repo.people = [person('an_1')];
    slow.complete();
    await pumpEventQueue();
    expect(_state(c).result, const AsyncData<PersonProfile?>(null));
  });

  test('TC-T187-12: tên sai quy tắc không gọi máy chủ; dưới 3 ký tự chỉ báo khi bấm Tìm', () async {
    final repo = FindRepo();
    final c = _container(repo);
    _controller(c).setText('Bình');
    expect(_state(c).problem, UsernameProblem.chars);
    _controller(c).setText('ab');
    expect(_state(c).problem, isNull);
    _controller(c).submit();
    expect(_state(c).problem, UsernameProblem.tooShort);
    _controller(c)
      ..setText('')
      ..submit();
    expect(_state(c).problem, isNull);
    expect(_state(c).result, isNull);
    expect(repo.finds, isEmpty);
  });
}
