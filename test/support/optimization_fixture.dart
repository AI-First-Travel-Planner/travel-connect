// TASK-123: lịch v5 và kết quả tối ưu mẫu của `itinerary-api.md` v0.13 §2.10, dùng chung cho các test RD-65.

import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_optimization.dart';

const optimizeTripId = 'trip-1';

ItineraryActivity optimizeActivity(
  String id,
  String name,
  int start,
  int end, {
  required int day,
  bool manual = false,
  bool pinned = false,
}) => ItineraryActivity(
  id: id,
  version: 5,
  position: 1,
  kind: ActivityKind.attraction,
  date: DateTime(2026, 12, day),
  startTime: start,
  endTime: end,
  durationMinutes: end - start,
  place: ActivityPlace(
    id: 'p-$id',
    origin: PlaceOrigin.catalog,
    type: ActivityKind.attraction,
    name: name,
    destinationId: 'd-1',
    openingHours: const OpeningHours(status: DataStatus.unknown),
    price: const PlacePrice(status: DataStatus.unknown),
  ),
  isPinned: pinned,
  isManuallyEdited: manual,
  warnings: const [],
);

/// Lịch v5, giờ Việt Nam, 3 ngày 1 → 3/12/2026.
/// - Ngày 1: `a1001` "Phố cổ" 08:00–10:00, đã sửa tay.
/// - Ngày 2: `a2001` "Chùa Cầu" 08:30–10:00 (đã sửa tay, nên giữ chỗ), `a2002` "Bảo tàng Hội An" 10:20–11:50,
///   `a2003` "Chợ Hội An" 13:40–14:40.
/// - Ngày 3: `a3001` "Rừng dừa" 09:00–10:00.
Itinerary optimizeItinerary({int version = 5, String? timezone = 'Asia/Ho_Chi_Minh', bool mismatched = false}) =>
    Itinerary(
      tripId: optimizeTripId,
      version: version,
      timezone: timezone,
      isMismatched: mismatched,
      days: [
        ItineraryDay(
          date: DateTime(2026, 12, 1),
          dayIndex: 1,
          destinationId: 'd-1',
          activities: [optimizeActivity('a1001', 'Phố cổ', 480, 600, day: 1, manual: true)],
          legs: const [],
        ),
        ItineraryDay(
          date: DateTime(2026, 12, 2),
          dayIndex: 2,
          destinationId: 'd-1',
          activities: [
            optimizeActivity('a2001', 'Chùa Cầu', 510, 600, day: 2, manual: true),
            optimizeActivity('a2002', 'Bảo tàng Hội An', 620, 710, day: 2),
            optimizeActivity('a2003', 'Chợ Hội An', 820, 880, day: 2),
          ],
          legs: const [],
        ),
        ItineraryDay(
          date: DateTime(2026, 12, 3),
          dayIndex: 3,
          destinationId: 'd-1',
          activities: [optimizeActivity('a3001', 'Rừng dừa', 540, 600, day: 3)],
          legs: const [],
        ),
      ],
    );

OptimizedDay optimizedDay(
  int dayIndex,
  OptimizedDayStatus status, {
  OptimizationSkipReason? skipReason,
  TravelMinutes? travel,
  List<OptimizedActivity> activities = const [],
}) => OptimizedDay(
  date: DateTime(2026, 12, dayIndex),
  dayIndex: dayIndex,
  status: status,
  skipReason: skipReason,
  travelMinutes: travel,
  activities: activities,
);

/// Ngày 2 theo thứ tự mới của mẫu §2.10.
const day2Optimized = [
  OptimizedActivity(activityId: 'a2001', startTime: 510, endTime: 600, previousStartTime: 510, isHeld: true),
  OptimizedActivity(activityId: 'a2003', startTime: 615, endTime: 675, previousStartTime: 820, isHeld: false),
  OptimizedActivity(activityId: 'a2002', startTime: 810, endTime: 900, previousStartTime: 620, isHeld: false),
];

/// Kết quả mẫu §2.10: ngày 1 `skipped not_upcoming`, ngày 2 `changed` 60 còn 35, ngày 3 `unchanged` 35.
ItineraryOptimization sampleOptimization({int baseVersion = 5}) => ItineraryOptimization(
  baseVersion: baseVersion,
  outcome: OptimizationOutcome.improved,
  days: [
    optimizedDay(1, OptimizedDayStatus.skipped, skipReason: OptimizationSkipReason.notUpcoming),
    optimizedDay(
      2,
      OptimizedDayStatus.changed,
      travel: const TravelMinutes(before: 60, after: 35),
      activities: day2Optimized,
    ),
    optimizedDay(3, OptimizedDayStatus.unchanged, travel: const TravelMinutes(before: 35, after: 35)),
  ],
);
