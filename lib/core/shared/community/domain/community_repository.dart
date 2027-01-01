import '../../../result/result.dart';
import 'community_models.dart';

/// Năm cổng dữ liệu cộng đồng, chia theo file contract và nhóm route (TASK-108). Nối backend: viết lớp `Remote…` cho từng cổng rồi đổi một dòng
/// ở `lib/core/di/data_overrides.dart`; màn không phải sửa. Đường dẫn ghi kèm là route `/api/app/v1/community/…`.

/// Bài, thích, lưu (`feed.md`, `saved.md`).
abstract interface class FeedRepository {
  /// `GET /feed?tab=for_you|following`; `nearby` chưa có trên staging. [destinationId]: chỉ bài của thành phố đó.
  Future<Result<CommunityPage<FeedPost>>> fetchFeed(
    FeedTab tab, {
    String? destinationId,
    int limit = 20,
    int offset = 0,
  });

  /// Chuyến công khai có đi qua một điểm đến: `GET /feed?tab=for_you&destinationId=…`, mới trước.
  Future<Result<List<SharedTripPost>>> fetchTripsTo(String destinationId, {int limit = 10});

  /// `GET /posts/{postId}`, nhận mã của cả hai loại bài.
  Future<Result<FeedPost>> fetchPost(String postId);

  /// `PUT`, `DELETE /posts/{postId}/like`.
  Future<Result<({bool isLiked, int likeCount})>> setLiked(String postId, bool liked);

  /// Lưu chuyến chia sẻ: `PUT`, `DELETE /me/saved/shared-trips/{id}`.
  Future<Result<bool>> setSaved(String postId, bool saved);

  /// Lưu bài check-in: `PUT`, `DELETE /me/saved/check-ins/{postId}`.
  Future<Result<bool>> setCheckinSaved(String postId, bool saved);

  /// Bản dịch tiếng Việt của lời kể. Chưa có trên staging.
  Future<Result<String>> translate(String postId);

  /// Chuyến chưa đi xong để thêm nơi vào phần chưa xếp giờ. Thêm và gỡ chưa có trên staging.
  Future<Result<List<TripPick>>> fetchTripsForPlace(String placeId);
  Future<Result<void>> addPlaceToTrip({required String placeId, required String tripId, required String idempotencyKey});
  Future<Result<void>> removePlaceFromTrip({required String placeId, required String tripId});

  /// Gửi bài cho bạn bè hoặc nhóm (`chat.md`). Chưa có trên staging.
  Future<Result<List<SendTarget>>> fetchSendTargets();
  Future<Result<void>> sendPost(String postId, List<String> targetIds, {required String idempotencyKey});
}

/// Hai danh sách theo dõi của một tài khoản: người theo dõi họ, người họ đang theo dõi.
enum FollowListKind { followers, following }

/// Người khác, theo dõi (`profile.md`).
abstract interface class PeopleRepository {
  /// `GET /profiles/{accountId}`.
  Future<Result<PersonProfile>> fetchProfile(String accountId);

  /// `GET /profiles/by-username/{username}`: chỉ khớp đúng nguyên tên. `Ok(null)` là không thấy, gồm cả người mình đã
  /// chặn (TASK-187 §11 A3). RD-13 dùng khi mời vào chuyến.
  Future<Result<PersonProfile?>> findByUsername(String username);

  /// `GET /profiles/search`: khớp một phần tên hiển thị hoặc tên người dùng, không phân biệt hoa thường và dấu. Hồ sơ
  /// riêng tư chỉ ra khi [query] đúng cả tên người dùng. Không trả chính mình và người đã chặn nhau.
  Future<Result<CommunityPage<AuthorRef>>> searchPeople(String query, {int limit = 20, int offset = 0});

  /// Chuyến: `GET /profiles/{accountId}/shared-trips`.
  Future<Result<List<FeedPost>>> fetchPosts(String accountId);

