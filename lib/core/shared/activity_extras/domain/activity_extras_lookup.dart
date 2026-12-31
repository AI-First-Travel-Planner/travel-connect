import '../../../result/result.dart';

/// Một hoạt động của lịch đang có mà người dùng đã gắn ghi chú, ngân sách riêng hoặc nơi dự phòng.
typedef ActivityWithExtras = ({String placeId, String placeName});

/// Cổng ở `core` để RD-62 hỏi lịch đang có mà không import `itinerary` (TASK-029).
abstract interface class ActivityExtrasLookup {
  /// Theo thứ tự trong lịch, một nơi có thể có nhiều lần. Rỗng khi chuyến chưa có lịch.
  Future<Result<List<ActivityWithExtras>>> of(String tripId);
}
