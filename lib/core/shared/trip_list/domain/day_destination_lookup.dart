import '../../../result/result.dart';

/// Điểm đến của một ngày trong lịch trình. Cổng ở `core` để feature khác hỏi được mà không import `itinerary`.
abstract interface class DayDestinationLookup {
  /// `destinationId` của ngày [day] (chỉ tính năm, tháng, ngày); `null` khi lịch không có ngày đó.
  Future<Result<String?>> destinationOn(String tripId, DateTime day);
}
