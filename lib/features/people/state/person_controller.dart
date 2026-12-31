import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/destination_catalog.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_repository.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/person_checkins.dart';
import '../../../core/shared/community/state/request_keys.dart';
import '../../../core/shared/visited_map/domain/visited_city.dart';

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
  ref.invalidate(personCheckinsProvider(accountId));
  ref.invalidate(personTogetherProvider(accountId));
}

/// Số lúc tải đã gồm mình nếu khi đó đang theo dõi, nên chỉ cộng phần chênh.
int? followerCountNow(PersonProfile profile, {required bool following}) {
  final loaded = profile.followerCount;
  return loaded == null ? null : loaded + (following ? 1 : 0) - (profile.isFollowing ? 1 : 0);
}

/// Tổng lượt thích lúc tải, cộng phần mình vừa thích hoặc bỏ thích trong phiên. Máy chủ chỉ đếm bài công khai
/// (community-api §3.1) nên bài check-in mức khác không cộng.
int? likeCountNow(PersonProfile profile, List<FeedPost> posts, CommunityInteractions interactions) {
  final loaded = profile.likeCount;
  if (loaded == null) return null;
  return posts
      .where((p) => p is! CheckinPost || p.visibility == null || p.visibility == PostVisibility.public)
      .fold<int>(loaded, (sum, p) => sum + interactions.likeCount(p) - p.likeCount);
}

/// Bài hiện trên trang, mới trước. Ẩn cả người chỉ tác động bảng tin nên không lọc ở đây.
List<FeedPost> personVisiblePosts(List<FeedPost> posts, CommunityInteractions interactions) =>
    posts.where((p) => !(interactions.hiddenPosts[p.id] ?? false)).toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

/// Số trên thẻ Check-in: tổng của máy chủ, trừ bài vừa ẩn trong phiên. Chưa đọc được là 0.
int personCheckinCount(CommunityPage<CheckinPost>? page, CommunityInteractions interactions) => page == null
    ? 0
    : page.total - page.items.length + personVisiblePosts(page.items, interactions).length;

/// Thành phố đã tới, suy từ các chuyến và nơi check-in đang hiện (mới trước). Nơi không có toạ độ thì không lên bản đồ
/// (AC-KP-68.3); "TP.HCM" và "Hồ Chí Minh" là một, ghi theo tên gặp trước.
List<VisitedCity> personVisitedCities(List<FeedPost> posts) {
  final cities = <String, VisitedCity>{};
  for (final post in posts) {
    final names = switch (post) {
      SharedTripPost(:final trip) => trip.destinationNames,
      CheckinPost(:final place) => [?place.destinationName],
    };
    for (final name in names) {
      final place = DestinationCatalog.find(name);
      final lat = place?.lat, lng = place?.lng;
      if (place == null || lat == null || lng == null) continue;
      cities.putIfAbsent(
          place.name, () => VisitedCity(name: name, lat: lat, lng: lng, photo: DestinationCatalog.coverFor(name)));
    }
  }
  return cities.values.toList();
}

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
