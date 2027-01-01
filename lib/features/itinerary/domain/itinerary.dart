/// Lịch trình đã lưu theo contract `itinerary.md` v0.1-draft §3.2, §3.3, §3.5.
/// Giờ trong ngày lưu bằng số phút sau nửa đêm; thiếu dữ liệu giữ là `null` hoặc [DataStatus.unknown], không đổi thành 0.
library;

import '../../../core/map/map_types.dart';
import '../../../core/shared/stay_choices/domain/stay_choices.dart';
import '../../../core/shared/trip_cost/domain/cost_estimate.dart';

/// `Activity.kind` và `Place.type`. Giá trị lạ từ máy chủ thành [unknown] (README §1.1).
enum ActivityKind { attraction, dining, lodging, tour, unknown }

/// `Place.origin`.
enum PlaceOrigin { catalog, userManual, userPinned, unknown }

/// Cờ `status` đi kèm dữ liệu có thể thiếu (giờ mở cửa, giá).
enum DataStatus { known, unknown }

/// `Leg.transportMode` (§3.5).
enum TransportMode { walking, motorbike, privateCar, coach, train, ferry, plane, taxiRideHailing, unknown }

/// `Leg.scope` (§3.6). Giá trị lạ hoặc vắng coi như [intercity]: không gắn vào hoạt động nào (TASK-052 §5).
enum LegScope { intracity, intercity }

/// `Activity.warnings[].type`.
enum WarningType { timeOverlap, outsideOpeningHours, openingHoursUnknown, unknown }

class Itinerary {
  const Itinerary({
    required this.tripId,
    required this.version,
    required this.days,
    this.lodgingOptions = const {},
    this.costEstimate,
    this.timezone,
    this.isMismatched = false,
    this.unscheduledSuggestions = const [],
  });

  final String tripId;
  final int version;
  final List<ItineraryDay> days;

  /// `Itinerary.timezone` (IANA, §3.9); vắng là `null`. Dùng để tính "hôm nay" (TASK-123 §6 luật 2).
  final String? timezone;

  /// `mismatch.isMismatched` (§3.9); vắng là `false`. Lịch lệch với chuyến thì ẩn "Tối ưu" (TASK-123 FR-T123-3).
  final bool isMismatched;

  /// Chỗ ở gợi ý theo `destinationId`, đã xếp theo thứ hạng.
  final Map<String, List<StayChoice>> lodgingOptions;

  /// `null` khi máy chủ chưa gửi chi phí.
  final CostEstimate? costEstimate;

  /// Nơi máy chủ để riêng vì thiếu thời lượng hoặc khung giờ (§3.5). Rỗng khi không có hoặc thiếu khoá.
  final List<UnscheduledSuggestion> unscheduledSuggestions;

  /// Hoạt động theo `id` cùng ngày chứa nó; `null` khi không còn trong lịch.
  ({ItineraryDay day, ItineraryActivity activity})? find(String activityId) {
    for (final day in days) {
      for (final activity in day.activities) {
        if (activity.id == activityId) return (day: day, activity: activity);
      }
    }
    return null;
  }

  Itinerary copyWith({int? version, List<ItineraryDay>? days, List<UnscheduledSuggestion>? unscheduledSuggestions}) =>
      Itinerary(
        tripId: tripId,
        version: version ?? this.version,
        days: days ?? this.days,
        lodgingOptions: lodgingOptions,
        costEstimate: costEstimate,
        timezone: timezone,
        isMismatched: isMismatched,
        unscheduledSuggestions: unscheduledSuggestions ?? this.unscheduledSuggestions,
      );
}

/// Một nơi chưa xếp được giờ (`UnscheduledSuggestion` §3.5). `reason` không đọc: app không đổi cách hiện theo lý do.
class UnscheduledSuggestion {
  const UnscheduledSuggestion({this.id, required this.place, this.date});

  /// Mã dòng để xoá (§2.12, từ v0.20); `null` thì không xoá được, không lấy `place.id` thay.
  final String? id;

  final ActivityPlace place;

