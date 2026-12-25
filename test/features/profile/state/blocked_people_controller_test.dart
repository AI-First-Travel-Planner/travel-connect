// TASK-101 · TC-04 → TC-13: tải tiếp, bỏ chặn, hoàn tác và rời màn giữa chừng.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/state/blocked_people_controller.dart';

import '../../../support/fake_blocked_people_repository.dart';

Future<(ProviderContainer, ProviderSubscription<Object?>)> _open(FakeBlockedPeopleRepository repo) async {
  final c = ProviderContainer(
    overrides: [blockedPeopleRepositoryProvider.overrideWithValue(repo)],
    retry: (_, _) => null,
  );
  addTearDown(c.dispose);
  final sub = c.listen(blockedPeopleControllerProvider, (_, _) {});
  await c.read(blockedPeopleControllerProvider.future);
  return (c, sub);
}

BlockedPeopleController _actions(ProviderContainer c) => c.read(blockedPeopleControllerProvider.notifier);
BlockedPeopleState _state(ProviderContainer c) => c.read(blockedPeopleControllerProvider).requireValue;
Set<String> _ids(ProviderContainer c) => _state(c).people.map((p) => p.accountId).toSet();

void main() {
  test('TC-04 · tải tiếp từ số người đang có, đủ 25, hết thì không gọi nữa', () async {
    final repo = FakeBlockedPeopleRepository([for (var i = 0; i < 25; i++) blockedPerson(i)]);
    final (c, _) = await _open(repo);
    expect(_state(c).hasMore, isTrue);

    await _actions(c).loadMore();
    await _actions(c).loadMore();

    expect(repo.offsets, [0, 20]);
    expect(_state(c).people, hasLength(25));
    expect(_ids(c), hasLength(25));
    expect(_state(c).hasMore, isFalse);
  });

  test('TC-05 · bỏ chặn một người rồi tải tiếp: offset 19, không sót ai', () async {
    final repo = FakeBlockedPeopleRepository([for (var i = 0; i < 25; i++) blockedPerson(i)]);
    final (c, _) = await _open(repo);

    await _actions(c).unblock(_state(c).people[3]);
    await _actions(c).loadMore();

    expect(repo.offsets, [0, 19]);
    expect(_ids(c), {for (var i = 0; i < 25; i++) if (i != 3) 'acc-$i'});
  });

  test('trang sau chỉ có người đã hiện thì dừng, không gọi mãi', () async {
    final repo = FakeBlockedPeopleRepository([for (var i = 0; i < 25; i++) blockedPerson(i)]);
    final (c, _) = await _open(repo);
    repo.people.replaceRange(20, 25, [for (var i = 0; i < 5; i++) blockedPerson(i)]);

    await _actions(c).loadMore();

    expect(_state(c).people, hasLength(20));
    expect(_state(c).hasMore, isFalse);
  });

  test('trang đầu có người trùng thì chỉ hiện một lần', () async {
    final (c, _) = await _open(FakeBlockedPeopleRepository([blockedPerson(1), blockedPerson(1), blockedPerson(2)]));

    expect(_state(c).people.map((p) => p.accountId), ['acc-1', 'acc-2']);
  });

  test('TC-06 · trang sau lỗi thì giữ 20 người, thử lại đủ 25', () async {
    final repo = FakeBlockedPeopleRepository([for (var i = 0; i < 25; i++) blockedPerson(i)]);
    final (c, _) = await _open(repo);
    repo.fetchFailure = const OfflineFailure();

    await _actions(c).loadMore();
    expect(_state(c).people, hasLength(20));
    expect(_state(c).moreFailure, isA<OfflineFailure>());

    repo.fetchFailure = null;
    await _actions(c).loadMore();
    expect(_state(c).people, hasLength(25));
    expect(_state(c).moreFailure, isNull);
  });

  test('TC-08 · đang bỏ chặn thì lời gọi khác bị bỏ qua, không tải tiếp', () async {
    final repo = FakeBlockedPeopleRepository([for (var i = 0; i < 25; i++) blockedPerson(i)])
      ..unblockGate = Completer();
    final (c, _) = await _open(repo);
    final people = _state(c).people;

    final first = _actions(c).unblock(people[0]);
    expect(_state(c).busyId, 'acc-0');
    expect(await _actions(c).unblock(people[0]), isNull);
    expect(await _actions(c).unblock(people[1]), isNull);
    await _actions(c).loadMore();
    repo.unblockGate!.complete();
    await first;

    expect(repo.unblocked, ['acc-0']);
    expect(repo.offsets, [0]);
    expect(_state(c).busyId, isNull);
  });

  test('TC-09 · bỏ chặn lỗi thì giữ người đó', () async {
    final repo = FakeBlockedPeopleRepository([blockedPerson(1)])..unblockFailure = const ServerFailure();
    final (c, _) = await _open(repo);

    final result = await _actions(c).unblock(_state(c).people.single);

    expect((result! as Err).failure, isA<ServerFailure>());
    expect(_ids(c), {'acc-1'});
    expect(_state(c).busyId, isNull);
  });

  test('TC-10 · tài khoản không còn: bỏ dòng, không cho hoàn tác', () async {
    final repo = FakeBlockedPeopleRepository([blockedPerson(1), blockedPerson(2)])
      ..unblockFailure = const ApiFailure(code: 'COMMUNITY_PROFILE_NOT_FOUND');
    final (c, _) = await _open(repo);

    final result = await _actions(c).unblock(_state(c).people.first);

    expect((result! as Ok<bool>).value, isFalse);
    expect(_ids(c), {'acc-2'});
  });

  test('TC-11 · hoàn tác chặn lại rồi đọc lại danh sách', () async {
    final repo = FakeBlockedPeopleRepository([blockedPerson(1), blockedPerson(2)]);
    final (c, _) = await _open(repo);
    await _actions(c).unblock(_state(c).people[1]);

    expect(await _actions(c).undo('acc-2'), isNull);
    await c.read(blockedPeopleControllerProvider.future);

    expect(repo.blocked, ['acc-2']);
    expect(repo.offsets, [0, 0]);
    expect(_ids(c), {'acc-1', 'acc-2'});
  });

  test('TC-11 · hoàn tác lỗi: trả lỗi, không hiện lại', () async {
    final repo = FakeBlockedPeopleRepository([blockedPerson(1), blockedPerson(2)])
      ..blockFailure = const OfflineFailure();
    final (c, _) = await _open(repo);
    await _actions(c).unblock(_state(c).people[1]);

    expect(await _actions(c).undo('acc-2'), isA<OfflineFailure>());
    expect(_ids(c), {'acc-1'});
    expect(_state(c).busyId, isNull);
  });

  test('hoàn tác trong lúc bỏ chặn người khác: xong lần lượt, danh sách đúng máy chủ', () async {
    final repo = FakeBlockedPeopleRepository([blockedPerson(1), blockedPerson(2), blockedPerson(3)]);
    final (c, _) = await _open(repo);
    await _actions(c).unblock(_state(c).people[0]);
    repo.unblockGate = Completer();
    final second = _actions(c).unblock(_state(c).people[0]);
    final undo = _actions(c).undo('acc-1');
    await Future<void>.delayed(Duration.zero);
    expect(repo.blocked, isEmpty);

    repo.unblockGate!.complete();
    await second;
    await undo;
    await c.read(blockedPeopleControllerProvider.future);

    expect(_ids(c), {'acc-1', 'acc-3'});
  });

  test('bỏ chặn hết trang đầu mà còn người thì tự tải tiếp', () async {
    final repo = FakeBlockedPeopleRepository([for (var i = 0; i < 21; i++) blockedPerson(i)]);
    final (c, _) = await _open(repo);
    for (var i = 0; i < 20; i++) {
      await _actions(c).unblock(_state(c).people.first);
    }
    await Future<void>.delayed(Duration.zero);

    expect(_ids(c), {'acc-20'});
  });

  test('hết người đang hiện mà trang sau chậm: báo xong ngay, hoàn tác không bị trang cũ ghi đè', () async {
    final repo = FakeBlockedPeopleRepository([for (var i = 0; i < 21; i++) blockedPerson(i)]);
    final (c, _) = await _open(repo);
    for (var i = 0; i < 19; i++) {
      await _actions(c).unblock(_state(c).people.first);
    }
    repo
      ..unblockGate = Completer()
      ..fetchGate = Completer();
    final last = _actions(c).unblock(_state(c).people.single);
    final undo = _actions(c).undo('acc-0');
    repo.unblockGate!.complete();
    expect((await last)! as Ok<bool>, isA<Ok<bool>>());
    await Future<void>.delayed(Duration.zero);
    expect(repo.blocked, isEmpty);

    repo.fetchGate!.complete();
    await undo;
    await c.read(blockedPeopleControllerProvider.future);
    expect(_ids(c), {'acc-0', 'acc-20'});
  }, timeout: const Timeout(Duration(seconds: 20)));

  test('TC-13 · rời màn khi đang bỏ chặn: không exception, vẫn hoàn tác được', () async {
    final repo = FakeBlockedPeopleRepository([blockedPerson(1)])..unblockGate = Completer();
    final (c, sub) = await _open(repo);
    final actions = _actions(c);
    final pending = actions.unblock(_state(c).people.single);

    sub.close();
    await c.pump();
    repo.unblockGate!.complete();

    expect((await pending)! as Ok<bool>, isA<Ok<bool>>());
    expect(await actions.undo('acc-1'), isNull);
    expect(repo.blocked, ['acc-1']);
  });
}
