// TASK-112 · TC-T112-12b, AC-T112-3: chặn mà máy chủ lỗi thì trả lại trạng thái chưa chặn.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';

import '../../../support/fake_community_navigator.dart';

class _BlockFails extends MockCommunityRepository {
  _BlockFails() : super(latency: Duration.zero);

  @override
  Future<Result<void>> setBlocked(String accountId, bool blocked) async => const Err(NetworkFailure());
}

void main() {
  test('TC-T112-12b: chặn lỗi thì trả lỗi và bỏ trạng thái đã chặn', () async {
    final container = communityContainer(_BlockFails());
    addTearDown(container.dispose);
    final interactions = container.read(communityInteractionsProvider.notifier);

    final failure = await interactions.setBlocked('a1', true);

    expect(failure, isA<NetworkFailure>());
    expect(container.read(communityInteractionsProvider).isBlocked('a1'), isFalse);
  });
}