  /// Ngày máy chủ gắn khi nơi có thời lượng nhưng hết chỗ; `null` khi chưa biết thời lượng.
  final DateTime? date;
}

class ItineraryDay {
  const ItineraryDay({
    required this.date,
    required this.dayIndex,
    required this.destinationId,
    required this.activities,
    required this.legs,
    this.diningOptions = const [],
  });

  final DateTime date;
  final int dayIndex;
  final String destinationId;

  /// Đã xếp theo `position` tăng dần.
  final List<ItineraryActivity> activities;
  final List<ItineraryLeg> legs;

  /// Quán ăn gợi ý của ngày, đã xếp theo thứ hạng; không phải hoạt động có giờ.
  final List<StayChoice> diningOptions;

  ItineraryDay copyWith({List<ItineraryActivity>? activities, List<ItineraryLeg>? legs}) => ItineraryDay(
        date: date,
        dayIndex: dayIndex,
        destinationId: destinationId,
        activities: activities ?? this.activities,
        legs: legs ?? this.legs,
        diningOptions: diningOptions,
      );
}

class ItineraryActivity {
  const ItineraryActivity({
    required this.id,
    required this.version,
    required this.position,
    required this.kind,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
    required this.place,
    required this.isPinned,
    required this.warnings,
    this.isManuallyEdited = false,
    this.backup,
    this.note,
    this.budgetVnd,
  });

  final String id;
  final int version;
  final int position;
  final ActivityKind kind;
  final DateTime date;
  final int startTime;
  final int endTime;

  /// `null` là chưa biết thời lượng, không phải 0 phút.
  final int? durationMinutes;
  final ActivityPlace place;
  final bool isPinned;
  final List<ActivityWarning> warnings;

  /// Người dùng đã sửa tay hoạt động này (§3.4); vắng là `false`. Chỉ gửi lại khi Hoàn tác đề xuất (TASK-124) hoặc Hoàn tác sau tối ưu (TASK-123).
  final bool isManuallyEdited;
  final ActivityPlace? backup;
  final String? note;
  final int? budgetVnd;

  /// Thời lượng dùng để tính giờ kết thúc khi đổi giờ bắt đầu.
  int get length => durationMinutes ?? endTime - startTime;

  /// Tiền dự kiến của cả nhóm (§3.8 v0.21): ngân sách riêng, không thì giá nơi nhân [travelers] người. `null` là chưa
  /// biết: thiếu giá, thiếu số người, hoặc giá không tính theo người (lưu trú theo phòng, đêm).
  int? plannedVnd(int? travelers) {
    if (budgetVnd != null) return budgetVnd;
    final amount = place.price.status == DataStatus.known ? place.price.amountVnd : null;
    if (amount == null || amount == 0) return amount;
    final perPerson = place.type == ActivityKind.attraction || place.type == ActivityKind.dining;
    return perPerson && travelers != null ? amount * travelers : null;
  }

  /// Field có thể xoá ([backup], [note], [budgetVnd]) nhận record: vắng là giữ, `(value: null)` là xoá.
  ItineraryActivity copyWith({
    int? version,
    int? position,
    DateTime? date,
    int? startTime,
    int? endTime,
    int? durationMinutes,
    ActivityPlace? place,
    bool? isPinned,
    List<ActivityWarning>? warnings,
    bool? isManuallyEdited,
    ({ActivityPlace? value})? backup,
    ({String? value})? note,
    ({int? value})? budgetVnd,
  }) =>
      ItineraryActivity(
        id: id,
        version: version ?? this.version,
        position: position ?? this.position,
        kind: kind,
        date: date ?? this.date,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        place: place ?? this.place,
        isPinned: isPinned ?? this.isPinned,
        warnings: warnings ?? this.warnings,
        isManuallyEdited: isManuallyEdited ?? this.isManuallyEdited,
        backup: backup == null ? this.backup : backup.value,
        note: note == null ? this.note : note.value,
        budgetVnd: budgetVnd == null ? this.budgetVnd : budgetVnd.value,
      );
}

