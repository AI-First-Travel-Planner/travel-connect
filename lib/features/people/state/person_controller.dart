import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_repository.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/request_keys.dart';

// Mỗi phần tải riêng để một phần lỗi không kéo hỏng cả trang.
// Tắt tự thử lại: màn có nút Thử lại.

final personProfileProvider = FutureProvider.autoDispose.family<PersonProfile, String>(
  (ref, accountId) async => _unwrap(await ref.watch(peopleRepositoryProvider).fetchProfile(accountId)),
  retry: (_, _) => null,
);

final personPostsProvider = FutureProvider.autoDispose.family<List<FeedPost>, String>(
  (ref, accountId) async => _unwrap(await ref.watch(peopleRepositoryProvider).fetchPosts(accountId)),
  retry: (_, _) => null,
);

final personCitiesProvider = FutureProvider.autoDispose.family<List<String>, String>(
  (ref, accountId) async => _unwrap(await ref.watch(peopleRepositoryProvider).fetchVisitedCities(accountId)),
  retry: (_, _) => null,
);

final personTogetherProvider = FutureProvider.autoDispose.family<List<TogetherTrip>, String>(
  (ref, accountId) async => _unwrap(await ref.watch(peopleRepositoryProvider).fetchTripsTogether(accountId)),
  retry: (_, _) => null,
);

/// Tải lại mỗi lần mở tấm mời, để dòng vừa mời khoá theo máy chủ.
final personInviteTripsProvider = FutureProvider.autoDispose.family<List<TripPick>, String>(
  (ref, accountId) async => _unwrap(await ref.watch(peopleRepositoryProvider).fetchTripsToInvite(accountId)),
  retry: (_, _) => null,
);

T _unwrap<T>(Result<T> result) => switch (result) { Ok(:final value) => value, Err(:final failure) => throw failure };

/// Bỏ chặn xong thì tải lại: lúc đang chặn máy chủ chỉ trả hồ sơ rút gọn.
void reloadPerson(WidgetRef ref, String accountId) {
  ref.invalidate(personProfileProvider(accountId));
  ref.invalidate(personPostsProvider(accountId));
  ref.invalidate(personCitiesProvider(accountId));
  ref.invalidate(personTogetherProvider(accountId));
}

/// Số lúc tải đã gồm mình nếu khi đó đang theo dõi, nên chỉ cộng phần chênh.
int? followerCountNow(PersonProfile profile, {required bool following}) {
  final loaded = profile.followerCount;
  return loaded == null ? null : loaded + (following ? 1 : 0) - (profile.isFollowing ? 1 : 0);
}

/// Tổng lượt thích lúc tải, cộng phần mình vừa thích hoặc bỏ thích trong phiên.
int? likeCountNow(PersonProfile profile, List<FeedPost> posts, CommunityInteractions interactions) {
  final loaded = profile.likeCount;
  if (loaded == null) return null;
  return posts.fold<int>(loaded, (sum, p) => sum + interactions.likeCount(p) - p.likeCount);
}

/// Bài hiện trên trang, mới trước. Ẩn cả người chỉ tác động bảng tin nên không lọc ở đây.
List<FeedPost> personVisiblePosts(List<FeedPost> posts, CommunityInteractions interactions) =>
    posts.where((p) => !(interactions.hiddenPosts[p.id] ?? false)).toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

/// Mời và thu lại lời mời; màn chỉ nhận [Failure] để báo, `null` là xong.
class PersonInvites {
  PersonInvites(this._repository);

  final PeopleRepository _repository;
  final _keys = RequestKeys();

  Future<Failure?> invite(String accountId, String tripId) async {
    final payload = (accountId, tripId);
    final failure = _failureOf(
        await _repository.inviteToTrip(accountId: accountId, tripId: tripId, idempotencyKey: _keys.of(payload)));
    if (failure == null) _keys.done(payload);
    return failure;
  }

  Future<Failure?> cancel(String accountId, String tripId) async =>
      _failureOf(await _repository.cancelInvite(accountId: accountId, tripId: tripId));

  static Failure? _failureOf(Result<void> result) => switch (result) { Ok() => null, Err(:final failure) => failure };
}

final personInvitesProvider = Provider<PersonInvites>((ref) => PersonInvites(ref.watch(peopleRepositoryProvider)));
