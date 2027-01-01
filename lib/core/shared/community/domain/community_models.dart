/// Mô hình cộng đồng dùng chung cho RD-60, RD-09, RD-08, RD-10.
/// Tên field theo schema staging (`/v3/api-docs`, 24/12/2026). Field staging chưa có ghi "chưa có trên staging"
/// và để nullable: nối backend xong mà vẫn thiếu thì màn ẩn phần đó, không hiện 0.
library;

import '../../../map/map_types.dart';

/// Một ảnh: máy chủ trả [url]; dữ liệu mẫu dùng [assetKey] trong `assets/photos`.
class CommunityPhoto {
  const CommunityPhoto.asset(String this.assetKey) : url = null, mediaId = null;
  const CommunityPhoto.network(String this.url, {this.mediaId}) : assetKey = null;

  final String? url;
  final String? assetKey;

  /// Mã ảnh trên máy chủ, dùng khi sửa bài check-in.
  final String? mediaId;
}

/// `ProfileSummaryResponse`.
class AuthorRef {
  const AuthorRef({required this.accountId, required this.displayName, this.username, this.isFollowing = false, this.avatar});

  final String accountId;
  final String displayName;
  final String? username;
  final bool isFollowing;

  /// `null` thì hiện chữ tắt của tên.
  final CommunityPhoto? avatar;
}

/// `ProfileResponse`. Hồ sơ riêng tư: số đếm và [bio] là `null`.
class PersonProfile {
  const PersonProfile({
    required this.accountId,
    required this.displayName,
    this.username,
    this.bio,
    this.isPrivate = false,
    this.followerCount,
    this.followingCount,
    this.likeCount,
    this.isMe = false,
    this.isFollowing = false,
    this.isFollowedBy = false,
    this.isBlocked = false,
    this.isAuthorHidden = false,
    this.avatar,
  });

  final String accountId;
  final String displayName;
  final String? username;
  final String? bio;
  final bool isPrivate;
  final int? followerCount;
  final int? followingCount;
  final int? likeCount;
  final bool isMe;
  final bool isFollowing;
  final bool isFollowedBy;
  final bool isBlocked;
  final bool isAuthorHidden;
  final CommunityPhoto? avatar;
}

/// Loại nơi: `PlaceResponse.type`, `StopCount.type`. Giá trị lạ về [other].
enum StopType { dining, lodging, beach, attraction, shopping, spiritual, nature, entertainment, other }

class StopCount {
  const StopCount({required this.type, required this.count});

  final StopType type;
  final int count;
}

/// `SharedTripSummaryResponse`.
class SharedTripSummary {
  const SharedTripSummary({
    required this.id,
    required this.author,
    required this.destinationNames,
    this.destinationIds = const [],
    required this.dayCount,
    required this.activityCount,
    this.isMine = false,
    this.caption,
    this.travelerCount,
    this.startDate,
    this.endDate,
    this.totalCostVnd,
    this.isCostIncomplete = false,
    this.stopCounts = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.copiedTripId,
    required this.publishedAt,
    this.photos = const [],
    this.useCount,
    this.viewCount,
    this.sourceLanguage,
  });

  final String id;
  final AuthorRef author;
  final List<String> destinationNames;

  /// Cùng thứ tự với [destinationNames]; máy chủ không trả ảnh của chuyến nên cần mã nơi để lấy ảnh điểm đến.
  final List<String> destinationIds;
  final int dayCount;
  final int activityCount;
  final bool isMine;
  final String? caption;
  final int? travelerCount;

  /// `YYYY-MM-DD`; `null` khi người đăng không cho xem ngày đi.
  final String? startDate;
  final String? endDate;

  /// `costEstimate.totalVnd`; `null` khi người đăng không cho xem chi phí.
  final int? totalCostVnd;

  /// `costEstimate.isIncomplete`: còn khoản chưa có giá.
  final bool isCostIncomplete;
  final List<StopCount> stopCounts;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final bool isSaved;

  /// Khác `null` là mình đã chép chuyến này.
  final String? copiedTripId;
  final DateTime publishedAt;

  /// Chưa có trên staging: ảnh, lượt dùng, lượt xem, tiếng gốc của lời kể.
  final List<CommunityPhoto> photos;
  final int? useCount;
  final int? viewCount;
  final String? sourceLanguage;

  /// Staging chưa có tên chuyến: ghép từ điểm đến.
  String get title => destinationNames.join(', ');
}

class SharedActivity {
  const SharedActivity({
    required this.placeId,
    required this.name,
    required this.type,
    required this.startTime,
    this.endTime,
    this.photo,
    this.position,
    this.address,
    this.rating,
    this.ratingCount,
  });

  final String placeId;
  final String name;
  final StopType type;

  /// `HH:mm`, giờ tại điểm đến.
  final String startTime;
  final String? endTime;
  final CommunityPhoto? photo;

  /// `null` là không định vị được.
  final MapLatLng? position;
  final String? address;
  final double? rating;
  final int? ratingCount;
}

class SharedDay {
  const SharedDay({required this.dayIndex, this.date, this.destinationId, this.activities = const [], this.lodgingName});

  final int dayIndex;
  final String? date;
  final String? destinationId;
  final List<SharedActivity> activities;

  /// Chưa có trên staging.
  final String? lodgingName;
}

/// `SharedTripResponse`: phần tóm tắt cộng các ngày; [days] `null` khi chuyến không còn lịch trình.
class SharedTripDetail {
  const SharedTripDetail({required this.summary, this.days});

  final SharedTripSummary summary;
  final List<SharedDay>? days;
}

