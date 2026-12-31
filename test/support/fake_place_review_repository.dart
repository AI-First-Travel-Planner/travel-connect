import 'dart:async';

import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/place/domain/place_review.dart';

const reviewAuthor = AuthorRef(accountId: 'me', displayName: 'Hoài An');

PlaceReview placeReview({int stars = 4, String? content = 'Cảnh đẹp', DateTime? createdAt}) => PlaceReview(
  author: reviewAuthor,
  stars: stars,
  content: content,
  createdAt: createdAt ?? DateTime.utc(2027, 1, 4, 3),
);

PlaceReviewEntry reviewEntry(
  String id, {
  String? accountId,
  String name = 'Thu Hà',
  int stars = 4,
  String? content = 'Đáng đi',
  bool isMine = false,
  DateTime? createdAt,
}) => PlaceReviewEntry(
  id: id,
  isMine: isMine,
  review: PlaceReview(
    author: AuthorRef(accountId: accountId ?? 'a-$id', displayName: name),
    stars: stars,
    content: content,
    createdAt: createdAt ?? DateTime.utc(2026, 12, 20, 3),
  ),
);

/// [count] đánh giá `r0`, `r1`… của `u0` "Người 0", `u1` "Người 1"…
List<PlaceReviewEntry> reviewEntries(int count, {String? content = 'Đáng đi'}) => [
  for (var i = 0; i < count; i++) reviewEntry('r$i', accountId: 'u$i', name: 'Người $i', content: content),
];

/// Đánh giá địa điểm giả cho test: máy chủ trong bộ nhớ của một nơi, ghi lại từng lời gọi.
class FakePlaceReviewRepository implements PlaceReviewRepository {
  FakePlaceReviewRepository({int count = 0, double? averageStars, PlaceReview? mine})
    : summary = PlaceReviewSummary(count: count, averageStars: averageStars, myReview: mine);

  /// Điểm chung máy chủ trả; test đổi trước khi gửi để giả điểm tính lại.
  PlaceReviewSummary summary;

  /// Có thì trả lời thay [summary]; tham số là số thứ tự lời gọi, tính từ 1.
  Future<Result<PlaceReviewSummary>> Function(int call)? onSummary;

  /// Danh sách đánh giá của mọi người, mới trước; mặc định rỗng.
  List<PlaceReviewEntry> entries = const [];

  /// Có thì trả lời thay [entries]; nhận `offset` và số thứ tự lời gọi, tính từ 1.
  Future<Result<CommunityPage<PlaceReviewEntry>>> Function(int offset, int call)? onReviews;

  /// `offset` của từng lời gọi danh sách.
  final reviewOffsets = <int>[];

  CommunityPage<PlaceReviewEntry> page(int offset, {int limit = 20}) =>
      CommunityPage(items: entries.skip(offset).take(limit).toList(), total: entries.length);

  /// Mỗi lời gọi, vd `summary:p1`, `put:p1:4:Cảnh đẹp`, `put:p1:5:`, `delete:p1`.
  final calls = <String>[];

  /// Lỗi trả cho lời gọi kế tiếp cùng loại, dùng một lần.
  Failure? submitFailure;
  Failure? removeFailure;

  /// `false` là máy chủ không còn đánh giá để xoá.
  bool removeFound = true;

  /// Khác `null` thì gửi, xoá chờ tới khi hoàn tất.
  Completer<void>? gate;

  /// `createdAt` của đánh giá máy chủ tạo.
  DateTime createdAt = DateTime.utc(2027, 1, 4, 3);

  int get summaryCalls => calls.where((c) => c.startsWith('summary:')).length;
  List<String> get puts => calls.where((c) => c.startsWith('put:')).toList();

  @override
  Future<Result<PlaceReviewSummary>> fetchSummary(String placeId) async {
    calls.add('summary:$placeId');
    if (onSummary case final answer?) return answer(summaryCalls);
    return Ok(summary);
  }

  @override
  Future<Result<CommunityPage<PlaceReviewEntry>>> fetchReviews(
    String placeId, {
    required int limit,
    required int offset,
  }) async {
    reviewOffsets.add(offset);
    if (onReviews case final answer?) return answer(offset, reviewOffsets.length);
    return Ok(page(offset, limit: limit));
  }

  @override
  Future<Result<PlaceReview>> submit(String placeId, {required int stars, String? content}) async {
    calls.add('put:$placeId:$stars:${content ?? ''}');
    await gate?.future;
    if (submitFailure case final failure?) {
      submitFailure = null;
      return Err(failure);
    }
    final review = placeReview(stars: stars, content: content, createdAt: createdAt);
    summary = PlaceReviewSummary(count: summary.count, averageStars: summary.averageStars, myReview: review);
    return Ok(review);
  }

  @override
  Future<Result<bool>> remove(String placeId) async {
    calls.add('delete:$placeId');
    await gate?.future;
    if (removeFailure case final failure?) {
      removeFailure = null;
      return Err(failure);
    }
    summary = PlaceReviewSummary(count: summary.count, averageStars: summary.averageStars);
    return Ok(removeFound);
  }
}