class ActivityPlace {
  const ActivityPlace({
    required this.id,
    required this.origin,
    required this.type,
    required this.name,
    required this.destinationId,
    required this.openingHours,
    required this.price,
    this.rating,
    this.ratingCount,
    this.providerUrl,
    this.visitMinutes,
    this.address,
    this.position,
    this.coverPhotoUrl,
  });

  final String id;
  final PlaceOrigin origin;
  final ActivityKind type;
  final String name;
  final String destinationId;
  final double? rating;
  final int? ratingCount;
  final OpeningHours openingHours;
  final PlacePrice price;
  final String? providerUrl;

  /// Thời lượng tham quan của nơi; `null` là chưa biết, không đoán (R-05.4).
  final int? visitMinutes;

  /// `Place.address`, `Place.coordinates`; `null` là chưa biết.
  final String? address;
  final MapLatLng? position;

  /// `Place.coverPhoto.url`, URL ký: không lưu xuống máy, không ghi nhật ký (ADR-E11 mục 5). `null` là chưa có ảnh.
  final Uri? coverPhotoUrl;
}

class OpeningHours {
  const OpeningHours({required this.status, this.weekly, this.closedDates = const []});

  final DataStatus status;
  final List<OpeningDay>? weekly;
  final List<DateTime> closedDates;

  /// Khung giờ mở của [date]: `null` là chưa biết, rỗng là đóng cửa cả ngày.
  List<OpeningPeriod>? periodsOn(DateTime date) {
    final week = weekly;
    if (status != DataStatus.known || week == null) return null;
    if (closedDates.any((d) => d.year == date.year && d.month == date.month && d.day == date.day)) return const [];
    final day = week.where((d) => d.dayOfWeek == date.weekday).firstOrNull;
    if (day == null) return null;
    return day.isClosed ? const [] : day.periods;
  }
}

class OpeningDay {
  const OpeningDay({required this.dayOfWeek, required this.isClosed, required this.periods});

  /// ISO: 1 = thứ Hai … 7 = Chủ nhật.
  final int dayOfWeek;
  final bool isClosed;
  final List<OpeningPeriod> periods;
}

class OpeningPeriod {
  const OpeningPeriod({required this.open, required this.close});

  final int open;
  final int close;
}

class PlacePrice {
  const PlacePrice({required this.status, this.amountVnd});

  final int? amountVnd;
  final DataStatus status;
}

class ActivityWarning {
  const ActivityWarning({required this.type, this.relatedActivityId, this.suggestedStartTime});

  final WarningType type;
  final String? relatedActivityId;

  /// Giờ trống gần nhất do máy chủ tìm; `null` là không có giờ hợp lệ.
  final int? suggestedStartTime;
}

class ItineraryLeg {
  const ItineraryLeg({
    required this.id,
    required this.fromActivityId,
    required this.toActivityId,
    this.transportMode,
    this.scope = LegScope.intercity,
    this.durationMinutes,
    this.distanceMeters,
    this.costVnd,
    this.isEstimate = false,
  });

  final String id;
  final String? fromActivityId;
  final String? toActivityId;

  /// `null` là người dùng chưa chọn phương tiện.
  final TransportMode? transportMode;
  final LegScope scope;

  /// `duration.minutes` khi `status = known`; `null` là chưa biết thời gian, không phải 0 (BR-01).
  final int? durationMinutes;

  /// `distance.meters` khi `status = known`; `null` là chưa biết quãng đường, không phải 0 (BR-01).
  final int? distanceMeters;

  /// `cost.amountVnd` cho cả nhóm khi `status = known`; 0 là miễn phí, `null` là chưa biết.
  final int? costVnd;

  /// `source.isEstimate`; vắng là `false`.
  final bool isEstimate;
}

/// Kết quả một thao tác sửa (`ItineraryResult` §3.1).
class ItineraryEdit {
  const ItineraryEdit({required this.itinerary, required this.changedActivityIds, this.undoToken});

  final Itinerary itinerary;
  final List<String> changedActivityIds;

  /// `null` với thao tác không hoàn tác được (chính lần hoàn tác).
  final String? undoToken;
}
