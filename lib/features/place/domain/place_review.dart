import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';

/// Một đánh giá địa điểm (`Review`, community-api §3.10).
class PlaceReview {
  const PlaceReview({required this.author, required this.stars, required this.content, required this.createdAt});

  final AuthorRef author;

  /// 1 đến 5.
  final int stars;

  /// `null` khi chỉ chấm sao.
  final String? content;

  /// Giờ UTC; sửa đánh giá thì máy chủ giữ nguyên.
  final DateTime createdAt;
}

/// Một đánh giá trong danh sách của mọi người.
class PlaceReviewEntry {
  const PlaceReviewEntry({required this.id, required this.isMine, required this.review});

  final String id;
  final bool isMine;
  final PlaceReview review;
}

/// Điểm chung của một nơi do người dùng app chấm (`ReviewSummary`, community-api §3.11).
class PlaceReviewSummary {
  const PlaceReviewSummary({required this.count, required this.averageStars, this.myReview});

  final int count;

  /// `null` khi chưa ai chấm.
  final double? averageStars;

  /// `null` khi mình chưa chấm.
  final PlaceReview? myReview;
}

/// Chấm sao, viết đánh giá địa điểm (community-api v0.2 §2.11).
abstract interface class PlaceReviewRepository {
  /// `GET …/review-summary`.
  Future<Result<PlaceReviewSummary>> fetchSummary(String placeId);

  /// `GET …/reviews`: của mọi người, mới trước, giữ thứ tự máy chủ trả. Mục sai hình dạng bị bỏ.
  Future<Result<CommunityPage<PlaceReviewEntry>>> fetchReviews(
    String placeId, {
    required int limit,
    required int offset,
  });

  /// `PUT …/reviews/me`: chấm lần đầu hoặc thay đánh giá cũ. Lời được cắt khoảng trắng, rỗng thì không gửi.
  Future<Result<PlaceReview>> submit(String placeId, {required int stars, String? content});

  /// `DELETE …/reviews/me`. `true` là vừa xoá, `false` là máy chủ không còn đánh giá này từ trước (§6 luật 4).
  Future<Result<bool>> remove(String placeId);
}