/// Nơi của bài check-in (`CheckIn.place`).
class PostPlace {
  const PostPlace({
    required this.placeId,
    required this.name,
    this.type = StopType.other,
    this.address,
    this.destinationName,
    this.rating,
    this.ratingCount,
    this.distanceKm,
  });

  final String placeId;
  final String name;
  final StopType type;
  final String? address;
  final String? destinationName;

  /// Điểm sao và khoảng cách chưa có trong contract.
  final double? rating;
  final int? ratingCount;
  final double? distanceKm;
}

/// Điểm bốn mặt; mặt không chấm là `null`.
class FourRatings {
  const FourRatings({this.food, this.price, this.space, this.service});

  final int? food;
  final int? price;
  final int? space;
  final int? service;
}

/// Ai xem được bài check-in (`CheckInVisibility`).
enum PostVisibility { public, followers, private }

/// Một mục bảng tin (`FeedItem`): chuyến chia sẻ, hoặc bài check-in.
sealed class FeedPost {
  const FeedPost();

  String get id;
  AuthorRef get author;
  bool get isMine;
  String? get caption;
  List<CommunityPhoto> get photos;
  int get likeCount;
  int get commentCount;
  bool get isLiked;
  bool get isSaved;
  DateTime get publishedAt;

  /// Tiếng gốc của lời kể khi là tiếng nước ngoài (vd "tiếng Anh"); `null` thì không có nút dịch.
  String? get sourceLanguage;
}

final class SharedTripPost extends FeedPost {
  const SharedTripPost(this.trip);

  final SharedTripSummary trip;

  @override
  String get id => trip.id;
  @override
  AuthorRef get author => trip.author;
  @override
  bool get isMine => trip.isMine;
  @override
  String? get caption => trip.caption;
  @override
  List<CommunityPhoto> get photos => trip.photos;
  @override
  int get likeCount => trip.likeCount;
  @override
  int get commentCount => trip.commentCount;
  @override
  bool get isLiked => trip.isLiked;
  @override
  bool get isSaved => trip.isSaved;
  @override
  DateTime get publishedAt => trip.publishedAt;
  @override
  String? get sourceLanguage => trip.sourceLanguage;
}

final class CheckinPost extends FeedPost {
  const CheckinPost({
    required this.id,
    required this.author,
    required this.place,
    required this.publishedAt,
    this.isMine = false,
    this.caption,
    this.photos = const [],
    this.ratings,
    this.costVnd,
    this.visibility,
    this.visitedOn,
    this.version = 0,
    this.tripId,
    this.isVerified = false,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.sourceLanguage,
  });

  @override
  final String id;
  @override
  final AuthorRef author;
  final PostPlace place;
  @override
  final DateTime publishedAt;
  @override
  final bool isMine;
  @override
  final String? caption;
  @override
  final List<CommunityPhoto> photos;
  final FourRatings? ratings;

  /// `null` khi người đăng không ghi chi phí.
  final int? costVnd;
  final PostVisibility? visibility;

  /// Chỉ có ngày, theo giờ Việt Nam.
  final DateTime? visitedOn;

  /// Gửi kèm khi sửa bài.
  final int version;

  /// Chuyến đang gắn; máy chủ chỉ trả cho người đăng.
  final String? tripId;
  final bool isVerified;
  @override
  final int likeCount;
  @override
  final int commentCount;
  @override
  final bool isLiked;
  @override
  final bool isSaved;
  @override
  final String? sourceLanguage;
}

/// `CommentResponse`; [replies] chỉ có ở bình luận gốc, một tầng.
class PostComment {
  const PostComment({
    required this.id,
    required this.postId,
    required this.author,
    required this.content,
    required this.createdAt,
    this.parentCommentId,
    this.likeCount = 0,
    this.isLiked = false,
    this.canDelete = false,
    this.replies = const [],
  });

  final String id;
  final String postId;
  final String? parentCommentId;
  final AuthorRef author;
  final String content;
  final DateTime createdAt;
  final int likeCount;
  final bool isLiked;

  /// Của mình, hoặc trên bài của mình.
  final bool canDelete;
  final List<PostComment> replies;
}

/// Thứ tự tab ở RD-60; `nearby` chưa có trên staging.
enum FeedTab { nearby, forYou, following }

enum ReportTarget { account, post, comment }

/// `ReportRequest.reason`.
enum ReportReason {
  impersonation('impersonation'),
  offensive('offensive'),
  spam('spam'),
  wrongPlaceInfo('wrong_place_info');

  const ReportReason(this.wire);
  final String wire;
}

/// Chuyến của mình để thêm nơi vào (RD-09g) hoặc mời người khác (RD-08h).
enum TripPickState { available, alreadyHasPlace, joined, invited }

class TripPick {
  const TripPick({required this.tripId, required this.title, this.startDate, this.endDate, this.state = TripPickState.available, this.cover});

  final String tripId;
  final String title;
  final String? startDate;
  final String? endDate;
  final TripPickState state;
  final CommunityPhoto? cover;
}

/// Nơi nhận khi gửi bài (RD-09f): bạn bè hoặc nhóm của chuyến ([memberCount] khác `null`).
class SendTarget {
  const SendTarget({required this.id, required this.name, this.memberCount, this.photo});

  final String id;
  final String name;
  final int? memberCount;
  final CommunityPhoto? photo;
}

/// Chuyến có cả hai người (RD-08b), gần đây trước.
class TogetherTrip {
  const TogetherTrip({required this.tripId, required this.title, required this.isFinished, this.cover});

  final String tripId;
  final String title;
  final bool isFinished;
  final CommunityPhoto? cover;
}

class CommunityPage<T> {
  const CommunityPage({required this.items, required this.total});

  final List<T> items;
  final int total;
}
