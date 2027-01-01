import '../../../core/location/location_service.dart';
import '../../../core/models/models.dart' show DestinationPhoto;
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart' show PostVisibility;

enum CheckinPlaceType { attraction, dining, lodging, other }

/// Nơi có trong dữ liệu địa điểm, chọn được cho bài check-in.
class CheckinPlace {
  const CheckinPlace({
    required this.id,
    required this.name,
    required this.type,
    required this.destinationName,
    this.address,
    this.distanceMeters,
    this.isDistanceKnown = true,
    this.photo,
    this.destinationId,
    this.plannedTripId,
    this.suggestedTripId,
  });

  final String id;
  final String name;
  final CheckinPlaceType type;
  final String destinationName;
  final String? address;

  /// Máy chủ tính; `null` khi không gửi vị trí hoặc nơi thiếu toạ độ.
  final int? distanceMeters;

  /// `false`: chưa hỏi được máy chủ theo toạ độ đang có, khác với nơi thiếu toạ độ.
  final bool isDistanceKnown;

  /// Ảnh nhỏ của nơi; `null` thì hiện icon loại nơi.
  final DestinationPhoto? photo;
  final String? destinationId;

  /// Chuyến có nơi này trong lịch trình hôm nay.
  final String? plannedTripId;

  /// Chuyến máy chủ gợi ý theo chỗ đang đứng; nơi này có thể không thuộc chuyến đó.
  final String? suggestedTripId;

  /// Toạ độ vừa đổi: khoảng cách đã đo không còn đúng.
  CheckinPlace withoutDistance() => CheckinPlace(
    id: id,
    name: name,
    type: type,
    destinationName: destinationName,
    address: address,
    isDistanceKnown: false,
    photo: photo,
    destinationId: destinationId,
    plannedTripId: plannedTripId,
    suggestedTripId: suggestedTripId,
  );
}

/// [today]: nơi trong lịch trình hôm nay. [nearby]: nơi trong 2 km quanh vị trí đã gửi.
class CheckinSuggestions {
  const CheckinSuggestions({required this.today, required this.nearby});

  final List<CheckinPlace> today;
  final List<CheckinPlace> nearby;

  CheckinSuggestions withoutDistances() => CheckinSuggestions(
    today: [for (final place in today) place.withoutDistance()],
    nearby: [for (final place in nearby) place.withoutDistance()],
  );
}

/// Mặt được chấm 1 đến 5 (AC-KP-62.4). [food] chỉ có ở nơi bán đồ ăn.
enum CheckinAspect { food, price, space, service }

/// Nội dung bài gửi đi. Hai bài cùng nội dung thì bằng nhau, để gửi lại giữ đúng `Idempotency-Key` (TASK-192 §6.1).
class CheckinDraft {
  const CheckinDraft({
    required this.placeId,
    required this.mediaIds,
    this.story,
    this.ratings = const {},
    this.costVnd,
    required this.visibility,
    required this.visitedOn,
    this.location,
    this.tripId,
  });

  final String placeId;

  /// Theo thứ tự dải ảnh.
  final List<String> mediaIds;

  /// Chữ kèm `**đậm**`, `*nghiêng*`, `- `.
  final String? story;
  final Map<CheckinAspect, int> ratings;
  final int? costVnd;
  final PostVisibility visibility;

  /// Chỉ dùng phần ngày.
  final DateTime visitedOn;

  /// Chỗ đang đứng, để máy chủ xác thực.
  final GeoPoint? location;

  /// Chuyến gắn bài vào; `null` là không gắn.
  final String? tripId;

  /// Toạ độ so theo 4 chữ số gửi đi: đứng yên mà GPS lệch vài mét thì vẫn là một bài.
  Object get _content => (
    placeId,
    mediaIds.join(','),
    story,
    [for (final aspect in CheckinAspect.values) ratings[aspect]].join(','),
    costVnd,
    visibility,
    visitedOn,
    location?.lat.toStringAsFixed(4),
    location?.lng.toStringAsFixed(4),
    tripId,
  );

  @override
  bool operator ==(Object other) => other is CheckinDraft && other._content == _content;

  @override
  int get hashCode => _content.hashCode;
}

/// Phần đổi của một bài đã đăng (TASK-193 §5). Field `null` là không đổi, không gửi.
class CheckinEdit {
  const CheckinEdit({required this.version, this.story, this.ratings, this.cost, this.visibility, this.mediaIds});

  /// Bản app đang giữ.
  final int version;

  /// Chuỗi trống là xoá lời kể.
  final String? story;

  /// Thay cả bốn mặt; map trống là bỏ hết điểm.
  final Map<CheckinAspect, int>? ratings;

  /// `(vnd: null)` là bỏ chi phí.
  final ({int? vnd})? cost;
  final PostVisibility? visibility;

  /// Thay cả danh sách, gồm ảnh cũ giữ lại.
  final List<String>? mediaIds;
}

abstract interface class CheckinRepository {
  Future<Result<CheckinSuggestions>> suggestPlaces({GeoPoint? near});

  /// Tìm theo tên, không phân biệt hoa thường và dấu. [query] từ 2 ký tự.
  Future<Result<List<CheckinPlace>>> searchPlaces(String query, {GeoPoint? near});

  /// Đăng bài, trả mã bài.
  Future<Result<String>> createPost(CheckinDraft draft, {required String idempotencyKey});

  Future<Result<void>> updatePost(String postId, CheckinEdit edit);

  /// Bài đã mất từ trước cũng là xoá xong.
  Future<Result<void>> deletePost(String postId);

  /// Gắn bài vào chuyến, hoặc chuyển sang chuyến này nếu đang gắn chuyến khác.
  Future<Result<void>> attachTrip(String postId, String tripId);

  /// Gỡ bài khỏi chuyến, cùng ảnh ở Kỷ niệm và khoản chi do bài tạo.
  Future<Result<void>> detachTrip(String postId);
}

/// "180 m" khi dưới 1 km, còn lại "1,3 km" làm tròn nửa lên (TASK-191 §6.6).
String formatCheckinDistance(int meters) {
  if (meters < 1000) return '$meters m';
  final tenths = (meters + 50) ~/ 100;
  return '${tenths ~/ 10},${tenths % 10} km';
}
