import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';
import 'community_mock_data.dart';

/// Bản giả của năm cổng cộng đồng, giữ trạng thái trong phiên và theo đúng quy tắc máy chủ.
/// Sang chốt 24/12/2026 cho dùng ở RD-60, 09, 08, 10 tới khi nối backend; đổi ở `data_overrides.dart`.
class MockCommunityRepository
    implements FeedRepository, CommentRepository, PeopleRepository, SafetyRepository, SharedTripRepository {
  MockCommunityRepository({this.latency = const Duration(milliseconds: 350), DateTime Function()? now}) : _now = now ?? DateTime.now {
    for (final MapEntry(key: postId, value: says) in mockComments.entries) {
      _comments[postId] = [
        for (final (i, (who, day, text, likes, parent)) in says.indexed)
          _Say(
            id: '$postId.$i',
            who: who,
            // `t2`, `s1` là bài mùa hè, các bài còn lại tháng 12.
            at: DateTime(2026, postId == 't2' ? 7 : (postId == 's1' ? 8 : 12), day, 12, i),
            text: text,
            likes: likes,
            parent: parent == null ? null : '$postId.$parent',
          ),
      ];
    }
  }

  final Duration latency;
  final DateTime Function() _now;

  /// Test đặt lỗi để thử trạng thái lỗi, mất mạng; `null` là chạy bình thường.
  Failure? failWith;

  final _liked = <String>{};
  final _saved = <String>{};
  final _following = <String>{};
  final _hiddenPosts = <String>{};
  final _hiddenAuthors = <String>{};
  final _blocked = <String>{};
  final _likedComments = <String>{};
  final _reportedComments = <String>{};
  final _comments = <String, List<_Say>>{};
  final _sentByKey = <String, String>{};
  final _tripsWithPlace = <(String, String)>{};
  final _invited = <(String, String)>{};
  final _copies = <String, String>{};
  var _nextId = 0;

  Future<Result<T>> _reply<T>(Result<T> Function() body) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final failure = failWith;
    return failure == null ? body() : Err(failure);
  }

  /// Câu theo `community-api.md` §4.
  static const _messages = {
    'COMMUNITY_POST_NOT_FOUND': 'Không tìm thấy bài đăng.',
    'COMMUNITY_COMMENT_NOT_FOUND': 'Không tìm thấy bình luận.',
    'COMMUNITY_PROFILE_NOT_FOUND': 'Không tìm thấy người dùng.',
    'COMMUNITY_BLOCKED': 'Bạn đã chặn người này. Bỏ chặn để tiếp tục.',
    'COMMUNITY_SHARED_TRIP_NOT_FOUND': 'Không tìm thấy chuyến đi được chia sẻ.',
    'COMMUNITY_COPY_OWN_TRIP': 'Đây là chuyến của bạn.',
  };

  static Err<T> _notFound<T>(String code) => Err(ApiFailure(code: code, messageVi: _messages[code]));

  // ---- Dựng model ----

  AuthorRef _author(String id) {
    final p = mockPeople.firstWhere((p) => p.id == id);
    return AuthorRef(accountId: id, displayName: p.name, username: p.username, isFollowing: _following.contains(id));
  }

  int _commentCount(String postId) => _visibleSays(postId).length;

  CheckinPost _checkin(MockCheckin c) => CheckinPost(
        id: c.id,
        author: _author(c.who),
        place: PostPlace(
          placeId: 'place-${c.id}',
          name: c.place,
          address: c.address,
          destinationName: c.city,
          rating: c.rating,
          ratingCount: c.ratingCount,
          distanceKm: c.km,
        ),
        publishedAt: c.at,
        isMine: c.who == mockMeId,
        caption: c.text,
        photos: [for (final p in c.photos) CommunityPhoto.asset(p)],
        ratings: FourRatings(food: c.marks[0], price: c.marks[1], space: c.marks[2], service: c.marks[3]),
        isVerified: c.verified,
        likeCount: c.likes + (_liked.contains(c.id) ? 1 : 0),
        commentCount: _commentCount(c.id),
        isLiked: _liked.contains(c.id),
        isSaved: _saved.contains(c.id),
      );

  List<SharedDay> _days(MockTrip t) => [
        for (final (i, line) in t.days.indexed)
          SharedDay(
            dayIndex: i + 1,
            date: t.start == null ? null : _isoDate(DateTime.parse(t.start!), i),
            lodgingName: i < t.days.length - 1 ? t.lodging : null,
            activities: [
              for (final (j, raw) in (line.isEmpty ? const <String>[] : line.split(', ')).indexed)
                _activity('${t.id}-$i-$j', raw),
            ],
          ),
      ];

  static SharedActivity _activity(String id, String raw) {
    final slash = raw.lastIndexOf('/');
    final name = raw.substring(6, slash);
    final photo = mockPlacePhotos[name];
    return SharedActivity(
      placeId: 'place-$id',
      name: name,
      type: StopType.values[int.parse(raw.substring(slash + 1))],
      startTime: raw.substring(0, 5),
      photo: photo == null ? null : CommunityPhoto.asset(photo),
    );
  }

  static String _isoDate(DateTime start, int plusDays) =>
      DateTime.utc(start.year, start.month, start.day + plusDays).toIso8601String().substring(0, 10);

  SharedTripSummary _trip(MockTrip t) {
    final stops = _days(t).expand((d) => d.activities).toList();
    final counts = <StopType, int>{};
    for (final s in stops) {
      counts[s.type] = (counts[s.type] ?? 0) + 1;
    }
    return SharedTripSummary(
      id: t.id,
      author: _author(t.who),
      destinationNames: t.places,
      dayCount: t.days.length,
      activityCount: stops.length,
      isMine: t.who == mockMeId,
      caption: t.text,
      travelerCount: t.people,
      startDate: t.start,
      endDate: t.start == null ? null : _isoDate(DateTime.parse(t.start!), t.days.length - 1),
      totalCostVnd: t.cost,
      isCostIncomplete: t.costIncomplete,
      stopCounts: [for (final e in counts.entries) StopCount(type: e.key, count: e.value)]
        ..sort((a, b) => b.count.compareTo(a.count)),
      likeCount: t.likes + (_liked.contains(t.id) ? 1 : 0),
      commentCount: _commentCount(t.id),
      isLiked: _liked.contains(t.id),
      isSaved: _saved.contains(t.id),
      copiedTripId: _copies[t.id],
      publishedAt: t.at,
      photos: [for (final p in t.photos) CommunityPhoto.asset(p)],
      useCount: t.uses + (_copies.containsKey(t.id) ? 1 : 0),
      viewCount: t.views,
      sourceLanguage: t.lang,
    );
  }

  List<FeedPost> _all() => [...mockCheckins.map(_checkin), ...mockTrips.map((t) => SharedTripPost(_trip(t)))]
    ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

  bool _visible(FeedPost p) =>
      !_hiddenPosts.contains(p.id) && !_hiddenAuthors.contains(p.author.accountId) && !_blocked.contains(p.author.accountId);

  FeedPost? _find(String id) => _all().where((p) => p.id == id && !_blocked.contains(p.author.accountId)).firstOrNull;

  // ---- FeedRepository ----

  /// Dữ liệu mẫu không chia theo thành phố nên bỏ qua [destinationId].
  @override
  Future<Result<CommunityPage<FeedPost>>> fetchFeed(
    FeedTab tab, {
    String? destinationId,
    int limit = 20,
    int offset = 0,
  }) => _reply(() {
        final posts = _all().where((p) => _visible(p)).toList();
        final picked = switch (tab) {
          FeedTab.forYou => posts,
          FeedTab.following => posts.where((p) => !p.isMine && _following.contains(p.author.accountId)).toList(),
          FeedTab.nearby => posts.whereType<CheckinPost>().where((p) => p.place.distanceKm! <= 15).toList()
            ..sort((a, b) => a.place.distanceKm!.compareTo(b.place.distanceKm!)),
        };
        return Ok(CommunityPage(items: picked.skip(offset).take(limit).toList(), total: picked.length));
      });

  /// Chuyến mẫu không có mã điểm đến của máy chủ nên không khớp điểm đến nào.
  @override
  Future<Result<List<SharedTripPost>>> fetchTripsTo(String destinationId, {int limit = 10}) =>
      _reply(() => const Ok([]));

  @override
  Future<Result<FeedPost>> fetchPost(String postId) => _reply(() {
        final post = _find(postId);
        return post == null ? _notFound('COMMUNITY_POST_NOT_FOUND') : Ok(post);
      });

  @override
  Future<Result<({bool isLiked, int likeCount})>> setLiked(String postId, bool liked) => _reply(() {
        if (_find(postId) == null) return _notFound('COMMUNITY_POST_NOT_FOUND');
        liked ? _liked.add(postId) : _liked.remove(postId);
        return Ok((isLiked: liked, likeCount: _find(postId)!.likeCount));
      });

  @override
  Future<Result<bool>> setSaved(String postId, bool saved) => _reply(() {
        saved ? _saved.add(postId) : _saved.remove(postId);
        return Ok(saved);
      });

  @override
  Future<Result<bool>> setCheckinSaved(String postId, bool saved) => setSaved(postId, saved);

  List<_Say> _visibleSays(String postId) {
    final says = _comments[postId] ?? const <_Say>[];
    bool shown(_Say s) => !_blocked.contains(s.who) && !_reportedComments.contains(s.id);
    final roots = {for (final s in says) if (s.parent == null && shown(s)) s.id};
    return says.where((s) => shown(s) && (s.parent == null || roots.contains(s.parent))).toList();
  }

  PostComment _comment(String postId, _Say s, {List<PostComment> replies = const []}) => PostComment(
        id: s.id,
        postId: postId,
        parentCommentId: s.parent,
        author: _author(s.who),
        content: s.text,
        createdAt: s.at,
        likeCount: s.likes + (_likedComments.contains(s.id) ? 1 : 0),
        isLiked: _likedComments.contains(s.id),
        canDelete: s.who == mockMeId || (_find(postId)?.isMine ?? false),
        replies: replies,
      );

  @override
  Future<Result<CommunityPage<PostComment>>> fetchComments(String postId, {int limit = 50, int offset = 0}) => _reply(() {
        if (_find(postId) == null) return _notFound('COMMUNITY_POST_NOT_FOUND');
        final says = _visibleSays(postId);
        final roots = says.where((s) => s.parent == null).toList();
        return Ok(CommunityPage(
          items: [
            for (final r in roots.skip(offset).take(limit))
              _comment(postId, r, replies: [
                for (final s in says)
                  if (s.parent == r.id) _comment(postId, s),
              ]),
          ],
          total: roots.length,
        ));
      });

  @override
  Future<Result<PostComment>> addComment(
    String postId, {
    required String content,
    String? replyToCommentId,
    required String idempotencyKey,
  }) =>
      _reply(() {
        if (_find(postId) == null) return _notFound('COMMUNITY_POST_NOT_FOUND');
        final says = _comments.putIfAbsent(postId, () => []);
        // Gửi lại cùng khoá thì trả bình luận đã tạo, không viết hai lần.
        final sent = says.where((s) => s.id == _sentByKey[idempotencyKey]).firstOrNull;
        if (sent != null) return Ok(_comment(postId, sent));
        final target = says.where((s) => s.id == replyToCommentId).firstOrNull;
        if (replyToCommentId != null && target == null) return _notFound('COMMUNITY_COMMENT_PARENT_INVALID');
        final say = _Say(
          id: '$postId.new${_nextId++}',
          who: mockMeId,
          at: _now(),
          text: content.trim(),
          likes: 0,
          parent: target?.parent ?? target?.id,
        );
        says.add(say);
        _sentByKey[idempotencyKey] = say.id;
        return Ok(_comment(postId, say));
      });

  @override
  Future<Result<void>> deleteComment(String postId, String commentId) => _reply(() {
        _comments[postId]?.removeWhere((s) => s.id == commentId || s.parent == commentId);
        return const Ok(null);
      });

  @override
  Future<Result<({bool isLiked, int likeCount})>> setCommentLiked(String postId, String commentId, bool liked) => _reply(() {
        final say = _comments[postId]?.where((s) => s.id == commentId).firstOrNull;
        if (say == null) return _notFound('COMMUNITY_COMMENT_NOT_FOUND');
        liked ? _likedComments.add(commentId) : _likedComments.remove(commentId);
        return Ok((isLiked: liked, likeCount: say.likes + (liked ? 1 : 0)));
      });

  @override
  Future<Result<String>> translate(String postId) => _reply(() {
        final vi = mockTrips.where((t) => t.id == postId).firstOrNull?.vi;
        return vi == null ? const Err(UnsupportedFailure()) : Ok(vi);
      });

  @override
  Future<Result<List<TripPick>>> fetchTripsForPlace(String placeId) => _reply(() => Ok([
        for (final t in mockMyTrips)
          _pick(t, _tripsWithPlace.contains((t.tripId, placeId)) ? TripPickState.alreadyHasPlace : TripPickState.available),
      ]));

  static TripPick _pick(TripPick t, TripPickState state) => TripPick(
      tripId: t.tripId, title: t.title, startDate: t.startDate, endDate: t.endDate, cover: t.cover, state: state);

  @override
  Future<Result<void>> addPlaceToTrip({required String placeId, required String tripId, required String idempotencyKey}) => _reply(() {
        _tripsWithPlace.add((tripId, placeId));
        return const Ok(null);
      });

  @override
  Future<Result<void>> removePlaceFromTrip({required String placeId, required String tripId}) => _reply(() {
        _tripsWithPlace.remove((tripId, placeId));
        return const Ok(null);
      });

  @override
  Future<Result<List<SendTarget>>> fetchSendTargets() => _reply(() => Ok([
        const SendTarget(id: 'g-da-nang', name: 'Đà Nẵng', memberCount: 3, photo: CommunityPhoto.asset('danang')),
        for (final p in mockPeople)
          if (p.id != mockMeId && p.id != 'u-lan-chi' && !_blocked.contains(p.id)) SendTarget(id: p.id, name: p.name),
      ]));

  @override
  Future<Result<void>> sendPost(String postId, List<String> targetIds, {required String idempotencyKey}) => _reply(() => const Ok(null));

  // ---- PeopleRepository ----

  @override
  Future<Result<PersonProfile>> fetchProfile(String accountId) => _reply(() {
        final p = mockPeople.where((p) => p.id == accountId).firstOrNull;
        if (p == null) return _notFound('COMMUNITY_PROFILE_NOT_FOUND');
        final blocked = _blocked.contains(accountId);
        final following = _following.contains(accountId);
        return Ok(PersonProfile(
          accountId: accountId,
          displayName: p.name,
          username: p.username,
          bio: blocked ? null : p.bio,
          followerCount: blocked ? null : p.followers + (following ? 1 : 0),
          likeCount: blocked ? null : _postsOf(accountId).fold<int>(0, (sum, post) => sum + post.likeCount),
          isMe: accountId == mockMeId,
          isFollowing: following,
          isFollowedBy: !blocked && p.followsMe,
          isBlocked: blocked,
          isAuthorHidden: _hiddenAuthors.contains(accountId),
        ));
      });

  @override
  Future<Result<PersonProfile?>> findByUsername(String username) async {
    final id = mockPeople.where((p) => p.username == username && !_blocked.contains(p.id)).firstOrNull?.id;
    return id == null ? _reply(() => const Ok(null)) : fetchProfile(id);
  }

  @override
  Future<Result<CommunityPage<AuthorRef>>> searchPeople(String query, {int limit = 20, int offset = 0}) => _reply(() {
        final text = query.toLowerCase();
        final ids = [
          for (final p in mockPeople)
            if (p.id != mockMeId && !_blocked.contains(p.id))
              if (p.name.toLowerCase().contains(text) || p.username.contains(text)) p.id,
        ];
        return Ok(CommunityPage(items: [for (final id in ids.skip(offset).take(limit)) _author(id)], total: ids.length));
      });

  List<FeedPost> _postsOf(String accountId) =>
      _all().where((p) => p.author.accountId == accountId && !_blocked.contains(accountId)).toList();

  @override
  Future<Result<List<FeedPost>>> fetchPosts(String accountId) =>
      _reply(() => Ok(_postsOf(accountId).whereType<SharedTripPost>().toList()));

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) => _reply(() {
        final checkins = _postsOf(accountId).whereType<CheckinPost>().toList();
        return Ok(CommunityPage(items: checkins, total: checkins.length));
      });

  @override
  Future<Result<List<TogetherTrip>>> fetchTripsTogether(String accountId) => _reply(() => Ok([
        if (accountId == 'u-minh-anh')
          const TogetherTrip(tripId: 'my-da-nang', title: 'Đà Nẵng', isFinished: false, cover: CommunityPhoto.asset('danang')),
      ]));

  @override
  Future<Result<({bool isFollowing, int? followerCount})>> setFollowing(String accountId, bool following) => _reply(() {
        final person = mockPeople.where((p) => p.id == accountId).firstOrNull;
        if (person == null) return _notFound('COMMUNITY_PROFILE_NOT_FOUND');
        if (_blocked.contains(accountId)) return _notFound('COMMUNITY_BLOCKED');
        following ? _following.add(accountId) : _following.remove(accountId);
        return Ok((isFollowing: following, followerCount: person.followers + (following ? 1 : 0)));
      });

  /// Coi như mọi tài khoản đều là mình: dữ liệu mẫu chỉ biết ai theo dõi mình và mình theo dõi ai.
  @override
  Future<Result<CommunityPage<AuthorRef>>> fetchFollowList(
    String accountId,
    FollowListKind kind, {
    int limit = 20,
    int offset = 0,
  }) =>
      _reply(() {
        final ids = switch (kind) {
          FollowListKind.followers => [for (final p in mockPeople) if (p.followsMe) p.id],
          FollowListKind.following => _following.toList().reversed,
        }.where((id) => !_blocked.contains(id));
        return Ok(CommunityPage(items: [for (final id in ids.skip(offset).take(limit)) _author(id)], total: ids.length));
      });

  @override
  Future<Result<void>> setPostHidden(String postId, bool hidden) => _reply(() {
        hidden ? _hiddenPosts.add(postId) : _hiddenPosts.remove(postId);
        return const Ok(null);
      });

  @override
  Future<Result<void>> setAuthorHidden(String accountId, bool hidden) => _reply(() {
        hidden ? _hiddenAuthors.add(accountId) : _hiddenAuthors.remove(accountId);
        return const Ok(null);
      });

  @override
  Future<Result<void>> setBlocked(String accountId, bool blocked) => _reply(() {
        if (blocked) {
          _blocked.add(accountId);
          _following.remove(accountId);
        } else {
          _blocked.remove(accountId);
        }
        return const Ok(null);
      });

  @override
  Future<Result<void>> report({
    required ReportTarget target,
    required String targetId,
    required ReportReason reason,
    required String idempotencyKey,
  }) =>
      _reply(() {
        // Bình luận mình đã báo cáo không còn hiện với mình (feed.md §2.3).
        if (target == ReportTarget.comment) _reportedComments.add(targetId);
        return const Ok(null);
      });

  @override
  Future<Result<List<TripPick>>> fetchTripsToInvite(String accountId) => _reply(() => Ok([
        for (final t in mockMyTrips)
          _pick(
            t,
            accountId == 'u-minh-anh' && t.tripId == 'my-da-nang'
                ? TripPickState.joined
                : _invited.contains((t.tripId, accountId))
                    ? TripPickState.invited
                    : TripPickState.available,
          ),
      ]));

  @override
  Future<Result<void>> inviteToTrip({required String accountId, required String tripId, required String idempotencyKey}) => _reply(() {
        _invited.add((tripId, accountId));
        return const Ok(null);
      });

  @override
  Future<Result<void>> cancelInvite({required String accountId, required String tripId}) => _reply(() {
        _invited.remove((tripId, accountId));
        return const Ok(null);
      });

  // ---- SharedTripRepository ----

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) => _reply(() {
        final t = mockTrips.where((t) => t.id == sharedTripId && !_blocked.contains(t.who)).firstOrNull;
        return t == null
            ? _notFound('COMMUNITY_SHARED_TRIP_NOT_FOUND')
            : Ok(SharedTripDetail(summary: _trip(t), days: _days(t)));
      });

  /// Dữ liệu mẫu không có link: token là chính mã chuyến.
  @override
  Future<Result<String>> resolveLink(String linkToken) async => switch (await fetchSharedTrip(linkToken)) {
        Ok(:final value) => Ok(value.summary.id),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<({String tripId, bool isNew})>> copyTrip(
    String sharedTripId, {
    required String startDate,
    required int budgetVnd,
    int? travelerCount,
    required String idempotencyKey,
  }) =>
      _reply(() {
        final t = mockTrips.where((t) => t.id == sharedTripId).firstOrNull;
        if (t == null) return _notFound('COMMUNITY_SHARED_TRIP_NOT_FOUND');
        if (t.who == mockMeId) return _notFound('COMMUNITY_COPY_OWN_TRIP');
        final old = _copies[sharedTripId];
        if (old != null) return Ok((tripId: old, isNew: false));
        return Ok((tripId: _copies[sharedTripId] = 'copy-$sharedTripId', isNew: true));
      });

  @override
  Future<Result<String>> requestAdjustment(
    String sharedTripId, {
    required int dayCount,
    required String companions,
    int? budgetVnd,
    List<String> wishes = const [],
    String? note,
    required String idempotencyKey,
  }) =>
      _reply(() => const Err(UnsupportedFailure()));
}

class _Say {
  const _Say({required this.id, required this.who, required this.at, required this.text, required this.likes, this.parent});

  final String id;
  final String who;
  final DateTime at;
  final String text;
  final int likes;
  final String? parent;
}