  /// Bài check-in người xem được thấy, mới trước: `GET /profiles/{accountId}/check-ins`. Của mình thì gồm cả bài chỉ
  /// mình xem. Tối đa 50 bài đầu; `total` là tổng của máy chủ.
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId);

  /// Chuyến chung. Chưa có trên staging.
  Future<Result<List<TogetherTrip>>> fetchTripsTogether(String accountId);

  /// `PUT`, `DELETE /profiles/{accountId}/follow`; `followerCount` `null` khi hồ sơ riêng tư.
  Future<Result<({bool isFollowing, int? followerCount})>> setFollowing(String accountId, bool following);

  /// `GET /profiles/{accountId}/followers`, `/following`: mới theo dõi trước.
  Future<Result<CommunityPage<AuthorRef>>> fetchFollowList(
    String accountId,
    FollowListKind kind, {
    int limit = 20,
    int offset = 0,
  });

  /// Chuyến của mình để mời người này; mời và thu lại lời mời. Chưa có trên staging.
  Future<Result<List<TripPick>>> fetchTripsToInvite(String accountId);
  Future<Result<void>> inviteToTrip({required String accountId, required String tripId, required String idempotencyKey});
  Future<Result<void>> cancelInvite({required String accountId, required String tripId});
}

/// Chuyến được chia sẻ (`shared-trip.md`).
abstract interface class SharedTripRepository {
  /// `GET /shared-trips/{id}`.
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId);

  /// `GET /shared-trips/by-link/{linkToken}`: trả mã chuyến, máy chủ ghi luôn quyền xem cho người gọi.
  Future<Result<String>> resolveLink(String linkToken);

  /// `POST /shared-trips/{id}/copies`; đã chép thì trả chuyến cũ với `isNew = false`.
  Future<Result<({String tripId, bool isNew})>> copyTrip(
    String sharedTripId, {
    required String startDate,
    required int budgetVnd,
    int? travelerCount,
    required String idempotencyKey,
  });

  /// Nhờ AI chỉnh, trả mã lượt lên lịch. Chưa có trên staging ⇒ `UnsupportedFailure`.
  Future<Result<String>> requestAdjustment(
    String sharedTripId, {
    required int dayCount,
    required String companions,
    int? budgetVnd,
    List<String> wishes = const [],
    String? note,
    required String idempotencyKey,
  });
}

/// Bình luận của một bài (`feed.md`). Tách khỏi [FeedRepository] để nối riêng (TASK-110).
abstract interface class CommentRepository {
  /// `GET /posts/{postId}/comments`: bình luận gốc, cũ trước, kèm câu trả lời.
  Future<Result<CommunityPage<PostComment>>> fetchComments(String postId, {int limit = 50, int offset = 0});

  /// `POST /posts/{postId}/comments`. Gọi lại thì giữ nguyên [idempotencyKey] (rule 04).
  Future<Result<PostComment>> addComment(
    String postId, {
    required String content,
    String? replyToCommentId,
    required String idempotencyKey,
  });

  /// `DELETE /posts/{postId}/comments/{commentId}`; mất luôn các câu trả lời.
  Future<Result<void>> deleteComment(String postId, String commentId);

  /// `PUT`, `DELETE /posts/{postId}/comments/{commentId}/like`.
  Future<Result<({bool isLiked, int likeCount})>> setCommentLiked(String postId, String commentId, bool liked);
}

/// Ẩn bài, ẩn người, chặn, báo cáo (`safety.md`). Tách khỏi [PeopleRepository] để nối riêng (TASK-112).
abstract interface class SafetyRepository {
  /// `PUT`, `DELETE /hidden-posts/{postId}` và `/hidden-authors/{accountId}`.
  Future<Result<void>> setPostHidden(String postId, bool hidden);
  Future<Result<void>> setAuthorHidden(String accountId, bool hidden);

  /// `PUT`, `DELETE /blocks/{accountId}`; chặn là bỏ theo dõi hai chiều, bỏ chặn không theo dõi lại.
  Future<Result<void>> setBlocked(String accountId, bool blocked);

  /// `POST /reports`.
  Future<Result<void>> report({
    required ReportTarget target,
    required String targetId,
    required ReportReason reason,
    required String idempotencyKey,
  });
}
