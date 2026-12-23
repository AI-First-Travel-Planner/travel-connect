import '../../../core/models/models.dart';
import '../domain/itinerary.dart';

/// Lịch đã lưu trên máy chủ → các ngày cho `DayPlanView` (TASK-051 FR-T051-2).
/// Thứ tự giữ đúng mảng máy chủ trả; ngày trống vẫn là một ngày (AC-LT-24.3).
List<PlanDay> itineraryPlanDays(Itinerary itinerary) {
  var nextId = 0;
  return [
    for (final day in itinerary.days)
      PlanDay(
        date: day.date,
        stops: [
          for (final activity in day.activities)
            Stop(
              // Số cục bộ cho widget; mở RD-57 bằng [Stop.activityId].
              id: ++nextId,
              activityId: activity.id,
              name: activity.place.name,
              time: activity.startTime,
              length: (activity.endTime - activity.startTime).clamp(0, 24 * 60),
              kind: _kind(activity.kind),
              // `Place` không có địa chỉ (TASK-028 §11 Q1).
              address: '',
              pinned: activity.isPinned,
              // Giá chưa biết giữ `null`, không thành 0 (BR-01).
              entryFee: activity.place.price.status == DataStatus.known ? activity.place.price.amountVnd : null,
            ),
        ],
      ),
  ];
}

/// Loại lạ hiện như nơi tham quan, như mapper phương án (TASK-051 §6 luật 5).
StopKind _kind(ActivityKind kind) => switch (kind) {
  ActivityKind.dining => StopKind.eat,
  ActivityKind.lodging => StopKind.bed,
  ActivityKind.attraction || ActivityKind.tour || ActivityKind.unknown => StopKind.spot,
};
