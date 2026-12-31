import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_repository.dart';
import '../../../core/shared/community/state/community_providers.dart';

/// Người tôi đang theo dõi, gợi ý ở tấm mời. Khoá là mã tài khoản của tôi.
final inviteFollowingProvider = FutureProvider.autoDispose.family<List<AuthorRef>, String>(
  (ref, accountId) async {
    ref.watch(communitySessionProvider);
    final result = await ref
        .watch(peopleRepositoryProvider)
        .fetchFollowList(accountId, FollowListKind.following, limit: 50);
    return switch (result) {
      Ok(:final value) => value.items,
      Err(:final failure) => throw failure,
    };
  },
  retry: (_, _) => null,
);

/// Người có đúng tên người dùng này; `null` là không có. Route `by-username` chỉ khớp đúng tên.
final invitePersonProvider = FutureProvider.autoDispose.family<AuthorRef?, String>(
  (ref, username) async {
    ref.watch(communitySessionProvider);
    return switch (await ref.watch(peopleRepositoryProvider).findByUsername(username)) {
      Ok(:final value) => value == null
          ? null
          : AuthorRef(
              accountId: value.accountId,
              displayName: value.displayName,
              username: value.username,
              avatar: value.avatar,
              isFollowing: value.isFollowing,
            ),
      Err(:final failure) => throw failure,
    };
  },
  retry: (_, _) => null,
);
