import '../../../core/result/result.dart';
import '../domain/blocked_people_repository.dart';
import '../domain/blocked_person.dart';
import 'blocked_people_api.dart';

/// Người đã chặn qua `travel-backend` (community-api v0.1.3, TASK-101).
class RemoteBlockedPeopleRepository implements BlockedPeopleRepository {
  RemoteBlockedPeopleRepository({required this._api});

  final BlockedPeopleApi _api;

  @override
  Future<Result<BlockedPeoplePage>> fetch({int limit = 20, int offset = 0}) async =>
      switch (await _api.list(limit: limit, offset: offset)) {
        Ok(:final value) => Ok((
            items: [
              for (final p in value.items)
                BlockedPerson(accountId: p.accountId, displayName: p.displayName, username: p.username),
            ],
            total: value.total,
          )),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<void>> unblock(String accountId) => _api.unblock(accountId);

  @override
  Future<Result<void>> block(String accountId) => _api.block(accountId);
}
