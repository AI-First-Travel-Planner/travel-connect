import '../../../core/result/result.dart';

/// Mức xem của một chuyến (`community-api.md` v0.1.3 §3.3, R-08.1).
enum ShareLevel { private, link, public }

/// Trạng thái chia sẻ của một chuyến, như máy chủ trả. Không giữ `linkToken`: đó là khoá xem chuyến,
/// app chỉ cần `linkUrl` để chép, gửi (TASK-049 §5).
class TripShare {
  const TripShare({
    required this.tripId,
    this.sharedTripId,
    required this.level,
    this.levelKnown = true,
    this.linkUrl,
    required this.showDates,
    required this.showCost,
    this.caption,
    this.publishedAt,
    this.updatedAt,
  });

  final String tripId;
  final String? sharedTripId;
  final ShareLevel level;

  /// `false` khi máy chủ trả mức app chưa biết: [level] là `private`, tấm khoá đổi mức và báo lỗi chung.
  final bool levelKnown;
  final String? linkUrl;
  final bool showDates;
  final bool showCost;
  final String? caption;
  final String? publishedAt;
  final String? updatedAt;
}

/// Lời kể của bài trên Khám phá khi ghi: giữ (không gửi khoá), xoá (gửi `null`) hoặc đặt chữ mới.
sealed class CaptionEdit {
  const CaptionEdit();
}

final class CaptionKeep extends CaptionEdit {
  const CaptionKeep();
}

final class CaptionClear extends CaptionEdit {
  const CaptionClear();
}

final class CaptionSet extends CaptionEdit {
  const CaptionSet(this.text);

  final String text;
}

/// Nguồn trạng thái chia sẻ; chỉ chủ chuyến gọi được (`community-api.md` §2.5).
abstract interface class TripShareRepository {
  Future<Result<TripShare>> fetch(String tripId);

  /// PUT thay cả trạng thái. [caption] mặc định giữ nguyên lời kể của bài.
  Future<Result<TripShare>> update(
    String tripId, {
    required ShareLevel level,
    required bool showDates,
    required bool showCost,
    CaptionEdit caption = const CaptionKeep(),
  });

  /// [idempotencyKey] do người gọi sinh một lần cho một lần bấm; thử lại truyền đúng key đó.
  Future<Result<TripShare>> rotateLink(String tripId, {required String idempotencyKey});
}
