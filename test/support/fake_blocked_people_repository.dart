import 'dart:async';

import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/domain/blocked_people_repository.dart';
import 'package:travel_connect/features/profile/domain/blocked_person.dart';

BlockedPerson blockedPerson(int i, {String? name, String? username}) =>
    BlockedPerson(accountId: 'acc-$i', displayName: name ?? 'Người $i', username: username ?? 'nguoi_$i');

/// Danh sách chặn trong bộ nhớ của test, cư xử như máy chủ: bỏ chặn làm danh sách ngắn lại, chặn lại đưa lên đầu.
class FakeBlockedPeopleRepository implements BlockedPeopleRepository {
  FakeBlockedPeopleRepository([List<BlockedPerson> people = const []]) : people = List.of(people);

  final List<BlockedPerson> people;
  final _known = <String, BlockedPerson>{};

  Failure? fetchFailure;
  Failure? unblockFailure;
  Failure? blockFailure;

  /// Có giá trị thì lời gọi tương ứng đợi tới khi completer xong.
  Completer<void>? fetchGate;
  Completer<void>? unblockGate;

  final offsets = <int>[];
  final unblocked = <String>[];
  final blocked = <String>[];

  @override
  Future<Result<BlockedPeoplePage>> fetch({int limit = 20, int offset = 0}) async {
    offsets.add(offset);
    await fetchGate?.future;
    if (fetchFailure case final failure?) return Err(failure);
    return Ok((items: people.skip(offset).take(limit).toList(), total: people.length));
  }

  @override
  Future<Result<void>> unblock(String accountId) async {
    unblocked.add(accountId);
    await unblockGate?.future;
    if (unblockFailure case final failure?) return Err(failure);
    _known[accountId] = people.firstWhere((p) => p.accountId == accountId);
    people.removeWhere((p) => p.accountId == accountId);
    return const Ok(null);
  }

  @override
  Future<Result<void>> block(String accountId) async {
    blocked.add(accountId);
    if (blockFailure case final failure?) return Err(failure);
    people.insert(0, _known[accountId]!);
    return const Ok(null);
  }
}
