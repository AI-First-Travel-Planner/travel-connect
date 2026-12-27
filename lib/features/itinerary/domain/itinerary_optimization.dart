import '../../../core/result/result.dart';
import 'itinerary.dart';
import 'itinerary_save.dart';

// Xem trước lịch sắp lại cho bớt thời gian đi đường (`itinerary-api.md` v0.13 §2.10, §3.12, TASK-123). Máy chủ chỉ
// xem trước, không lưu; app áp dụng bằng `PUT …/activities` (§2.8) với các ngày người dùng giữ bật.

/// `ItineraryOptimization.outcome`. Giá trị lạ là body lạ: mapper báo lỗi, không đoán.
enum OptimizationOutcome { improved, noImprovement, insufficientData, noDaysLeft }

/// `days[].status`.
enum OptimizedDayStatus { changed, unchanged, skipped }

/// `days[].skipReason`.
enum OptimizationSkipReason { notUpcoming, intercityTravelDay, routeDataMissing }

/// `{ before, after }` số phút đi đường.
class TravelMinutes {
  const TravelMinutes({required this.before, required this.after});

  final int before;
  final int after;
}

/// Một hoạt động của ngày `changed`, theo thứ tự mới. Giờ là số phút sau nửa đêm.
class OptimizedActivity {
  const OptimizedActivity({
    required this.activityId,
    required this.startTime,
    required this.endTime,
    required this.previousStartTime,
    required this.isHeld,
  });

  final String activityId;
  final int startTime;
  final int endTime;

  /// Giờ bắt đầu trong lịch hiện tại; khác [startTime] thì màn ghi "Trước ở {giờ}".
  final int previousStartTime;

  /// Nơi cố định hoặc đã sửa tay nên giữ chỗ. Màn không hiện riêng.
  final bool isHeld;
}

class OptimizedDay {
  const OptimizedDay({
    required this.date,
    required this.dayIndex,
    required this.status,
    required this.skipReason,
    required this.travelMinutes,
    required this.activities,
  });

  final DateTime date;
  final int dayIndex;
  final OptimizedDayStatus status;

  /// Chỉ khi [status] là `skipped`.
  final OptimizationSkipReason? skipReason;

  /// `null` khi `skipped`.
  final TravelMinutes? travelMinutes;

  /// Chỉ khi `changed`: mọi hoạt động của ngày theo thứ tự mới.
  final List<OptimizedActivity> activities;
}

/// Số của khối so sánh "Thời gian trên đường".
class TravelComparison {
  const TravelComparison({required this.current, required this.after});

  final int current;
  final int after;

  int get saved => current - after;

  /// Không áp dụng kết quả không tốt hơn (R-05.7).
  bool get canApply => after < current;
}

class ItineraryOptimization {
  const ItineraryOptimization({required this.baseVersion, required this.outcome, required this.days});

  /// `version` dùng để tính; cũng là `version` của `PUT` áp dụng.
  final int baseVersion;
  final OptimizationOutcome outcome;
  final List<OptimizedDay> days;

  List<OptimizedDay> get changedDays => [
    for (final d in days)
      if (d.status == OptimizedDayStatus.changed) d,
  ];

  /// Tự cộng từ các ngày để số khớp với các ngày đang bật (FR-T123-2, FR-T123-4). [off] là `dayIndex` người dùng
  /// đã tắt. Hiện tại: `before` của mọi ngày `changed`, `unchanged`. Sau khi đổi: ngày `changed` đang bật lấy
  /// `after`, ngày khác lấy `before`.
  TravelComparison compare(Set<int> off) {
    var current = 0;
    var after = 0;
    for (final d in days) {
      final travel = d.travelMinutes;
      if (travel == null || d.status == OptimizedDayStatus.skipped) continue;
      current += travel.before;
      after += d.status == OptimizedDayStatus.changed && !off.contains(d.dayIndex) ? travel.after : travel.before;
    }
    return TravelComparison(current: current, after: after);
  }

  /// Ngày đầu tiên sẽ được áp dụng; `null` khi mọi ngày `changed` đều tắt.
  DateTime? firstAppliedDate(Set<int> off) =>
      changedDays.where((d) => !off.contains(d.dayIndex)).firstOrNull?.date;

  /// Thân `PUT` áp dụng (FR-T123-5 bước 2, 3): dựng từ cả lịch [current], `version = baseVersion`, giờ mới chỉ ở
  /// ngày `changed` đang bật, không có `isManuallyEdited`.
  ItinerarySaveDraft applyTo(Itinerary current, Set<int> off) {
    var draft = ItinerarySaveDraft(version: baseVersion, days: ItinerarySaveDraft.from(current).days);
    for (final day in changedDays.where((d) => !off.contains(d.dayIndex))) {
      for (final a in day.activities) {
        draft = draft.retime(a.activityId, a.startTime, a.endTime);
      }
    }
    return draft;
  }
}

const _vietnamZones = {'Asia/Ho_Chi_Minh', 'Asia/Saigon'};

/// "Hôm nay" của lịch (TASK-123 §6 luật 2): giờ Việt Nam là UTC cộng 7 tiếng; [timezone] khác hoặc vắng thì là ngày
/// trên máy (chưa có gói múi giờ, rule 02). Lối vào và bước kiểm ngày lúc áp dụng cùng dùng hàm này.
DateTime itineraryToday(String? timezone, DateTime now) {
  final local = _vietnamZones.contains(timezone) ? now.toUtc().add(const Duration(hours: 7)) : now.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Ngày theo [timezone] đã đổi giữa lúc gửi xem trước ([previewedAt]) và [now] (AC-08).
bool dayChanged(String? timezone, DateTime previewedAt, DateTime now) =>
    !isSameDate(itineraryToday(timezone, previewedAt), itineraryToday(timezone, now));

/// Còn ít nhất một ngày sau hôm nay (FR-T123-3).
bool hasUpcomingDay(Itinerary itinerary, DateTime now) {
  final today = itineraryToday(itinerary.timezone, now);
  return itinerary.days.any((d) => d.date.isAfter(today));
}

/// Xem trước tối ưu (`POST …/itinerary/optimizations`, §2.10).
abstract interface class ItineraryOptimizeRepository {
  Future<Result<ItineraryOptimization>> preview(String tripId, int version);
}
