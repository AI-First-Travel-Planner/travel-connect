import '../../../l10n/strings.dart';
import '../domain/community_models.dart';
import 'dto/community_dto.dart';

// Đổi DTO của community-api sang model của app. Hàm thuần, không gọi mạng; TASK-109→113 dùng chung.

/// Tên trống hoặc chỉ có khoảng trắng thì hiện "Người dùng" (contract §3.1).
AuthorRef toAuthor(ProfileSummaryDto dto) {
  final name = dto.displayName?.trim();
  return AuthorRef(
    accountId: dto.accountId,
    displayName: name == null || name.isEmpty ? L10n.meUnnamed : name,
    username: dto.username,
    isFollowing: dto.isFollowing,
    avatar: toPhoto(dto.avatar),
  );
}

/// Ảnh theo cỡ chỗ hiện: nhỏ (≤ 56dp) dùng `thumbUrl`, [large] dùng `url`; thiếu một URL thì lấy URL còn lại (TASK-170).
CommunityPhoto? toPhoto(MediaRefDto? dto, {bool large = false}) {
  final url = large ? dto?.url ?? dto?.thumbUrl : dto?.thumbUrl ?? dto?.url;
  return url == null ? null : CommunityPhoto.network(url, mediaId: dto?.mediaId);
}

/// Contract chỉ có ba loại; loại khác tính vào `other`.
StopType toStopType(String type) => switch (type) {
      'dining' => StopType.dining,
      'lodging' => StopType.lodging,
      'attraction' => StopType.attraction,
      _ => StopType.other,
    };

/// Thiếu `publishedAt` thì lấy `updatedAt`. Thiếu `costEstimate` thì tổng để `null`, không ghi 0 (rule 04).
SharedTripSummary toSummary(SharedTripSummaryDto dto) => SharedTripSummary(
      id: dto.id,
      author: toAuthor(dto.author),
      destinationNames: [for (final d in dto.destinations) d.name],
      destinationIds: [for (final d in dto.destinations) d.id],
      dayCount: dto.dayCount,
      activityCount: dto.activityCount,
      isMine: dto.isMine,
      caption: dto.caption,
      travelerCount: dto.travelerCount,
      startDate: dto.startDate,
      endDate: dto.endDate,
      totalCostVnd: dto.costEstimate?.totalVnd,
      isCostIncomplete: dto.costEstimate?.isIncomplete ?? false,
      stopCounts: _stopCounts(dto.stopCountsByType),
      likeCount: dto.likeCount,
      commentCount: dto.commentCount,
      isLiked: dto.isLiked,
      isSaved: dto.isSaved,
      copiedTripId: dto.copiedTripId,
      publishedAt: dto.publishedAt ?? dto.updatedAt,
    );

FeedPost toFeedPost(SharedTripSummaryDto dto) => SharedTripPost(toSummary(dto));

FeedPost toFeedItem(FeedItemDto dto) => switch (dto) {
      SharedTripItemDto(:final trip) => toFeedPost(trip),
      CheckInItemDto(:final checkIn) => toCheckin(checkIn),
    };

/// Điểm sao và khoảng cách của nơi chưa có trong contract §3.14 nên để `null`.
CheckinPost toCheckin(CheckInDto dto) => CheckinPost(
      id: dto.id,
      author: toAuthor(dto.author),
      place: PostPlace(
        placeId: dto.place.placeId,
        name: dto.place.name,
        type: toStopType(dto.place.type),
        address: dto.place.address,
        destinationName: dto.place.destinationName,
      ),
      publishedAt: dto.createdAt,
      isMine: dto.isMine,
      caption: dto.story,
      photos: [for (final photo in dto.photos) ?toPhoto(photo, large: true)],
      ratings: switch (dto.ratings) {
        null => null,
        final r => FourRatings(food: r.food, price: r.price, space: r.space, service: r.service),
      },
      costVnd: dto.costVnd,
      visibility: toPostVisibility(dto.visibility),
      visitedOn: dto.visitedOn,
      version: dto.version,
      tripId: dto.tripId,
      isVerified: dto.isVerified,
      likeCount: dto.likeCount,
      commentCount: dto.commentCount,
      isLiked: dto.isLiked,
      isSaved: dto.isSaved,
    );

/// Giá trị lạ thì chọn mức kín nhất (TASK-188 §6.2).
PostVisibility toPostVisibility(String value) => switch (value) {
      'public' => PostVisibility.public,
      'followers' => PostVisibility.followers,
      _ => PostVisibility.private,
    };

/// Gộp các loại cùng về một [StopType], cộng dồn số, giữ thứ tự gặp lần đầu.
List<StopCount> _stopCounts(List<StopCountDto> rows) {
  final counts = <StopType, int>{};
  for (final row in rows) {
    final type = toStopType(row.type);
    counts[type] = (counts[type] ?? 0) + row.count;
  }
  return [for (final MapEntry(key: type, value: count) in counts.entries) StopCount(type: type, count: count)];
}
