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
        destinationId: day.destinationId,
        stops: [for (final activity in day.activities) _stop(day, activity, ++nextId)],
        dining: day.diningOptions,
        // Ngày cuối không ngủ lại (TASK-096 FR-T096-3).
        lodging: identical(day, itinerary.days.last) ? null : itinerary.lodgingOptions[day.destinationId] ?? const [],
      ),
  ];
}

Stop _stop(ItineraryDay day, ItineraryActivity activity, int id) {
  final leg = legTo(day, activity.id);
  return Stop(
    // Số cục bộ cho widget; mở RD-57 bằng [Stop.activityId].
    id: id,
    activityId: activity.id,
    name: activity.place.name,
    time: activity.startTime,
    length: (activity.endTime - activity.startTime).clamp(0, 24 * 60),
    kind: _kind(activity.kind),
    // Rỗng thì thẻ ghi tên thành phố.
    address: activity.place.address ?? '',
    position: activity.place.position,
    pinned: activity.isPinned,
    // Giá chưa biết giữ `null`, không thành 0 (BR-01).
    entryFee: activity.place.price.status == DataStatus.known ? activity.place.price.amountVnd : null,
    legMeters: leg?.distanceMeters,
    legMode: stopTravel(leg?.transportMode),
  );
}

/// Loại lạ hiện như nơi tham quan, như mapper phương án (TASK-051 §6 luật 5).
StopKind _kind(ActivityKind kind) => switch (kind) {
  ActivityKind.dining => StopKind.eat,
  ActivityKind.lodging => StopKind.bed,
  ActivityKind.attraction || ActivityKind.tour || ActivityKind.unknown => StopKind.spot,
};

/// Chặng nội thành tới [activityId] (TASK-052 FR-T052-4). Chặng liên tỉnh không gắn vào hoạt động (§6 luật 3).
ItineraryLeg? legTo(ItineraryDay day, String activityId) =>
    day.legs.where((l) => l.scope == LegScope.intracity && l.toActivityId == activityId).firstOrNull;

/// `null` là chưa chọn, hoặc phương tiện lạ.
StopTravel? stopTravel(TransportMode? mode) => switch (mode) {
  TransportMode.walking => StopTravel.walking,
  TransportMode.motorbike => StopTravel.motorbike,
  TransportMode.taxiRideHailing => StopTravel.taxi,
  TransportMode.privateCar => StopTravel.car,
  TransportMode.coach => StopTravel.coach,
  TransportMode.train => StopTravel.train,
  TransportMode.ferry => StopTravel.ferry,
  TransportMode.plane => StopTravel.plane,
  TransportMode.unknown || null => null,
};
